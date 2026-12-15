import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:basha_app/main.dart';
import 'package:basha_app/models/basha_models.dart';
import 'package:basha_app/state/basha_store.dart';
import 'package:basha_app/widgets/qr_code_widget.dart';

void main() {
  group('Basha E-Ticket & Business Logic', () {
    test('QR Matrix Encoder generates 37x37 matrix with finder patterns', () {
      final matrix = QrMatrixEncoder.encode(
        'BASHA|v1|BSH-OUT-0101|trp-out-1|OUT|2|2026-12-10|458192|7A3F12B9',
      );
      expect(matrix.length, 37);
      expect(matrix.first.length, 37);
      // Top-left finder corners are dark
      expect(matrix[0][0], isTrue);
      expect(matrix[0][6], isTrue);
      expect(matrix[6][0], isTrue);
      expect(matrix[3][3], isTrue);
    });

    test('Double-booking the same seat is prevented', () {
      final store = BashaStore();
      // Seat 2 on trp-out-1 is already booked in seeded data
      expect(store.isSeatTaken('trp-out-1', 2), isTrue);
      expect(
        () => store.createBooking(
          customerId: 'cust-5',
          outboundTripId: 'trp-out-1',
          pickupStopId: 'stp-1',
          dropoffStopId: 'stp-10',
          outboundSeatNumber: 2,
          planType: PlanType.dailyOneWay,
          paymentMethod: PaymentMethod.cashOffice,
        ),
        throwsStateError,
      );
    });

    test('Round-trip payment confirmation auto-issues separate Outbound & Return E-Tickets', () {
      final store = BashaStore();
      final beforeCount = store.tickets.length;
      final outSeat = store.firstAvailableSeat('trp-out-2')!;
      final retSeat = store.firstAvailableSeat('trp-ret-2')!;

      final booking = store.createBooking(
        customerId: 'cust-5',
        outboundTripId: 'trp-out-2',
        returnTripId: 'trp-ret-2',
        pickupStopId: 'stp-1',
        dropoffStopId: 'stp-10',
        outboundSeatNumber: outSeat,
        returnSeatNumber: retSeat,
        planType: PlanType.dailyRoundTrip,
        paymentMethod: PaymentMethod.instaPay,
        transferRef: 'INSTA-990011',
        proofLabel: 'proof.jpg',
      );

      // Pending review -> no tickets issued yet
      expect(booking.status, BookingStatus.pendingPayment);
      expect(store.tickets.length, beforeCount);

      // Admin confirms payment -> issues 2 separate tickets (OUT + RET)
      store.confirmPayment(booking.paymentId!);
      final issued = store.tickets.where((t) => t.bookingId == booking.id).toList();
      expect(issued.length, 2);
      expect(issued.map((t) => t.direction).toSet(), {
        TripDirection.outbound,
        TripDirection.inbound,
      });
    });

    test('QR verification prevents reuse, marks attendance, and supports offline fallback', () {
      final store = BashaStore();
      // Find valid outbound ticket for Ziad (cust-1) on trp-out-1
      final ticket = store.tickets.firstWhere(
        (t) =>
            t.customerId == 'cust-1' &&
            t.tripId == 'trp-out-1' &&
            t.status == TicketStatus.valid,
      );

      // First scan in offline mode succeeds
      final res1 = store.verifyAndScanTicket(
        rawInput: ticket.qrPayload,
        tripId: 'trp-out-1',
        driverId: 'drv-1',
        forceOfflineMode: true,
      );
      expect(res1.isValid, isTrue);
      expect(res1.wasOffline, isTrue);

      // Attendance automatically updated to boarded
      final att = store.attendanceForTrip('trp-out-1').firstWhere(
            (a) => a.ticketId == ticket.id,
          );
      expect(att.status, AttendanceStatus.boarded);

      // Second scan of the same ticket is blocked!
      final res2 = store.verifyAndScanTicket(
        rawInput: ticket.qrPayload,
        tripId: 'trp-out-1',
        driverId: 'drv-1',
      );
      expect(res2.isValid, isFalse);
      expect(res2.isDuplicate, isTrue);

      // Offline scan syncs cleanly
      expect(store.pendingOfflineSyncCount, 1);
      final synced = store.syncOfflineScans();
      expect(synced, 1);
      expect(store.pendingOfflineSyncCount, 0);
    });

    test('Full trip sends new booking to waitlist', () {
      final store = BashaStore();
      expect(store.availableSeatsCount('trp-out-full'), 0);
      final booking = store.createBooking(
        customerId: 'cust-1',
        outboundTripId: 'trp-out-full',
        pickupStopId: 'stp-1',
        dropoffStopId: 'stp-10',
        outboundSeatNumber: 1,
        planType: PlanType.dailyOneWay,
        paymentMethod: PaymentMethod.cashOffice,
      );
      expect(booking.status, BookingStatus.waitlisted);
      expect(booking.waitlistPosition, 1);
    });
  });

  group('Basha Auth, Registration & Role Routing Tests', () {
    testWidgets('Opens Login when signed out, Register via Phone & Google, and routes by Role',
        (WidgetTester tester) async {
      final store = BashaStore();
      await tester.pumpWidget(BashaTransportApp(store: store));
      await tester.pumpAndSettle();

      // Opens on Login page when not registered/logged in
      expect(find.text('تسجيل الدخول (Login)'), findsOneWidget);
      expect(find.text('المتابعة بحساب جوجل (Google)'), findsOneWidget);

      // Scroll to Register button and open Register Page
      await tester.drag(find.byType(ListView), const Offset(0, -250));
      await tester.pumpAndSettle();
      await tester.tap(find.text('حساب جديد؟ إنشاء حساب (موبايل / جوجل)'));
      await tester.pumpAndSettle();
      expect(find.text('إنشاء حساب جديد'), findsOneWidget);
      expect(find.text('التسجيل بالموبايل'), findsOneWidget);
      expect(find.text('التسجيل بجوجل'), findsOneWidget);

      // Register with Google -> lands directly on Customer Home
      await tester.tap(find.text('التسجيل بجوجل'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إنشاء حساب ومتابعة بـ Google'));
      await tester.pumpAndSettle();
      expect(store.isLoggedIn, isTrue);
      expect(store.currentUser?.authProvider, AuthProviderType.google);
      expect(find.text('تذاكري QR'), findsOneWidget);

      // Logout -> returns to Login page
      await tester.tap(find.byIcon(Icons.logout_rounded));
      await tester.pumpAndSettle();
      expect(find.text('تسجيل الدخول (Login)'), findsOneWidget);

      // Register new user via Phone + OTP -> lands on Customer Home
      store.requestOtp('01077788899');
      final regErr = store.registerWithPhone(
        name: 'سارة محمود',
        phone: '01077788899',
        otp: '4829',
      );
      expect(regErr, isNull);
      await tester.pumpAndSettle();
      expect(store.activeRole, UserRole.customer);
      expect(find.text('أهلاً سارة'), findsOneWidget);

      // Logout -> login as Driver via Auth -> opens Driver App only
      await tester.tap(find.byIcon(Icons.logout_rounded));
      await tester.pumpAndSettle();
      store.requestOtp('01098765432');
      expect(store.verifyOtpAndLogin(phone: '01098765432', otp: '4829'), isTrue);
      await tester.pumpAndSettle();
      expect(store.activeRole, UserRole.driver);
      expect(find.text('مسح QR'), findsOneWidget);

      // Logout -> login as Admin via Auth -> opens Admin Dashboard only
      await tester.tap(find.byIcon(Icons.logout_rounded));
      await tester.pumpAndSettle();
      store.requestOtp('01001122334');
      expect(store.verifyOtpAndLogin(phone: '01001122334', otp: '4829'), isTrue);
      await tester.pumpAndSettle();
      expect(store.activeRole, UserRole.admin);
      expect(find.text('لوحة الإدارة والمكتب'), findsOneWidget);
    });

    testWidgets('Opens straight on Home when user is already logged in',
        (WidgetTester tester) async {
      final store = BashaStore();
      store.requestOtp('01012345678');
      store.verifyOtpAndLogin(phone: '01012345678', otp: '4829');

      await tester.pumpWidget(BashaTransportApp(store: store));
      await tester.pumpAndSettle();

      expect(find.text('تسجيل الدخول (Login)'), findsNothing);
      expect(find.text('تذاكري QR'), findsOneWidget);
    });
  });
}
