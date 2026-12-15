import 'package:flutter/foundation.dart';
import '../models/basha_models.dart';

class BashaStore extends ChangeNotifier {
  BashaStore() {
    _seedInitialData();
  }

  // Authentication & Session
  AppUser? _currentUser;
  UserRole _activeRole = UserRole.customer;
  bool _isLoggedIn = false;
  String _activeCustomerId = 'cust-1';
  String _activeDriverId = 'drv-1';
  String _activeAdminName = 'أ. مصطفى (مدير المكتب)';
  String? _lastGeneratedOtp;
  String? _pendingPhone;

  // Offline / Backend connectivity simulation
  bool _isOfflineMode = false;

  // Core Tables
  final List<AppUser> _users = [];
  final List<Customer> _customers = [];
  final List<Driver> _drivers = [];
  final List<Vehicle> _vehicles = [];
  final List<BusRoute> _routes = [];
  final List<RouteStop> _stops = [];
  final List<Trip> _trips = [];
  final List<Booking> _bookings = [];
  final List<Subscription> _subscriptions = [];
  final List<Payment> _payments = [];
  final List<Expense> _expenses = [];
  final List<ETicket> _tickets = [];
  final List<AttendanceRecord> _attendance = [];
  final List<NotificationItem> _notifications = [];
  final List<Complaint> _complaints = [];
  final List<AuditLogEntry> _auditLogs = [];

  int _idCounter = 100;
  String _nextId(String prefix) {
    _idCounter += 1;
    return '$prefix-$_idCounter';
  }

  // Getters
  AppUser? get currentUser => _currentUser;
  UserRole get activeRole => _activeRole;
  bool get isLoggedIn => _isLoggedIn;
  bool get isOfflineMode => _isOfflineMode;
  String get activeCustomerId => _activeCustomerId;
  String get activeDriverId => _activeDriverId;
  String get activeAdminName => _activeAdminName;
  String? get lastGeneratedOtp => _lastGeneratedOtp;
  String? get pendingPhone => _pendingPhone;

  Customer get activeCustomer =>
      _customers.firstWhere((c) => c.id == _activeCustomerId,
          orElse: () => _customers.first);

  Driver get activeDriver =>
      _drivers.firstWhere((d) => d.id == _activeDriverId,
          orElse: () => _drivers.first);

  List<Customer> get customers => List.unmodifiable(_customers);
  List<Driver> get drivers => List.unmodifiable(_drivers);
  List<Vehicle> get vehicles => List.unmodifiable(_vehicles);
  List<BusRoute> get routes => List.unmodifiable(_routes);
  List<RouteStop> get stops => List.unmodifiable(_stops);
  List<Trip> get trips => List.unmodifiable(_trips);
  List<Booking> get bookings => List.unmodifiable(_bookings);
  List<Subscription> get subscriptions => List.unmodifiable(_subscriptions);
  List<Payment> get payments => List.unmodifiable(_payments);
  List<Expense> get expenses => List.unmodifiable(_expenses);
  List<ETicket> get tickets => List.unmodifiable(_tickets);
  List<AttendanceRecord> get attendance => List.unmodifiable(_attendance);
  List<NotificationItem> get notifications => List.unmodifiable(_notifications);
  List<Complaint> get complaints => List.unmodifiable(_complaints);
  List<AuditLogEntry> get auditLogs => List.unmodifiable(_auditLogs);

  // Lookup helpers
  Customer? customerById(String id) {
    for (final c in _customers) {
      if (c.id == id) return c;
    }
    return null;
  }

  Driver? driverById(String id) {
    for (final d in _drivers) {
      if (d.id == id) return d;
    }
    return null;
  }

  Vehicle? vehicleById(String id) {
    for (final v in _vehicles) {
      if (v.id == id) return v;
    }
    return null;
  }

  BusRoute? routeById(String id) {
    for (final r in _routes) {
      if (r.id == id) return r;
    }
    return null;
  }

  RouteStop? stopById(String id) {
    for (final s in _stops) {
      if (s.id == id) return s;
    }
    return null;
  }

  Trip? tripById(String id) {
    for (final t in _trips) {
      if (t.id == id) return t;
    }
    return null;
  }

  List<RouteStop> stopsForRoute(String routeId, TripDirection direction) {
    final list = _stops.where((s) => s.routeId == routeId).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    return direction == TripDirection.outbound ? list : list.reversed.toList();
  }

  // Deterministic signature for QR & Offline verification
  static String computeSignature({
    required String ticketCode,
    required String tripId,
    required TripDirection direction,
    required int seatNumber,
    required String offlinePin,
  }) {
    final raw = '$ticketCode|$tripId|${direction.code}|$seatNumber|$offlinePin|BASHA2026';
    int hash = 5381;
    for (final unit in raw.codeUnits) {
      hash = ((hash << 5) + hash + unit) & 0x7FFFFFFF;
    }
    return hash.toRadixString(16).toUpperCase().padLeft(8, '0');
  }

  static String buildQrPayload({
    required String ticketCode,
    required String tripId,
    required TripDirection direction,
    required int seatNumber,
    required DateTime travelDate,
    required String offlinePin,
    required String signature,
  }) {
    final ymd =
        '${travelDate.year}-${travelDate.month.toString().padLeft(2, '0')}-${travelDate.day.toString().padLeft(2, '0')}';
    return 'BASHA|v1|$ticketCode|$tripId|${direction.code}|$seatNumber|$ymd|$offlinePin|$signature';
  }

  // Auth & Role Resolution (Backend Auth determines user role)
  AppUser? findUserByPhone(String phone) {
    final clean = phone.trim();
    for (final u in _users) {
      if (u.phone == clean) return u;
    }
    return null;
  }

  AppUser? findUserByEmail(String email) {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return null;
    for (final u in _users) {
      if (u.email?.toLowerCase() == clean) return u;
    }
    return null;
  }

  void requestOtp(String phone) {
    _pendingPhone = phone.trim();
    _lastGeneratedOtp = '4829';
    notifyListeners();
  }

  bool verifyOtpAndLogin({
    required String phone,
    required String otp,
    String? customerName,
    String? pickupStopId,
    String? dropoffStopId,
  }) {
    if (otp.trim() != (_lastGeneratedOtp ?? '4829')) {
      return false;
    }
    final cleanPhone = phone.trim();
    final existingUser = findUserByPhone(cleanPhone);

    if (existingUser != null) {
      _activateAuthenticatedUser(existingUser);
      return true;
    }

    // New phone numbers register as Customer role by default
    final userId = _nextId('usr');
    final custId = _nextId('cust');
    final name = (customerName != null && customerName.trim().isNotEmpty)
        ? customerName.trim()
        : 'عميل جديد';
    final newUser = AppUser(
      id: userId,
      phone: cleanPhone,
      name: name,
      role: UserRole.customer,
      authProvider: AuthProviderType.phoneOtp,
    );
    _users.add(newUser);
    _customers.add(Customer(
      id: custId,
      userId: userId,
      name: name,
      phone: cleanPhone,
      defaultPickupStopId: pickupStopId ?? 'stp-1',
      defaultDropoffStopId: dropoffStopId ?? 'stp-10',
    ));
    _activateAuthenticatedUser(newUser);
    return true;
  }

  /// Explicit phone registration: creates a new Customer account and opens Home.
  /// Returns null on success or an Arabic validation error message.
  String? registerWithPhone({
    required String name,
    required String phone,
    required String otp,
    String? pickupStopId,
    String? dropoffStopId,
  }) {
    final cleanName = name.trim();
    final cleanPhone = phone.trim();
    if (cleanName.length < 2) {
      return 'يرجى إدخال الاسم الكامل.';
    }
    if (cleanPhone.length < 10) {
      return 'يرجى إدخال رقم موبايل صحيح.';
    }
    if (otp.trim() != (_lastGeneratedOtp ?? '4829')) {
      return 'كود التحقق OTP غير صحيح (جرب 4829).';
    }
    if (findUserByPhone(cleanPhone) != null) {
      return 'هذا الرقم مسجل بالفعل. يرجى تسجيل الدخول.';
    }

    final userId = _nextId('usr');
    final custId = _nextId('cust');
    final newUser = AppUser(
      id: userId,
      phone: cleanPhone,
      name: cleanName,
      role: UserRole.customer,
      authProvider: AuthProviderType.phoneOtp,
    );
    _users.add(newUser);
    _customers.add(Customer(
      id: custId,
      userId: userId,
      name: cleanName,
      phone: cleanPhone,
      defaultPickupStopId: pickupStopId ?? 'stp-1',
      defaultDropoffStopId: dropoffStopId ?? 'stp-10',
    ));
    _activateAuthenticatedUser(newUser);
    return null;
  }

  /// Google OAuth Login / Registration: resolves existing role or creates a Customer.
  void loginOrRegisterWithGoogle({
    required String email,
    required String name,
    String? phone,
    String? pickupStopId,
    String? dropoffStopId,
  }) {
    final cleanEmail = email.trim().toLowerCase();
    final existingByEmail = findUserByEmail(cleanEmail);
    if (existingByEmail != null) {
      _activateAuthenticatedUser(existingByEmail);
      return;
    }

    final cleanPhone = (phone != null && phone.trim().isNotEmpty)
        ? phone.trim()
        : '010${(_idCounter + 10000000).toString().substring(0, 8)}';
    final userId = _nextId('usr');
    final custId = _nextId('cust');
    final cleanName = name.trim().isEmpty ? cleanEmail.split('@').first : name.trim();

    final newUser = AppUser(
      id: userId,
      phone: cleanPhone,
      name: cleanName,
      email: cleanEmail,
      role: UserRole.customer,
      authProvider: AuthProviderType.google,
    );
    _users.add(newUser);
    _customers.add(Customer(
      id: custId,
      userId: userId,
      name: cleanName,
      phone: cleanPhone,
      defaultPickupStopId: pickupStopId ?? 'stp-1',
      defaultDropoffStopId: dropoffStopId ?? 'stp-10',
    ));
    _activateAuthenticatedUser(newUser);
  }

  void _activateAuthenticatedUser(AppUser user) {
    _currentUser = user;
    _activeRole = user.role;
    switch (user.role) {
      case UserRole.customer:
        final match = _customers.where(
          (c) => c.userId == user.id || c.phone == user.phone,
        );
        if (match.isNotEmpty) {
          _activeCustomerId = match.first.id;
        }
      case UserRole.driver:
        final match = _drivers.where(
          (d) => d.userId == user.id || d.phone == user.phone,
        );
        if (match.isNotEmpty) {
          _activeDriverId = match.first.id;
        }
      case UserRole.admin:
        _activeAdminName = user.name;
    }
    _isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    _isLoggedIn = false;
    _lastGeneratedOtp = null;
    _pendingPhone = null;
    notifyListeners();
  }

  void toggleOfflineMode(bool offline) {
    _isOfflineMode = offline;
    notifyListeners();
  }

  // Seat Availability & Double-Booking Prevention
  Set<int> takenSeatsForTrip(String tripId) {
    final taken = <int>{};
    for (final b in _bookings) {
      if (b.status == BookingStatus.cancelled ||
          b.status == BookingStatus.waitlisted) {
        continue;
      }
      if (b.outboundTripId == tripId) {
        taken.add(b.outboundSeatNumber);
      }
      if (b.returnTripId == tripId && b.returnSeatNumber != null) {
        taken.add(b.returnSeatNumber!);
      }
    }
    return taken;
  }

  int availableSeatsCount(String tripId) {
    final trip = tripById(tripId);
    if (trip == null) return 0;
    final left = trip.totalSeats - takenSeatsForTrip(tripId).length;
    return left < 0 ? 0 : left;
  }

  bool isSeatTaken(String tripId, int seatNumber) {
    return takenSeatsForTrip(tripId).contains(seatNumber);
  }

  int? firstAvailableSeat(String tripId) {
    final trip = tripById(tripId);
    if (trip == null) return null;
    final taken = takenSeatsForTrip(tripId);
    for (int i = 1; i <= trip.totalSeats; i++) {
      if (!taken.contains(i)) return i;
    }
    return null;
  }

  List<Booking> waitlistForTrip(String tripId) {
    return _bookings
        .where((b) =>
            b.status == BookingStatus.waitlisted &&
            (b.outboundTripId == tripId || b.returnTripId == tripId))
        .toList();
  }

  // Customer Helpers
  List<Booking> bookingsForCustomer(String customerId) {
    return _bookings.where((b) => b.customerId == customerId).toList().reversed.toList();
  }

  List<ETicket> ticketsForCustomer(String customerId) {
    return _tickets.where((t) => t.customerId == customerId).toList().reversed.toList();
  }

  List<Subscription> subscriptionsForCustomer(String customerId) {
    return _subscriptions.where((s) => s.customerId == customerId).toList();
  }

  Subscription? activeSubscriptionForCustomer(String customerId) {
    for (final s in _subscriptions) {
      if (s.customerId == customerId && s.status == SubscriptionStatus.active) {
        return s;
      }
    }
    return null;
  }

  List<Payment> paymentsForCustomer(String customerId) {
    return _payments.where((p) => p.customerId == customerId).toList().reversed.toList();
  }

  List<Subscription> get expiringSoonSubscriptions {
    final now = DateTime.now();
    return _subscriptions.where((s) => s.isExpiringSoon(now)).toList();
  }

  // Booking + Payment + Auto E-Ticket Issuance
  Booking createBooking({
    required String customerId,
    required String outboundTripId,
    String? returnTripId,
    required String pickupStopId,
    required String dropoffStopId,
    required int outboundSeatNumber,
    int? returnSeatNumber,
    required PlanType planType,
    required PaymentMethod paymentMethod,
    String? transferRef,
    String? proofLabel,
    bool confirmCashImmediately = false,
  }) {
    final outFull = availableSeatsCount(outboundTripId) == 0;
    final retFull =
        returnTripId != null && availableSeatsCount(returnTripId) == 0;
    final isWaitlist = outFull || retFull;

    if (!isWaitlist) {
      if (isSeatTaken(outboundTripId, outboundSeatNumber)) {
        throw StateError('المقعد رقم $outboundSeatNumber في رحلة الذهاب محجوز بالفعل.');
      }
      if (returnTripId != null &&
          returnSeatNumber != null &&
          isSeatTaken(returnTripId, returnSeatNumber)) {
        throw StateError('المقعد رقم $returnSeatNumber في رحلة العودة محجوز بالفعل.');
      }
    }

    final bookingId = _nextId('bkg');
    final paymentId = _nextId('pay');
    String? subId;

    final bool autoConfirm =
        !isWaitlist &&
        (confirmCashImmediately ||
            (paymentMethod == PaymentMethod.cashOffice && _activeRole == UserRole.admin));

    if (planType.isSubscription && !isWaitlist) {
      final now = DateTime.now();
      final days = planType == PlanType.weeklyRoundTrip ? 5 : 22;
      final calDays = planType == PlanType.weeklyRoundTrip ? 7 : 30;
      subId = _nextId('sub');
      _subscriptions.add(Subscription(
        id: subId,
        customerId: customerId,
        routeId: 'rte-1',
        planType: planType,
        startDate: now,
        endDate: now.add(Duration(days: calDays)),
        status: autoConfirm ? SubscriptionStatus.active : SubscriptionStatus.paused,
        autoReserveSeat: true,
        preferredOutboundTime: tripById(outboundTripId)?.departureTime ?? '06:30 ص',
        preferredReturnTime:
            returnTripId != null ? (tripById(returnTripId)?.departureTime ?? '02:30 م') : '02:30 م',
        preferredSeatNumber: outboundSeatNumber,
        operatingDaysTotal: days,
        usedDays: autoConfirm ? 1 : 0,
        carryOverCredits: 0,
      ));
    }

    final bookingStatus = isWaitlist
        ? BookingStatus.waitlisted
        : (autoConfirm ? BookingStatus.confirmed : BookingStatus.pendingPayment);

    final booking = Booking(
      id: bookingId,
      customerId: customerId,
      outboundTripId: outboundTripId,
      returnTripId: returnTripId,
      pickupStopId: pickupStopId,
      dropoffStopId: dropoffStopId,
      outboundSeatNumber: isWaitlist ? 0 : outboundSeatNumber,
      returnSeatNumber: isWaitlist ? null : returnSeatNumber,
      planType: planType,
      bookingDate: DateTime.now(),
      status: bookingStatus,
      subscriptionId: subId,
      paymentId: paymentId,
      waitlistPosition: isWaitlist ? waitlistForTrip(outboundTripId).length + 1 : null,
      policyNote: isWaitlist
          ? 'تم إدراجك في قائمة الانتظار وسنخطرك فور توفر مقعد'
          : 'سياسة الإلغاء: إلغاء قبل الموعد بساعتين يتيح الترحيل أو الاسترداد',
    );
    _bookings.add(booking);

    final payment = Payment(
      id: paymentId,
      customerId: customerId,
      bookingId: bookingId,
      subscriptionId: subId,
      amountEgp: planType.priceEgp,
      method: paymentMethod,
      status: autoConfirm ? PaymentStatus.confirmed : PaymentStatus.pendingReview,
      createdAt: DateTime.now(),
      confirmedAt: autoConfirm ? DateTime.now() : null,
      transferRef: transferRef,
      proofLabel: proofLabel ??
          (paymentMethod.requiresProof ? 'إيصال تحويل إلكتروني مرفق' : null),
      receiptNumber: autoConfirm ? 'RCP-${_idCounter + 500}' : null,
    );
    _payments.add(payment);

    final cust = customerById(customerId);
    if (isWaitlist) {
      _notifications.insert(
        0,
        NotificationItem(
          id: _nextId('ntf'),
          title: 'انضمام لقائمة الانتظار',
          body:
              'الرحلة مكتملة حاليًا. ترتيبك في الانتظار #${booking.waitlistPosition}.',
          createdAt: DateTime.now(),
          targetRole: UserRole.customer,
        ),
      );
    } else if (autoConfirm) {
      _issueTicketsForBooking(booking);
      _auditLogs.insert(
        0,
        AuditLogEntry(
          id: _nextId('aud'),
          action: AuditActionType.paymentConfirmed,
          actorName: _activeAdminName,
          actorRole: UserRole.admin,
          summary:
              'تأكيد دفع نقدي (${planType.priceEgp.toInt()} ج.م) للعميل ${cust?.name ?? ''} وإصدار التذاكر تلقائيًا',
          timestamp: DateTime.now(),
        ),
      );
    } else {
      _notifications.insert(
        0,
        NotificationItem(
          id: _nextId('ntf'),
          title: 'طلب حجز بانتظار تأكيد الدفع',
          body:
              'تم حجز مقعدك مؤقتًا (${planType.labelAr}). ستصدر تذكرة QR تلقائيًا فور مراجعة الدفع من المكتب.',
          createdAt: DateTime.now(),
          targetRole: UserRole.customer,
        ),
      );
      _notifications.insert(
        0,
        NotificationItem(
          id: _nextId('ntf'),
          title: 'إثبات دفع جديد للمراجعة',
          body:
              'العميل ${cust?.name ?? ''} أرسل ${paymentMethod.labelAr} بقيمة ${planType.priceEgp.toInt()} ج.م.',
          createdAt: DateTime.now(),
          targetRole: UserRole.admin,
        ),
      );
    }

    notifyListeners();
    return booking;
  }

  void _issueTicketsForBooking(Booking booking) {
    final cust = customerById(booking.customerId);
    final pickup = stopById(booking.pickupStopId)?.name ?? 'شبين القناطر';
    final dropoff = stopById(booking.dropoffStopId)?.name ?? 'جامعة عين شمس';

    final outTrip = tripById(booking.outboundTripId);
    if (outTrip != null) {
      _createSingleETicket(
        booking: booking,
        trip: outTrip,
        customerName: cust?.name ?? 'راكب',
        seatNumber: booking.outboundSeatNumber,
        pickupStopName: pickup,
        dropoffStopName: dropoff,
      );
    }

    if (booking.returnTripId != null && booking.returnSeatNumber != null) {
      final retTrip = tripById(booking.returnTripId!);
      if (retTrip != null) {
        _createSingleETicket(
          booking: booking,
          trip: retTrip,
          customerName: cust?.name ?? 'راكب',
          seatNumber: booking.returnSeatNumber!,
          pickupStopName: dropoff,
          dropoffStopName: pickup,
        );
      }
    }
  }

  void _createSingleETicket({
    required Booking booking,
    required Trip trip,
    required String customerName,
    required int seatNumber,
    required String pickupStopName,
    required String dropoffStopName,
  }) {
    final existing = _tickets.any(
      (t) => t.bookingId == booking.id && t.tripId == trip.id,
    );
    if (existing) return;

    final seq = _idCounter + 1;
    final ticketCode =
        'BSH-${trip.direction.code}-${seq.toString().padLeft(4, '0')}';
    final offlinePin = ((seq * 7919 + seatNumber * 101) % 900000 + 100000).toString();
    final sig = computeSignature(
      ticketCode: ticketCode,
      tripId: trip.id,
      direction: trip.direction,
      seatNumber: seatNumber,
      offlinePin: offlinePin,
    );
    final payload = buildQrPayload(
      ticketCode: ticketCode,
      tripId: trip.id,
      direction: trip.direction,
      seatNumber: seatNumber,
      travelDate: trip.date,
      offlinePin: offlinePin,
      signature: sig,
    );

    final ticketId = _nextId('tkt');
    final ticket = ETicket(
      id: ticketId,
      ticketCode: ticketCode,
      qrPayload: payload,
      offlinePin: offlinePin,
      signature: sig,
      bookingId: booking.id,
      customerId: booking.customerId,
      tripId: trip.id,
      direction: trip.direction,
      seatNumber: seatNumber,
      pickupStopName: pickupStopName,
      dropoffStopName: dropoffStopName,
      travelDate: trip.date,
      departureTime: trip.departureTime,
      status: TicketStatus.valid,
      issuedAt: DateTime.now(),
    );
    _tickets.add(ticket);

    _attendance.add(AttendanceRecord(
      id: _nextId('att'),
      tripId: trip.id,
      customerId: booking.customerId,
      ticketId: ticketId,
      seatNumber: seatNumber,
      status: AttendanceStatus.notBoarded,
    ));

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: _nextId('aud'),
        action: AuditActionType.ticketIssued,
        actorName: 'النظام التلقائي',
        actorRole: UserRole.admin,
        summary:
            'إصدار تذكرة ${trip.direction.labelAr} ($ticketCode) للعميل $customerName - مقعد $seatNumber',
        timestamp: DateTime.now(),
        ticketCode: ticketCode,
        tripId: trip.id,
      ),
    );
  }

  // Admin Payment Review
  void confirmPayment(String paymentId) {
    final idx = _payments.indexWhere((p) => p.id == paymentId);
    if (idx == -1) return;
    final p = _payments[idx];
    if (p.status == PaymentStatus.confirmed) return;

    final receipt = 'RCP-${DateTime.now().millisecond + 1000 + _idCounter}';
    _payments[idx] = p.copyWith(
      status: PaymentStatus.confirmed,
      confirmedAt: DateTime.now(),
      receiptNumber: receipt,
    );

    if (p.bookingId != null) {
      final bIdx = _bookings.indexWhere((b) => b.id == p.bookingId);
      if (bIdx != -1) {
        final confirmedBooking =
            _bookings[bIdx].copyWith(status: BookingStatus.confirmed);
        _bookings[bIdx] = confirmedBooking;
        _issueTicketsForBooking(confirmedBooking);
      }
    }

    if (p.subscriptionId != null) {
      final sIdx = _subscriptions.indexWhere((s) => s.id == p.subscriptionId);
      if (sIdx != -1) {
        _subscriptions[sIdx] =
            _subscriptions[sIdx].copyWith(status: SubscriptionStatus.active, usedDays: 1);
      }
    }

    final cust = customerById(p.customerId);
    _notifications.insert(
      0,
      NotificationItem(
        id: _nextId('ntf'),
        title: 'تم تأكيد الدفع وإصدار التذكرة',
        body:
            'تم اعتماد دفعتك (${p.amountEgp.toInt()} ج.م) برقم إيصال $receipt وإصدار تذاكر QR في حسابك.',
        createdAt: DateTime.now(),
        targetRole: UserRole.customer,
      ),
    );

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: _nextId('aud'),
        action: AuditActionType.paymentConfirmed,
        actorName: _activeAdminName,
        actorRole: UserRole.admin,
        summary:
            'اعتماد ${p.method.labelAr} للعميل ${cust?.name ?? ''} (${p.amountEgp.toInt()} ج.م) - إيصال $receipt',
        timestamp: DateTime.now(),
      ),
    );

    notifyListeners();
  }

  void rejectPayment(String paymentId, String reason) {
    final idx = _payments.indexWhere((p) => p.id == paymentId);
    if (idx == -1) return;
    final p = _payments[idx];
    _payments[idx] = p.copyWith(
      status: PaymentStatus.rejected,
      rejectionReason: reason,
    );

    if (p.bookingId != null) {
      final bIdx = _bookings.indexWhere((b) => b.id == p.bookingId);
      if (bIdx != -1) {
        _bookings[bIdx] = _bookings[bIdx].copyWith(
          status: BookingStatus.cancelled,
          policyNote: 'تم إلغاء الحجز بسبب رفض إثبات الدفع: $reason',
        );
      }
    }

    final cust = customerById(p.customerId);
    _notifications.insert(
      0,
      NotificationItem(
        id: _nextId('ntf'),
        title: 'تم رفض إثبات التحويل',
        body: 'السبب: $reason. يرجى التواصل مع المكتب أو إعادة المحاولة.',
        createdAt: DateTime.now(),
        targetRole: UserRole.customer,
      ),
    );

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: _nextId('aud'),
        actorName: _activeAdminName,
        actorRole: UserRole.admin,
        action: AuditActionType.paymentRejected,
        summary: 'رفض إثبات دفع العميل ${cust?.name ?? ''}: $reason',
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  // Cancellation / Absence Policy
  void cancelOrExcuseBooking(
    String bookingId, {
    required bool twoHoursBeforeDeparture,
  }) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    final b = _bookings[idx];
    if (b.status == BookingStatus.cancelled) return;

    final policyMessage = twoHoursBeforeDeparture
        ? 'إلغاء قبل الموعد بأكثر من ساعتين: تم تحرير المقعد وترحيل الرصيد'
        : 'إلغاء متأخر (أقل من ساعتين): تحرر المقعد بدون ترحيل وفق سياسة الشركة';

    _bookings[idx] = b.copyWith(
      status: BookingStatus.cancelled,
      policyNote: policyMessage,
    );

    // Cancel issued tickets and mark attendance excused
    for (int i = 0; i < _tickets.length; i++) {
      if (_tickets[i].bookingId == bookingId &&
          _tickets[i].status == TicketStatus.valid) {
        _tickets[i] = _tickets[i].copyWith(status: TicketStatus.cancelled);
      }
    }
    for (int i = 0; i < _attendance.length; i++) {
      final t = _tickets.where((tk) => tk.id == _attendance[i].ticketId).toList();
      if (t.isNotEmpty && t.first.bookingId == bookingId) {
        _attendance[i] = _attendance[i].copyWith(
          status: twoHoursBeforeDeparture
              ? AttendanceStatus.excused
              : AttendanceStatus.absent,
          updatedAt: DateTime.now(),
          note: policyMessage,
        );
      }
    }

    // Carry over credit if subscription & cancelled in time
    if (twoHoursBeforeDeparture && b.subscriptionId != null) {
      final sIdx = _subscriptions.indexWhere((s) => s.id == b.subscriptionId);
      if (sIdx != -1) {
        _subscriptions[sIdx] = _subscriptions[sIdx].copyWith(
          carryOverCredits: _subscriptions[sIdx].carryOverCredits + 1,
        );
      }
    }

    // Notify waitlisted customer if any
    final waitlisted = waitlistForTrip(b.outboundTripId);
    if (waitlisted.isNotEmpty) {
      final nextCustomer = customerById(waitlisted.first.customerId);
      _notifications.insert(
        0,
        NotificationItem(
          id: _nextId('ntf'),
          title: 'توفر مقعد لقائمة الانتظار',
          body:
              'أصبح مقعد متاحًا للعميل ${nextCustomer?.name ?? ''} بعد إلغاء حجز.',
          createdAt: DateTime.now(),
          targetRole: UserRole.admin,
        ),
      );
    }

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: _nextId('aud'),
        action: AuditActionType.bookingCancelled,
        actorName: customerById(b.customerId)?.name ?? 'العميل',
        actorRole: _activeRole,
        summary: '$policyMessage (${b.id})',
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  // E-Ticket Verification (Online + Offline Fallback)
  ScanVerificationResult verifyAndScanTicket({
    required String rawInput,
    required String tripId,
    required String driverId,
    bool? forceOfflineMode,
  }) {
    final offline = forceOfflineMode ?? _isOfflineMode;
    final driver = driverById(driverId);
    final driverName = driver?.name ?? 'السائق';
    final clean = rawInput.trim();

    if (clean.isEmpty) {
      return const ScanVerificationResult(
        isValid: false,
        title: 'بيانات فارغة',
        message: 'يرجى مسح رمز QR أو إدخال كود التذكرة أو رقم التحقق الاحتياطي.',
      );
    }

    // Parse full QR payload OR ticketCode OR 6-digit offlinePin
    String? parsedCode;
    String? parsedTripId;
    String? parsedDirCode;
    int? parsedSeat;
    String? parsedPin;
    String? parsedSig;

    if (clean.startsWith('BASHA|')) {
      final parts = clean.split('|');
      if (parts.length >= 9) {
        parsedCode = parts[2];
        parsedTripId = parts[3];
        parsedDirCode = parts[4];
        parsedSeat = int.tryParse(parts[5]);
        parsedPin = parts[7];
        parsedSig = parts[8];
      }
    }

    int ticketIdx = -1;
    if (parsedCode != null) {
      ticketIdx = _tickets.indexWhere((t) => t.ticketCode == parsedCode);
    } else {
      ticketIdx = _tickets.indexWhere(
        (t) =>
            t.ticketCode.toUpperCase() == clean.toUpperCase() ||
            t.offlinePin == clean,
      );
    }

    if (ticketIdx == -1) {
      _auditLogs.insert(
        0,
        AuditLogEntry(
          id: _nextId('aud'),
          action: AuditActionType.invalidScanRejected,
          actorName: driverName,
          actorRole: UserRole.driver,
          summary: 'رفض محاولة مسح كود غير موجود: $clean',
          timestamp: DateTime.now(),
          tripId: tripId,
          isOffline: offline,
        ),
      );
      notifyListeners();
      return const ScanVerificationResult(
        isValid: false,
        title: 'تذكرة غير صالحة',
        message: 'لم يتم العثور على تذكرة مطابقة لهذا الرمز في قاعدة البيانات.',
      );
    }

    final ticket = _tickets[ticketIdx];
    final customer = customerById(ticket.customerId);

    // Offline cryptographic signature verification if payload was scanned
    if (offline && parsedSig != null && parsedPin != null && parsedSeat != null) {
      final dir = parsedDirCode == 'RET'
          ? TripDirection.inbound
          : TripDirection.outbound;
      final expectedSig = computeSignature(
        ticketCode: ticket.ticketCode,
        tripId: parsedTripId ?? ticket.tripId,
        direction: dir,
        seatNumber: parsedSeat,
        offlinePin: parsedPin,
      );
      if (expectedSig != parsedSig) {
        _auditLogs.insert(
          0,
          AuditLogEntry(
            id: _nextId('aud'),
            action: AuditActionType.invalidScanRejected,
            actorName: driverName,
            actorRole: UserRole.driver,
            summary:
                'فشل التحقق التشفيري أوفلاين لتذكرة ${ticket.ticketCode}',
            timestamp: DateTime.now(),
            ticketCode: ticket.ticketCode,
            tripId: tripId,
            isOffline: true,
          ),
        );
        notifyListeners();
        return ScanVerificationResult(
          isValid: false,
          title: 'توقيع غير مطابق',
          message: 'رمز QR تالف أو مزيف ولا يطابق التوقيع الاحتياطي.',
          ticket: ticket,
          customer: customer,
          wasOffline: true,
        );
      }
    }

    // Verify trip match
    if (ticket.tripId != tripId) {
      final ticketTrip = tripById(ticket.tripId);
      _auditLogs.insert(
        0,
        AuditLogEntry(
          id: _nextId('aud'),
          action: AuditActionType.invalidScanRejected,
          actorName: driverName,
          actorRole: UserRole.driver,
          summary:
              'تذكرة ${ticket.ticketCode} خاصة برحلة أخرى (${ticketTrip?.direction.labelAr ?? ''} ${ticketTrip?.departureTime ?? ''})',
          timestamp: DateTime.now(),
          ticketCode: ticket.ticketCode,
          tripId: tripId,
          isOffline: offline,
        ),
      );
      notifyListeners();
      return ScanVerificationResult(
        isValid: false,
        title: 'تذكرة لرحلة مختلفة!',
        message:
            'هذه التذكرة مخصصة لرحلة ${ticket.direction.labelAr} الساعة ${ticket.departureTime} وليست لهذه الرحلة.',
        ticket: ticket,
        customer: customer,
        wasOffline: offline,
      );
    }

    // Prevent reuse!
    if (ticket.status == TicketStatus.used) {
      _auditLogs.insert(
        0,
        AuditLogEntry(
          id: _nextId('aud'),
          action: AuditActionType.duplicateScanBlocked,
          actorName: driverName,
          actorRole: UserRole.driver,
          summary:
              'تم منع إعادة استخدام التذكرة ${ticket.ticketCode} للراكب ${customer?.name ?? ''}',
          timestamp: DateTime.now(),
          ticketCode: ticket.ticketCode,
          tripId: tripId,
          isOffline: offline,
        ),
      );
      notifyListeners();
      return ScanVerificationResult(
        isValid: false,
        title: 'ممنوع إعادة الاستخدام!',
        message:
            'تم استخدام هذه التذكرة مسبقًا للراكب ${customer?.name ?? ''} (مقعد ${ticket.seatNumber}).',
        ticket: ticket,
        customer: customer,
        wasOffline: offline,
        isDuplicate: true,
      );
    }

    if (ticket.status != TicketStatus.valid) {
      return ScanVerificationResult(
        isValid: false,
        title: 'التذكرة ${ticket.status.labelAr}',
        message: 'لا يمكن الصعود بهذه التذكرة لأن حالتها: ${ticket.status.labelAr}.',
        ticket: ticket,
        customer: customer,
        wasOffline: offline,
      );
    }

    // Valid! Mark ticket as used and record passenger attendance automatically
    final updatedTicket = ticket.copyWith(
      status: TicketStatus.used,
      scannedAt: DateTime.now(),
      scannedByDriverId: driverId,
      verifiedOffline: offline,
      syncedToBackend: !offline,
    );
    _tickets[ticketIdx] = updatedTicket;

    final attIdx = _attendance.indexWhere((a) => a.ticketId == ticket.id);
    if (attIdx != -1) {
      _attendance[attIdx] = _attendance[attIdx].copyWith(
        status: AttendanceStatus.boarded,
        updatedAt: DateTime.now(),
        note: offline ? 'صعد بالتحقق الاحتياطي (أوفلاين)' : 'صعد بمسح QR',
      );
    } else {
      _attendance.add(AttendanceRecord(
        id: _nextId('att'),
        tripId: tripId,
        customerId: ticket.customerId,
        ticketId: ticket.id,
        seatNumber: ticket.seatNumber,
        status: AttendanceStatus.boarded,
        updatedAt: DateTime.now(),
      ));
    }

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: _nextId('aud'),
        action: offline
            ? AuditActionType.qrScannedOffline
            : AuditActionType.qrScannedOnline,
        actorName: driverName,
        actorRole: UserRole.driver,
        summary:
            'صعود الراكب ${customer?.name ?? ''} (مقعد ${ticket.seatNumber}) بتذكرة ${ticket.ticketCode}${offline ? ' [تحقق أوفلاين]' : ''}',
        timestamp: DateTime.now(),
        ticketCode: ticket.ticketCode,
        tripId: tripId,
        isOffline: offline,
      ),
    );

    notifyListeners();
    return ScanVerificationResult(
      isValid: true,
      title: offline
          ? 'تم التحقق الاحتياطي (أوفلاين) ✓'
          : 'تذكرة صالحة - تم تسجيل الحضور ✓',
      message:
          'الراكب: ${customer?.name ?? ''}\nالمقعد: ${ticket.seatNumber} • محطة الركوب: ${ticket.pickupStopName}',
      ticket: updatedTicket,
      customer: customer,
      wasOffline: offline,
    );
  }

  int get pendingOfflineSyncCount =>
      _tickets.where((t) => !t.syncedToBackend).length;

  int syncOfflineScans() {
    int count = 0;
    for (int i = 0; i < _tickets.length; i++) {
      if (!_tickets[i].syncedToBackend) {
        _tickets[i] = _tickets[i].copyWith(syncedToBackend: true);
        count++;
      }
    }
    if (count > 0) {
      _isOfflineMode = false;
      _auditLogs.insert(
        0,
        AuditLogEntry(
          id: _nextId('aud'),
          action: AuditActionType.offlineScanSynced,
          actorName: activeDriver.name,
          actorRole: UserRole.driver,
          summary: 'مزامنة $count عملية مسح أوفلاين مع الـ Backend بنجاح',
          timestamp: DateTime.now(),
        ),
      );
      notifyListeners();
    }
    return count;
  }

  void recordTicketPrint(String ticketId, String actorName) {
    final idx = _tickets.indexWhere((t) => t.id == ticketId);
    if (idx == -1) return;
    final updated =
        _tickets[idx].copyWith(printCount: _tickets[idx].printCount + 1);
    _tickets[idx] = updated;
    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: _nextId('aud'),
        action: AuditActionType.ticketPrinted,
        actorName: actorName,
        actorRole: UserRole.admin,
        summary:
            'طباعة تذكرة ${updated.ticketCode} من المكتب (نسخة #${updated.printCount})',
        timestamp: DateTime.now(),
        ticketCode: updated.ticketCode,
        tripId: updated.tripId,
      ),
    );
    notifyListeners();
  }

  // Attendance & Driver Actions
  List<AttendanceRecord> attendanceForTrip(String tripId) {
    return _attendance.where((a) => a.tripId == tripId).toList()
      ..sort((a, b) => a.seatNumber.compareTo(b.seatNumber));
  }

  List<ETicket> ticketsForTrip(String tripId) {
    return _tickets.where((t) => t.tripId == tripId).toList()
      ..sort((a, b) => a.seatNumber.compareTo(b.seatNumber));
  }

  void setManualAttendance(
    String attendanceId,
    AttendanceStatus status,
    String actorName,
  ) {
    final idx = _attendance.indexWhere((a) => a.id == attendanceId);
    if (idx == -1) return;
    final rec = _attendance[idx];
    _attendance[idx] = rec.copyWith(
      status: status,
      updatedAt: DateTime.now(),
      note: 'تحديث يدوي بواسطة $actorName',
    );
    final cust = customerById(rec.customerId);
    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: _nextId('aud'),
        action: AuditActionType.attendanceManualUpdate,
        actorName: actorName,
        actorRole: _activeRole,
        summary:
            'تحديث حالة ${cust?.name ?? ''} (مقعد ${rec.seatNumber}) إلى: ${status.labelAr}',
        timestamp: DateTime.now(),
        tripId: rec.tripId,
      ),
    );
    notifyListeners();
  }

  void updateTripLifecycle(String tripId, TripStatus status) {
    final idx = _trips.indexWhere((t) => t.id == tripId);
    if (idx == -1) return;
    _trips[idx] = _trips[idx].copyWith(status: status);
    final trip = _trips[idx];
    _notifications.insert(
      0,
      NotificationItem(
        id: _nextId('ntf'),
        title: status == TripStatus.inProgress
            ? 'بدأت الرحلة الآن'
            : 'وصلت الرحلة بسلام',
        body:
            'رحلة ${trip.direction.labelAr} (${trip.departureTime}) أصبحت: ${status.labelAr}.',
        createdAt: DateTime.now(),
        targetRole: UserRole.customer,
      ),
    );
    notifyListeners();
  }

  void reportDriverIssue({
    required String tripId,
    required String driverName,
    required String issueTitle,
    required String details,
    int delayMinutes = 0,
  }) {
    if (delayMinutes > 0) {
      final idx = _trips.indexWhere((t) => t.id == tripId);
      if (idx != -1) {
        _trips[idx] = _trips[idx].copyWith(
          status: TripStatus.delayed,
          delayMinutes: delayMinutes,
          delayNote: details,
        );
      }
    }

    _complaints.insert(
      0,
      Complaint(
        id: _nextId('cmp'),
        senderName: driverName,
        senderRole: UserRole.driver,
        title: issueTitle,
        details: details,
        createdAt: DateTime.now(),
        tripId: tripId,
      ),
    );

    _notifications.insert(
      0,
      NotificationItem(
        id: _nextId('ntf'),
        title: delayMinutes > 0
            ? 'تنبيه تأخير رحلة ($delayMinutes دقيقة)'
            : 'بلاغ تشغيلي من السائق',
        body: '$issueTitle: $details',
        createdAt: DateTime.now(),
        targetRole: UserRole.customer,
      ),
    );
    notifyListeners();
  }

  // Admin Operations
  void addOrUpdateCustomer({
    String? existingId,
    required String name,
    required String phone,
    required String pickupStopId,
    required String dropoffStopId,
    String facultyOrWork = 'جامعة عين شمس',
  }) {
    if (existingId != null) {
      final idx = _customers.indexWhere((c) => c.id == existingId);
      if (idx != -1) {
        _customers[idx] = _customers[idx].copyWith(
          name: name,
          phone: phone,
          defaultPickupStopId: pickupStopId,
          defaultDropoffStopId: dropoffStopId,
          facultyOrWork: facultyOrWork,
        );
      }
    } else {
      final uid = _nextId('usr');
      final cid = _nextId('cust');
      _users.add(AppUser(
        id: uid,
        phone: phone,
        name: name,
        role: UserRole.customer,
      ));
      _customers.add(Customer(
        id: cid,
        userId: uid,
        name: name,
        phone: phone,
        defaultPickupStopId: pickupStopId,
        defaultDropoffStopId: dropoffStopId,
        facultyOrWork: facultyOrWork,
      ));
    }
    notifyListeners();
  }

  void createTrip({
    required String routeId,
    required String vehicleId,
    required String driverId,
    required TripDirection direction,
    required String departureTime,
    required String arrivalTime,
  }) {
    final vehicle = vehicleById(vehicleId);
    _trips.add(Trip(
      id: _nextId('trp'),
      routeId: routeId,
      vehicleId: vehicleId,
      driverId: driverId,
      direction: direction,
      departureTime: departureTime,
      arrivalTime: arrivalTime,
      date: DateTime.now(),
      totalSeats: vehicle?.seatCapacity ?? 14,
    ));
    notifyListeners();
  }

  void renewOrCreateSubscription({
    required String customerId,
    required PlanType planType,
    required PaymentMethod method,
    int preferredSeat = 3,
  }) {
    final now = DateTime.now();
    final calDays = planType == PlanType.weeklyRoundTrip
        ? 7
        : (planType == PlanType.monthlyRoundTrip ? 30 : 1);
    final opDays = planType == PlanType.weeklyRoundTrip
        ? 5
        : (planType == PlanType.monthlyRoundTrip ? 22 : 1);

    final subId = _nextId('sub');
    _subscriptions.insert(
      0,
      Subscription(
        id: subId,
        customerId: customerId,
        routeId: 'rte-1',
        planType: planType,
        startDate: now,
        endDate: now.add(Duration(days: calDays)),
        status: SubscriptionStatus.active,
        autoReserveSeat: true,
        preferredOutboundTime: '06:30 ص',
        preferredReturnTime: '02:30 م',
        preferredSeatNumber: preferredSeat,
        operatingDaysTotal: opDays,
        usedDays: 0,
        carryOverCredits: 0,
      ),
    );

    final receipt = 'RCP-${_idCounter + 700}';
    _payments.insert(
      0,
      Payment(
        id: _nextId('pay'),
        customerId: customerId,
        subscriptionId: subId,
        amountEgp: planType.priceEgp,
        method: method,
        status: PaymentStatus.confirmed,
        createdAt: now,
        confirmedAt: now,
        receiptNumber: receipt,
      ),
    );
    notifyListeners();
  }

  void toggleSubscriptionPause(String subscriptionId) {
    final idx = _subscriptions.indexWhere((s) => s.id == subscriptionId);
    if (idx == -1) return;
    final sub = _subscriptions[idx];
    final nextStatus = sub.status == SubscriptionStatus.active
        ? SubscriptionStatus.paused
        : SubscriptionStatus.active;
    _subscriptions[idx] = sub.copyWith(status: nextStatus);
    notifyListeners();
  }

  void addExpense({
    required String title,
    required String category,
    required double amountEgp,
    String? vehicleId,
  }) {
    _expenses.insert(
      0,
      Expense(
        id: _nextId('exp'),
        title: title,
        category: category,
        amountEgp: amountEgp,
        date: DateTime.now(),
        vehicleId: vehicleId,
        routeId: 'rte-1',
      ),
    );
    notifyListeners();
  }

  void resolveComplaint(String complaintId) {
    final idx = _complaints.indexWhere((c) => c.id == complaintId);
    if (idx == -1) return;
    _complaints[idx] = _complaints[idx].copyWith(isResolved: true);
    notifyListeners();
  }

  // Financial Metrics
  double get confirmedRevenue => _payments
      .where((p) => p.status == PaymentStatus.confirmed)
      .fold(0, (sum, p) => sum + p.amountEgp);

  double get todayRevenue {
    final now = DateTime.now();
    return _payments
        .where((p) =>
            p.status == PaymentStatus.confirmed &&
            p.createdAt.year == now.year &&
            p.createdAt.month == now.month &&
            p.createdAt.day == now.day)
        .fold(0, (sum, p) => sum + p.amountEgp);
  }

  double get totalExpenses =>
      _expenses.fold(0, (sum, e) => sum + e.amountEgp);

  double get netProfit => confirmedRevenue - totalExpenses;

  double get pendingAndOverdueAmount => _payments
      .where((p) =>
          p.status == PaymentStatus.pendingReview ||
          p.status == PaymentStatus.overdue)
      .fold(0, (sum, p) => sum + p.amountEgp);

  int get activeSubscribersCount =>
      _subscriptions.where((s) => s.status == SubscriptionStatus.active).length;

  Map<String, double> profitByVehicle() {
    final map = <String, double>{};
    for (final v in _vehicles) {
      final vehicleTripIds =
          _trips.where((t) => t.vehicleId == v.id).map((t) => t.id).toSet();
      double rev = 0;
      for (final b in _bookings) {
        if (b.status == BookingStatus.confirmed &&
            vehicleTripIds.contains(b.outboundTripId)) {
          rev += b.planType.priceEgp;
        }
      }
      final exp = _expenses
          .where((e) => e.vehicleId == v.id)
          .fold<double>(0, (s, e) => s + e.amountEgp);
      map[v.codeName] = rev - exp;
    }
    return map;
  }

  // Seed realistic initial data
  void _seedInitialData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    _routes.add(const BusRoute(
      id: 'rte-1',
      name: 'شبين القناطر ↔ جامعة عين شمس',
      origin: 'شبين القناطر',
      destination: 'جامعة عين شمس',
      distanceKm: 42,
    ));

    _stops.addAll(const [
      RouteStop(
        id: 'stp-1',
        routeId: 'rte-1',
        name: 'موقف شبين القناطر الرئيسي',
        order: 1,
        offsetMinutes: 0,
        isPickupZone: true,
      ),
      RouteStop(
        id: 'stp-2',
        routeId: 'rte-1',
        name: 'محطة طحانوب',
        order: 2,
        offsetMinutes: 10,
        isPickupZone: true,
      ),
      RouteStop(
        id: 'stp-3',
        routeId: 'rte-1',
        name: 'نوى - الطريق الرئيسي',
        order: 3,
        offsetMinutes: 18,
        isPickupZone: true,
      ),
      RouteStop(
        id: 'stp-4',
        routeId: 'rte-1',
        name: 'قليوب المحطة',
        order: 4,
        offsetMinutes: 30,
        isPickupZone: true,
      ),
      RouteStop(
        id: 'stp-5',
        routeId: 'rte-1',
        name: 'شبرا الخيمة (المؤسسة)',
        order: 5,
        offsetMinutes: 42,
        isPickupZone: true,
      ),
      RouteStop(
        id: 'stp-6',
        routeId: 'rte-1',
        name: 'المظلات',
        order: 6,
        offsetMinutes: 50,
        isPickupZone: false,
      ),
      RouteStop(
        id: 'stp-7',
        routeId: 'rte-1',
        name: 'الخلفاوي',
        order: 7,
        offsetMinutes: 56,
        isPickupZone: false,
      ),
      RouteStop(
        id: 'stp-8',
        routeId: 'rte-1',
        name: 'الدمرداش',
        order: 8,
        offsetMinutes: 66,
        isPickupZone: false,
      ),
      RouteStop(
        id: 'stp-10',
        routeId: 'rte-1',
        name: 'جامعة عين شمس (البوابة الرئيسية)',
        order: 9,
        offsetMinutes: 75,
        isPickupZone: false,
      ),
    ]);

    _vehicles.addAll(const [
      Vehicle(
        id: 'veh-1',
        plateNumber: 'ق ل ب 4821',
        modelName: 'تويوتا هاي إيس 2024',
        seatCapacity: 14,
        codeName: 'باشا 01 (هاي إيس)',
      ),
      Vehicle(
        id: 'veh-2',
        plateNumber: 'ق ل ب 7930',
        modelName: 'تويوتا كوستر 2023',
        seatCapacity: 18,
        codeName: 'باشا 02 (كوستر)',
      ),
      Vehicle(
        id: 'veh-3',
        plateNumber: 'ق ل ب 1159',
        modelName: 'تويوتا هاي إيس 2025',
        seatCapacity: 6,
        codeName: 'باشا 03 (ميني VIP)',
      ),
    ]);

    _drivers.addAll(const [
      Driver(
        id: 'drv-1',
        userId: 'usr-d1',
        name: 'كابتن أحمد سلامة',
        phone: '01098765432',
        licenseNumber: 'DRV-44910',
        officeSupportPhone: '01001122334',
      ),
      Driver(
        id: 'drv-2',
        userId: 'usr-d2',
        name: 'كابتن محمود فتحي',
        phone: '01122334455',
        licenseNumber: 'DRV-51022',
        officeSupportPhone: '01001122334',
      ),
    ]);

    _users.addAll(const [
      AppUser(
        id: 'usr-adm-1',
        phone: '01001122334',
        name: 'أ. مصطفى (مدير المكتب)',
        role: UserRole.admin,
      ),
      AppUser(
        id: 'usr-d1',
        phone: '01098765432',
        name: 'كابتن أحمد سلامة',
        role: UserRole.driver,
      ),
      AppUser(
        id: 'usr-d2',
        phone: '01122334455',
        name: 'كابتن محمود فتحي',
        role: UserRole.driver,
      ),
      AppUser(
        id: 'usr-c1',
        phone: '01012345678',
        name: 'زياد محمد عبد الله',
        email: 'ziad.basha@gmail.com',
        role: UserRole.customer,
      ),
      AppUser(
        id: 'usr-c2',
        phone: '01055667788',
        name: 'سلمى إبراهيم حسن',
        role: UserRole.customer,
      ),
      AppUser(
        id: 'usr-c3',
        phone: '01144556677',
        name: 'كريم مصطفى السيد',
        role: UserRole.customer,
      ),
      AppUser(
        id: 'usr-c4',
        phone: '01233445566',
        name: 'نورهان علي طه',
        role: UserRole.customer,
      ),
      AppUser(
        id: 'usr-c5',
        phone: '01511223344',
        name: 'محمد حسام الدين',
        role: UserRole.customer,
      ),
    ]);

    _customers.addAll(const [
      Customer(
        id: 'cust-1',
        userId: 'usr-c1',
        name: 'زياد محمد عبد الله',
        phone: '01012345678',
        defaultPickupStopId: 'stp-1',
        defaultDropoffStopId: 'stp-10',
        facultyOrWork: 'كلية الهندسة - جامعة عين شمس',
      ),
      Customer(
        id: 'cust-2',
        userId: 'usr-c2',
        name: 'سلمى إبراهيم حسن',
        phone: '01055667788',
        defaultPickupStopId: 'stp-2',
        defaultDropoffStopId: 'stp-10',
        facultyOrWork: 'كلية التجارة - جامعة عين شمس',
      ),
      Customer(
        id: 'cust-3',
        userId: 'usr-c3',
        name: 'كريم مصطفى السيد',
        phone: '01144556677',
        defaultPickupStopId: 'stp-1',
        defaultDropoffStopId: 'stp-8',
        facultyOrWork: 'مستشفى الدمرداش الجامعي',
      ),
      Customer(
        id: 'cust-4',
        userId: 'usr-c4',
        name: 'نورهان علي طه',
        phone: '01233445566',
        defaultPickupStopId: 'stp-3',
        defaultDropoffStopId: 'stp-10',
        facultyOrWork: 'كلية الألسن - جامعة عين شمس',
      ),
      Customer(
        id: 'cust-5',
        userId: 'usr-c5',
        name: 'محمد حسام الدين',
        phone: '01511223344',
        defaultPickupStopId: 'stp-1',
        defaultDropoffStopId: 'stp-10',
        facultyOrWork: 'كلية الحقوق - جامعة عين شمس',
      ),
    ]);

    _trips.addAll([
      Trip(
        id: 'trp-out-1',
        routeId: 'rte-1',
        vehicleId: 'veh-1',
        driverId: 'drv-1',
        direction: TripDirection.outbound,
        departureTime: '06:30 ص',
        arrivalTime: '07:45 ص',
        date: today,
        totalSeats: 14,
        status: TripStatus.inProgress,
      ),
      Trip(
        id: 'trp-out-2',
        routeId: 'rte-1',
        vehicleId: 'veh-2',
        driverId: 'drv-2',
        direction: TripDirection.outbound,
        departureTime: '07:30 ص',
        arrivalTime: '08:45 ص',
        date: today,
        totalSeats: 18,
        status: TripStatus.scheduled,
      ),
      Trip(
        id: 'trp-out-full',
        routeId: 'rte-1',
        vehicleId: 'veh-3',
        driverId: 'drv-1',
        direction: TripDirection.outbound,
        departureTime: '08:15 ص',
        arrivalTime: '09:30 ص',
        date: today,
        totalSeats: 4,
        status: TripStatus.scheduled,
      ),
      Trip(
        id: 'trp-ret-1',
        routeId: 'rte-1',
        vehicleId: 'veh-1',
        driverId: 'drv-1',
        direction: TripDirection.inbound,
        departureTime: '02:30 م',
        arrivalTime: '03:45 م',
        date: today,
        totalSeats: 14,
        status: TripStatus.scheduled,
      ),
      Trip(
        id: 'trp-ret-2',
        routeId: 'rte-1',
        vehicleId: 'veh-2',
        driverId: 'drv-2',
        direction: TripDirection.inbound,
        departureTime: '04:00 م',
        arrivalTime: '05:15 م',
        date: today,
        totalSeats: 18,
        status: TripStatus.scheduled,
      ),
    ]);

    // Seed subscriptions (cust-1 active monthly, cust-2 expiring soon in 2 days!)
    _subscriptions.addAll([
      Subscription(
        id: 'sub-1',
        customerId: 'cust-1',
        routeId: 'rte-1',
        planType: PlanType.monthlyRoundTrip,
        startDate: today.subtract(const Duration(days: 12)),
        endDate: today.add(const Duration(days: 18)),
        status: SubscriptionStatus.active,
        autoReserveSeat: true,
        preferredOutboundTime: '06:30 ص',
        preferredReturnTime: '02:30 م',
        preferredSeatNumber: 2,
        operatingDaysTotal: 22,
        usedDays: 9,
        carryOverCredits: 1,
      ),
      Subscription(
        id: 'sub-2',
        customerId: 'cust-2',
        routeId: 'rte-1',
        planType: PlanType.weeklyRoundTrip,
        startDate: today.subtract(const Duration(days: 5)),
        endDate: today.add(const Duration(days: 2)),
        status: SubscriptionStatus.active,
        autoReserveSeat: true,
        preferredOutboundTime: '06:30 ص',
        preferredReturnTime: '02:30 م',
        preferredSeatNumber: 4,
        operatingDaysTotal: 5,
        usedDays: 4,
        carryOverCredits: 0,
      ),
    ]);

    // Seed confirmed bookings & E-Tickets for Ziad (cust-1), Salma (cust-2), Karim (cust-3)
    final b1 = Booking(
      id: 'bkg-1',
      customerId: 'cust-1',
      outboundTripId: 'trp-out-1',
      returnTripId: 'trp-ret-1',
      pickupStopId: 'stp-1',
      dropoffStopId: 'stp-10',
      outboundSeatNumber: 2,
      returnSeatNumber: 2,
      planType: PlanType.monthlyRoundTrip,
      bookingDate: today,
      status: BookingStatus.confirmed,
      subscriptionId: 'sub-1',
      paymentId: 'pay-1',
      policyNote: 'حجز تلقائي ضمن الاشتراك الشهري (مقعد ثابت رقم 2)',
    );
    final b2 = Booking(
      id: 'bkg-2',
      customerId: 'cust-2',
      outboundTripId: 'trp-out-1',
      returnTripId: 'trp-ret-1',
      pickupStopId: 'stp-2',
      dropoffStopId: 'stp-10',
      outboundSeatNumber: 4,
      returnSeatNumber: 4,
      planType: PlanType.weeklyRoundTrip,
      bookingDate: today,
      status: BookingStatus.confirmed,
      subscriptionId: 'sub-2',
      paymentId: 'pay-2',
    );
    final b3 = Booking(
      id: 'bkg-3',
      customerId: 'cust-3',
      outboundTripId: 'trp-out-1',
      returnTripId: 'trp-ret-1',
      pickupStopId: 'stp-1',
      dropoffStopId: 'stp-8',
      outboundSeatNumber: 5,
      returnSeatNumber: 5,
      planType: PlanType.dailyRoundTrip,
      bookingDate: today,
      status: BookingStatus.confirmed,
      paymentId: 'pay-3',
    );
    // Pending transfer proof booking for Nourhan (cust-4)
    final b4 = Booking(
      id: 'bkg-4',
      customerId: 'cust-4',
      outboundTripId: 'trp-out-2',
      returnTripId: 'trp-ret-2',
      pickupStopId: 'stp-3',
      dropoffStopId: 'stp-10',
      outboundSeatNumber: 6,
      returnSeatNumber: 6,
      planType: PlanType.dailyRoundTrip,
      bookingDate: today,
      status: BookingStatus.pendingPayment,
      paymentId: 'pay-4',
    );

    // Fill all 4 seats on trp-out-full so waitlist can be demonstrated immediately
    final fullBookings = [
      Booking(
        id: 'bkg-f1',
        customerId: 'cust-2',
        outboundTripId: 'trp-out-full',
        pickupStopId: 'stp-1',
        dropoffStopId: 'stp-10',
        outboundSeatNumber: 1,
        planType: PlanType.dailyOneWay,
        bookingDate: today,
        status: BookingStatus.confirmed,
      ),
      Booking(
        id: 'bkg-f2',
        customerId: 'cust-3',
        outboundTripId: 'trp-out-full',
        pickupStopId: 'stp-1',
        dropoffStopId: 'stp-10',
        outboundSeatNumber: 2,
        planType: PlanType.dailyOneWay,
        bookingDate: today,
        status: BookingStatus.confirmed,
      ),
      Booking(
        id: 'bkg-f3',
        customerId: 'cust-4',
        outboundTripId: 'trp-out-full',
        pickupStopId: 'stp-1',
        dropoffStopId: 'stp-10',
        outboundSeatNumber: 3,
        planType: PlanType.dailyOneWay,
        bookingDate: today,
        status: BookingStatus.confirmed,
      ),
      Booking(
        id: 'bkg-f4',
        customerId: 'cust-5',
        outboundTripId: 'trp-out-full',
        pickupStopId: 'stp-1',
        dropoffStopId: 'stp-10',
        outboundSeatNumber: 4,
        planType: PlanType.dailyOneWay,
        bookingDate: today,
        status: BookingStatus.confirmed,
      ),
    ];

    _bookings.addAll([b1, b2, b3, b4, ...fullBookings]);

    _payments.addAll([
      Payment(
        id: 'pay-1',
        customerId: 'cust-1',
        bookingId: 'bkg-1',
        subscriptionId: 'sub-1',
        amountEgp: 1400,
        method: PaymentMethod.instaPay,
        status: PaymentStatus.confirmed,
        createdAt: today.subtract(const Duration(days: 12)),
        confirmedAt: today.subtract(const Duration(days: 12)),
        transferRef: 'INSTA-983412',
        proofLabel: 'إيصال إنستا باي #983412',
        receiptNumber: 'RCP-1001',
      ),
      Payment(
        id: 'pay-2',
        customerId: 'cust-2',
        bookingId: 'bkg-2',
        subscriptionId: 'sub-2',
        amountEgp: 400,
        method: PaymentMethod.cashOffice,
        status: PaymentStatus.confirmed,
        createdAt: today.subtract(const Duration(days: 5)),
        confirmedAt: today.subtract(const Duration(days: 5)),
        receiptNumber: 'RCP-1002',
      ),
      Payment(
        id: 'pay-3',
        customerId: 'cust-3',
        bookingId: 'bkg-3',
        amountEgp: 150,
        method: PaymentMethod.vodafoneCash,
        status: PaymentStatus.confirmed,
        createdAt: now.subtract(const Duration(hours: 2)),
        confirmedAt: now.subtract(const Duration(hours: 1)),
        transferRef: 'VF-774120',
        proofLabel: 'صورة تحويل فودافون كاش #774120',
        receiptNumber: 'RCP-1003',
      ),
      Payment(
        id: 'pay-4',
        customerId: 'cust-4',
        bookingId: 'bkg-4',
        amountEgp: 150,
        method: PaymentMethod.instaPay,
        status: PaymentStatus.pendingReview,
        createdAt: now.subtract(const Duration(minutes: 25)),
        transferRef: 'INSTA-551908',
        proofLabel: 'صورة تحويل إنستا باي - 150 ج.م',
      ),
      Payment(
        id: 'pay-5',
        customerId: 'cust-5',
        amountEgp: 400,
        method: PaymentMethod.cashOffice,
        status: PaymentStatus.overdue,
        createdAt: today.subtract(const Duration(days: 2)),
      ),
    ]);

    // Issue separate Outbound & Return E-Tickets for confirmed bookings
    _issueTicketsForBooking(b1);
    _issueTicketsForBooking(b2);
    _issueTicketsForBooking(b3);

    // Mark Salma (cust-2) as already scanned/boarded on outbound trip trp-out-1
    final salmaOutIdx = _tickets.indexWhere(
      (t) => t.customerId == 'cust-2' && t.tripId == 'trp-out-1',
    );
    if (salmaOutIdx != -1) {
      final t = _tickets[salmaOutIdx];
      _tickets[salmaOutIdx] = t.copyWith(
        status: TicketStatus.used,
        scannedAt: now.subtract(const Duration(minutes: 18)),
        scannedByDriverId: 'drv-1',
      );
      final attIdx = _attendance.indexWhere((a) => a.ticketId == t.id);
      if (attIdx != -1) {
        _attendance[attIdx] = _attendance[attIdx].copyWith(
          status: AttendanceStatus.boarded,
          updatedAt: now.subtract(const Duration(minutes: 18)),
          note: 'صعد من محطة طحانوب',
        );
      }
      _auditLogs.insert(
        0,
        AuditLogEntry(
          id: _nextId('aud'),
          action: AuditActionType.qrScannedOnline,
          actorName: 'كابتن أحمد سلامة',
          actorRole: UserRole.driver,
          summary:
              'صعود الراكب سلمى إبراهيم حسن (مقعد 4) بتذكرة ${t.ticketCode}',
          timestamp: now.subtract(const Duration(minutes: 18)),
          ticketCode: t.ticketCode,
          tripId: t.tripId,
        ),
      );
    }

    _expenses.addAll([
      Expense(
        id: 'exp-1',
        title: 'تفويل سولار وبنزين',
        category: 'وقود',
        amountEgp: 480,
        date: today,
        vehicleId: 'veh-1',
        routeId: 'rte-1',
      ),
      Expense(
        id: 'exp-2',
        title: 'كارتة طريق ورسوم موقف',
        category: 'تشغيل',
        amountEgp: 120,
        date: today,
        vehicleId: 'veh-2',
        routeId: 'rte-1',
      ),
      Expense(
        id: 'exp-3',
        title: 'صيانة دورية وتغيير زيت',
        category: 'صيانة',
        amountEgp: 350,
        date: today.subtract(const Duration(days: 1)),
        vehicleId: 'veh-1',
        routeId: 'rte-1',
      ),
    ]);

    _notifications.addAll([
      NotificationItem(
        id: 'ntf-1',
        title: 'رحلة الذهاب 06:30 ص بدأت التحرك',
        body:
            'السيارة باشا 01 (تويوتا هاي إيس) تحركت من موقف شبين القناطر. تذكرتك جاهزة للمسح.',
        createdAt: now.subtract(const Duration(minutes: 20)),
        targetRole: UserRole.customer,
      ),
      NotificationItem(
        id: 'ntf-2',
        title: 'تنبيه: اشتراك قريب الانتهاء',
        body: 'اشتراك العميلة سلمى إبراهيم ينتهي خلال يومين.',
        createdAt: now.subtract(const Duration(hours: 1)),
        targetRole: UserRole.admin,
      ),
    ]);

    _complaints.add(
      Complaint(
        id: 'cmp-1',
        senderName: 'كابتن أحمد سلامة',
        senderRole: UserRole.driver,
        title: 'زحام مروري عند مدخل شبرا الخيمة',
        details: 'تأخير متوقع 10 دقائق بسبب أعمال الطريق الدائري.',
        createdAt: now.subtract(const Duration(minutes: 35)),
        tripId: 'trp-out-1',
      ),
    );
  }
}
