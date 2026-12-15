import 'package:flutter/foundation.dart';

enum UserRole { customer, driver, admin }

enum TripDirection { outbound, inbound }

extension TripDirectionX on TripDirection {
  String get labelAr =>
      this == TripDirection.outbound ? 'ذهاب' : 'عودة';
  String get fullLabelAr => this == TripDirection.outbound
      ? 'ذهاب (شبين القناطر ← جامعة عين شمس)'
      : 'عودة (جامعة عين شمس ← شبين القناطر)';
  String get code => this == TripDirection.outbound ? 'OUT' : 'RET';
}

enum PlanType {
  dailyOneWay,
  dailyRoundTrip,
  weeklyRoundTrip,
  monthlyRoundTrip,
}

extension PlanTypeX on PlanType {
  String get labelAr {
    switch (this) {
      case PlanType.dailyOneWay:
        return 'يومي ذهاب فقط';
      case PlanType.dailyRoundTrip:
        return 'يومي ذهاب وعودة';
      case PlanType.weeklyRoundTrip:
        return 'أسبوعي ذهاب وعودة';
      case PlanType.monthlyRoundTrip:
        return 'شهري ذهاب وعودة';
    }
  }

  String get subtitleAr {
    switch (this) {
      case PlanType.dailyOneWay:
        return 'رحلة ذهاب واحدة بمقعد محجوز';
      case PlanType.dailyRoundTrip:
        return 'تذكرتان منفصلتان (ذهاب + عودة)';
      case PlanType.weeklyRoundTrip:
        return '5 أيام تشغيل ذهاب وعودة + حجز تلقائي';
      case PlanType.monthlyRoundTrip:
        return 'أيام التشغيل طوال الشهر ذهاب وعودة';
    }
  }

  double get priceEgp {
    switch (this) {
      case PlanType.dailyOneWay:
        return 120;
      case PlanType.dailyRoundTrip:
        return 150;
      case PlanType.weeklyRoundTrip:
        return 400;
      case PlanType.monthlyRoundTrip:
        return 1400;
    }
  }

  bool get isSubscription =>
      this == PlanType.weeklyRoundTrip || this == PlanType.monthlyRoundTrip;

  bool get includesReturn => this != PlanType.dailyOneWay;
}

enum PaymentMethod { cashOffice, instaPay, vodafoneCash, bankTransfer }

extension PaymentMethodX on PaymentMethod {
  String get labelAr {
    switch (this) {
      case PaymentMethod.cashOffice:
        return 'نقدًا في المكتب';
      case PaymentMethod.instaPay:
        return 'إنستا باي (InstaPay)';
      case PaymentMethod.vodafoneCash:
        return 'فودافون كاش';
      case PaymentMethod.bankTransfer:
        return 'تحويل بنكي';
    }
  }

  bool get requiresProof => this != PaymentMethod.cashOffice;
}

enum PaymentStatus { pendingReview, confirmed, rejected, overdue }

extension PaymentStatusX on PaymentStatus {
  String get labelAr {
    switch (this) {
      case PaymentStatus.pendingReview:
        return 'بانتظار المراجعة';
      case PaymentStatus.confirmed:
        return 'تم التأكيد';
      case PaymentStatus.rejected:
        return 'مرفوض';
      case PaymentStatus.overdue:
        return 'متأخر السداد';
    }
  }
}

enum BookingStatus { pendingPayment, confirmed, waitlisted, cancelled, completed }

extension BookingStatusX on BookingStatus {
  String get labelAr {
    switch (this) {
      case BookingStatus.pendingPayment:
        return 'بانتظار تأكيد الدفع';
      case BookingStatus.confirmed:
        return 'مؤكد';
      case BookingStatus.waitlisted:
        return 'قائمة انتظار';
      case BookingStatus.cancelled:
        return 'ملغي';
      case BookingStatus.completed:
        return 'مكتمل';
    }
  }
}

enum SubscriptionStatus { active, paused, expired }

extension SubscriptionStatusX on SubscriptionStatus {
  String get labelAr {
    switch (this) {
      case SubscriptionStatus.active:
        return 'نشط';
      case SubscriptionStatus.paused:
        return 'متوقف مؤقتًا';
      case SubscriptionStatus.expired:
        return 'منتهي';
    }
  }
}

enum TripStatus { scheduled, inProgress, completed, delayed }

extension TripStatusX on TripStatus {
  String get labelAr {
    switch (this) {
      case TripStatus.scheduled:
        return 'مجدولة';
      case TripStatus.inProgress:
        return 'الرحلة جارية';
      case TripStatus.completed:
        return 'مكتملة';
      case TripStatus.delayed:
        return 'متأخرة';
    }
  }
}

enum TicketStatus { valid, used, cancelled, expired }

extension TicketStatusX on TicketStatus {
  String get labelAr {
    switch (this) {
      case TicketStatus.valid:
        return 'صالحة للركوب';
      case TicketStatus.used:
        return 'تم المسح (صعد)';
      case TicketStatus.cancelled:
        return 'ملغاة';
      case TicketStatus.expired:
        return 'منتهية';
    }
  }
}

enum AttendanceStatus { notBoarded, boarded, absent, excused }

extension AttendanceStatusX on AttendanceStatus {
  String get labelAr {
    switch (this) {
      case AttendanceStatus.notBoarded:
        return 'لم يصعد بعد';
      case AttendanceStatus.boarded:
        return 'صعد الحافلة';
      case AttendanceStatus.absent:
        return 'غائب';
      case AttendanceStatus.excused:
        return 'معتذر مسبقًا';
    }
  }
}

enum AuditActionType {
  ticketIssued,
  qrScannedOnline,
  qrScannedOffline,
  duplicateScanBlocked,
  invalidScanRejected,
  offlineScanSynced,
  ticketPrinted,
  paymentConfirmed,
  paymentRejected,
  bookingCancelled,
  attendanceManualUpdate,
}

extension AuditActionTypeX on AuditActionType {
  String get labelAr {
    switch (this) {
      case AuditActionType.ticketIssued:
        return 'إصدار تذكرة إلكترونية';
      case AuditActionType.qrScannedOnline:
        return 'مسح QR (تحقق متصل)';
      case AuditActionType.qrScannedOffline:
        return 'مسح QR (تحقق احتياطي أوفلاين)';
      case AuditActionType.duplicateScanBlocked:
        return 'منع إعادة استخدام تذكرة';
      case AuditActionType.invalidScanRejected:
        return 'رفض تذكرة غير صالحة';
      case AuditActionType.offlineScanSynced:
        return 'مزامنة مسح أوفلاين';
      case AuditActionType.ticketPrinted:
        return 'طباعة تذكرة من المكتب';
      case AuditActionType.paymentConfirmed:
        return 'تأكيد دفع';
      case AuditActionType.paymentRejected:
        return 'رفض إثبات دفع';
      case AuditActionType.bookingCancelled:
        return 'إلغاء حجز';
      case AuditActionType.attendanceManualUpdate:
        return 'تعديل حضور يدوي';
    }
  }
}

enum AuthProviderType { phoneOtp, google }

@immutable
class AppUser {
  const AppUser({
    required this.id,
    required this.phone,
    required this.name,
    required this.role,
    this.email,
    this.authProvider = AuthProviderType.phoneOtp,
    this.isVerified = true,
  });

  final String id;
  final String phone;
  final String name;
  final UserRole role;
  final String? email;
  final AuthProviderType authProvider;
  final bool isVerified;
}

@immutable
class Customer {
  const Customer({
    required this.id,
    required this.userId,
    required this.name,
    required this.phone,
    required this.defaultPickupStopId,
    required this.defaultDropoffStopId,
    this.facultyOrWork = 'جامعة عين شمس',
    this.notes = '',
  });

  final String id;
  final String userId;
  final String name;
  final String phone;
  final String defaultPickupStopId;
  final String defaultDropoffStopId;
  final String facultyOrWork;
  final String notes;

  Customer copyWith({
    String? name,
    String? phone,
    String? defaultPickupStopId,
    String? defaultDropoffStopId,
    String? facultyOrWork,
    String? notes,
  }) {
    return Customer(
      id: id,
      userId: userId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      defaultPickupStopId: defaultPickupStopId ?? this.defaultPickupStopId,
      defaultDropoffStopId: defaultDropoffStopId ?? this.defaultDropoffStopId,
      facultyOrWork: facultyOrWork ?? this.facultyOrWork,
      notes: notes ?? this.notes,
    );
  }
}

@immutable
class Driver {
  const Driver({
    required this.id,
    required this.userId,
    required this.name,
    required this.phone,
    required this.licenseNumber,
    required this.officeSupportPhone,
  });

  final String id;
  final String userId;
  final String name;
  final String phone;
  final String licenseNumber;
  final String officeSupportPhone;
}

@immutable
class Vehicle {
  const Vehicle({
    required this.id,
    required this.plateNumber,
    required this.modelName,
    required this.seatCapacity,
    required this.codeName,
  });

  final String id;
  final String plateNumber;
  final String modelName;
  final int seatCapacity;
  final String codeName;
}

@immutable
class RouteStop {
  const RouteStop({
    required this.id,
    required this.routeId,
    required this.name,
    required this.order,
    required this.offsetMinutes,
    required this.isPickupZone,
  });

  final String id;
  final String routeId;
  final String name;
  final int order;
  final int offsetMinutes;
  final bool isPickupZone;
}

@immutable
class BusRoute {
  const BusRoute({
    required this.id,
    required this.name,
    required this.origin,
    required this.destination,
    required this.distanceKm,
  });

  final String id;
  final String name;
  final String origin;
  final String destination;
  final int distanceKm;
}

@immutable
class Trip {
  const Trip({
    required this.id,
    required this.routeId,
    required this.vehicleId,
    required this.driverId,
    required this.direction,
    required this.departureTime,
    required this.arrivalTime,
    required this.date,
    required this.totalSeats,
    this.status = TripStatus.scheduled,
    this.delayMinutes = 0,
    this.delayNote,
  });

  final String id;
  final String routeId;
  final String vehicleId;
  final String driverId;
  final TripDirection direction;
  final String departureTime;
  final String arrivalTime;
  final DateTime date;
  final int totalSeats;
  final TripStatus status;
  final int delayMinutes;
  final String? delayNote;

  Trip copyWith({
    String? vehicleId,
    String? driverId,
    String? departureTime,
    String? arrivalTime,
    int? totalSeats,
    TripStatus? status,
    int? delayMinutes,
    String? delayNote,
  }) {
    return Trip(
      id: id,
      routeId: routeId,
      vehicleId: vehicleId ?? this.vehicleId,
      driverId: driverId ?? this.driverId,
      direction: direction,
      departureTime: departureTime ?? this.departureTime,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      date: date,
      totalSeats: totalSeats ?? this.totalSeats,
      status: status ?? this.status,
      delayMinutes: delayMinutes ?? this.delayMinutes,
      delayNote: delayNote ?? this.delayNote,
    );
  }
}

@immutable
class Booking {
  const Booking({
    required this.id,
    required this.customerId,
    required this.outboundTripId,
    this.returnTripId,
    required this.pickupStopId,
    required this.dropoffStopId,
    required this.outboundSeatNumber,
    this.returnSeatNumber,
    required this.planType,
    required this.bookingDate,
    required this.status,
    this.subscriptionId,
    this.paymentId,
    this.waitlistPosition,
    this.policyNote,
  });

  final String id;
  final String customerId;
  final String outboundTripId;
  final String? returnTripId;
  final String pickupStopId;
  final String dropoffStopId;
  final int outboundSeatNumber;
  final int? returnSeatNumber;
  final PlanType planType;
  final DateTime bookingDate;
  final BookingStatus status;
  final String? subscriptionId;
  final String? paymentId;
  final int? waitlistPosition;
  final String? policyNote;

  Booking copyWith({
    BookingStatus? status,
    int? outboundSeatNumber,
    int? returnSeatNumber,
    String? paymentId,
    int? waitlistPosition,
    String? policyNote,
  }) {
    return Booking(
      id: id,
      customerId: customerId,
      outboundTripId: outboundTripId,
      returnTripId: returnTripId,
      pickupStopId: pickupStopId,
      dropoffStopId: dropoffStopId,
      outboundSeatNumber: outboundSeatNumber ?? this.outboundSeatNumber,
      returnSeatNumber: returnSeatNumber ?? this.returnSeatNumber,
      planType: planType,
      bookingDate: bookingDate,
      status: status ?? this.status,
      subscriptionId: subscriptionId,
      paymentId: paymentId ?? this.paymentId,
      waitlistPosition: waitlistPosition,
      policyNote: policyNote ?? this.policyNote,
    );
  }
}

@immutable
class Subscription {
  const Subscription({
    required this.id,
    required this.customerId,
    required this.routeId,
    required this.planType,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.autoReserveSeat,
    required this.preferredOutboundTime,
    required this.preferredReturnTime,
    required this.preferredSeatNumber,
    required this.operatingDaysTotal,
    required this.usedDays,
    required this.carryOverCredits,
  });

  final String id;
  final String customerId;
  final String routeId;
  final PlanType planType;
  final DateTime startDate;
  final DateTime endDate;
  final SubscriptionStatus status;
  final bool autoReserveSeat;
  final String preferredOutboundTime;
  final String preferredReturnTime;
  final int preferredSeatNumber;
  final int operatingDaysTotal;
  final int usedDays;
  final int carryOverCredits;

  int daysRemaining(DateTime now) {
    final diff = endDate.difference(DateTime(now.year, now.month, now.day)).inDays;
    return diff < 0 ? 0 : diff;
  }

  bool isExpiringSoon(DateTime now) =>
      status == SubscriptionStatus.active && daysRemaining(now) <= 3;

  Subscription copyWith({
    DateTime? startDate,
    DateTime? endDate,
    SubscriptionStatus? status,
    bool? autoReserveSeat,
    int? usedDays,
    int? carryOverCredits,
  }) {
    return Subscription(
      id: id,
      customerId: customerId,
      routeId: routeId,
      planType: planType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      autoReserveSeat: autoReserveSeat ?? this.autoReserveSeat,
      preferredOutboundTime: preferredOutboundTime,
      preferredReturnTime: preferredReturnTime,
      preferredSeatNumber: preferredSeatNumber,
      operatingDaysTotal: operatingDaysTotal,
      usedDays: usedDays ?? this.usedDays,
      carryOverCredits: carryOverCredits ?? this.carryOverCredits,
    );
  }
}

@immutable
class Payment {
  const Payment({
    required this.id,
    required this.customerId,
    this.bookingId,
    this.subscriptionId,
    required this.amountEgp,
    required this.method,
    required this.status,
    required this.createdAt,
    this.confirmedAt,
    this.transferRef,
    this.proofLabel,
    this.receiptNumber,
    this.rejectionReason,
  });

  final String id;
  final String customerId;
  final String? bookingId;
  final String? subscriptionId;
  final double amountEgp;
  final PaymentMethod method;
  final PaymentStatus status;
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final String? transferRef;
  final String? proofLabel;
  final String? receiptNumber;
  final String? rejectionReason;

  Payment copyWith({
    PaymentStatus? status,
    DateTime? confirmedAt,
    String? receiptNumber,
    String? rejectionReason,
  }) {
    return Payment(
      id: id,
      customerId: customerId,
      bookingId: bookingId,
      subscriptionId: subscriptionId,
      amountEgp: amountEgp,
      method: method,
      status: status ?? this.status,
      createdAt: createdAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      transferRef: transferRef,
      proofLabel: proofLabel,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }
}

@immutable
class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.category,
    required this.amountEgp,
    required this.date,
    this.vehicleId,
    this.routeId,
  });

  final String id;
  final String title;
  final String category;
  final double amountEgp;
  final DateTime date;
  final String? vehicleId;
  final String? routeId;
}

@immutable
class ETicket {
  const ETicket({
    required this.id,
    required this.ticketCode,
    required this.qrPayload,
    required this.offlinePin,
    required this.signature,
    required this.bookingId,
    required this.customerId,
    required this.tripId,
    required this.direction,
    required this.seatNumber,
    required this.pickupStopName,
    required this.dropoffStopName,
    required this.travelDate,
    required this.departureTime,
    required this.status,
    required this.issuedAt,
    this.scannedAt,
    this.scannedByDriverId,
    this.verifiedOffline = false,
    this.syncedToBackend = true,
    this.printCount = 0,
  });

  final String id;
  final String ticketCode;
  final String qrPayload;
  final String offlinePin;
  final String signature;
  final String bookingId;
  final String customerId;
  final String tripId;
  final TripDirection direction;
  final int seatNumber;
  final String pickupStopName;
  final String dropoffStopName;
  final DateTime travelDate;
  final String departureTime;
  final TicketStatus status;
  final DateTime issuedAt;
  final DateTime? scannedAt;
  final String? scannedByDriverId;
  final bool verifiedOffline;
  final bool syncedToBackend;
  final int printCount;

  ETicket copyWith({
    TicketStatus? status,
    DateTime? scannedAt,
    String? scannedByDriverId,
    bool? verifiedOffline,
    bool? syncedToBackend,
    int? printCount,
  }) {
    return ETicket(
      id: id,
      ticketCode: ticketCode,
      qrPayload: qrPayload,
      offlinePin: offlinePin,
      signature: signature,
      bookingId: bookingId,
      customerId: customerId,
      tripId: tripId,
      direction: direction,
      seatNumber: seatNumber,
      pickupStopName: pickupStopName,
      dropoffStopName: dropoffStopName,
      travelDate: travelDate,
      departureTime: departureTime,
      status: status ?? this.status,
      issuedAt: issuedAt,
      scannedAt: scannedAt ?? this.scannedAt,
      scannedByDriverId: scannedByDriverId ?? this.scannedByDriverId,
      verifiedOffline: verifiedOffline ?? this.verifiedOffline,
      syncedToBackend: syncedToBackend ?? this.syncedToBackend,
      printCount: printCount ?? this.printCount,
    );
  }
}

@immutable
class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.tripId,
    required this.customerId,
    required this.ticketId,
    required this.seatNumber,
    required this.status,
    this.updatedAt,
    this.note,
  });

  final String id;
  final String tripId;
  final String customerId;
  final String ticketId;
  final int seatNumber;
  final AttendanceStatus status;
  final DateTime? updatedAt;
  final String? note;

  AttendanceRecord copyWith({
    AttendanceStatus? status,
    DateTime? updatedAt,
    String? note,
  }) {
    return AttendanceRecord(
      id: id,
      tripId: tripId,
      customerId: customerId,
      ticketId: ticketId,
      seatNumber: seatNumber,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
      note: note ?? this.note,
    );
  }
}

@immutable
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.targetRole,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final UserRole targetRole;
  final bool isRead;

  NotificationItem copyWith({bool? isRead}) {
    return NotificationItem(
      id: id,
      title: title,
      body: body,
      createdAt: createdAt,
      targetRole: targetRole,
      isRead: isRead ?? this.isRead,
    );
  }
}

@immutable
class Complaint {
  const Complaint({
    required this.id,
    required this.senderName,
    required this.senderRole,
    required this.title,
    required this.details,
    required this.createdAt,
    this.tripId,
    this.isResolved = false,
  });

  final String id;
  final String senderName;
  final UserRole senderRole;
  final String title;
  final String details;
  final DateTime createdAt;
  final String? tripId;
  final bool isResolved;

  Complaint copyWith({bool? isResolved}) {
    return Complaint(
      id: id,
      senderName: senderName,
      senderRole: senderRole,
      title: title,
      details: details,
      createdAt: createdAt,
      tripId: tripId,
      isResolved: isResolved ?? this.isResolved,
    );
  }
}

@immutable
class AuditLogEntry {
  const AuditLogEntry({
    required this.id,
    required this.action,
    required this.actorName,
    required this.actorRole,
    required this.summary,
    required this.timestamp,
    this.ticketCode,
    this.tripId,
    this.isOffline = false,
  });

  final String id;
  final AuditActionType action;
  final String actorName;
  final UserRole actorRole;
  final String summary;
  final DateTime timestamp;
  final String? ticketCode;
  final String? tripId;
  final bool isOffline;
}

@immutable
class ScanVerificationResult {
  const ScanVerificationResult({
    required this.isValid,
    required this.title,
    required this.message,
    this.ticket,
    this.customer,
    this.wasOffline = false,
    this.isDuplicate = false,
  });

  final bool isValid;
  final String title;
  final String message;
  final ETicket? ticket;
  final Customer? customer;
  final bool wasOffline;
  final bool isDuplicate;
}
