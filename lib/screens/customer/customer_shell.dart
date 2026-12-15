import 'package:material_ui/material_ui.dart';
import '../../models/basha_models.dart';
import '../../state/basha_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/basha_common.dart';
import 'booking_flow_screen.dart';
import 'customer_tickets_tab.dart';

class CustomerShell extends StatefulWidget {
  const CustomerShell({super.key, required this.store});

  final BashaStore store;

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final customer = store.activeCustomer;
    final customerNotifications = store.notifications
        .where((n) => n.targetRole == UserRole.customer)
        .toList();

    final pages = [
      _CustomerHomeTab(
        store: store,
        onOpenTickets: () => setState(() => _tabIndex = 1),
      ),
      CustomerTicketsTab(store: store),
      _CustomerBookingsTab(store: store),
      _CustomerPaymentsNotificationsTab(
        store: store,
        notifications: customerNotifications,
      ),
    ];

    return Scaffold(
      appBar: BashaRoleAppBar(
        title: 'أهلاً ${customer.name.split(' ').first}',
        store: store,
        actions: [
          IconButton(
            tooltip: 'الإشعارات',
            onPressed: () => setState(() => _tabIndex = 3),
            icon: Badge(
              label: Text('${customerNotifications.length}'),
              backgroundColor: BashaColors.yellow,
              textColor: BashaColors.navyDark,
              child: const Icon(Icons.notifications_outlined,
                  color: BashaColors.white),
            ),
          ),
        ],
      ),
      body: pages[_tabIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'الرحلات',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_2_outlined),
            selectedIcon: Icon(Icons.qr_code_2),
            label: 'تذاكري QR',
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number),
            label: 'اشتراكي',
          ),
          NavigationDestination(
            icon: Icon(Icons.payments_outlined),
            selectedIcon: Icon(Icons.payments),
            label: 'المدفوعات',
          ),
        ],
      ),
    );
  }
}

class _CustomerHomeTab extends StatelessWidget {
  const _CustomerHomeTab({
    required this.store,
    required this.onOpenTickets,
  });

  final BashaStore store;
  final VoidCallback onOpenTickets;

  void _openBooking(BuildContext context, {String? tripId}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingFlowScreen(
          store: store,
          initialOutboundTripId: tripId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final customer = store.activeCustomer;
    final sub = store.activeSubscriptionForCustomer(customer.id);
    final stops = store.stopsForRoute('rte-1', TripDirection.outbound);
    final outTrips =
        store.trips.where((t) => t.direction == TripDirection.outbound).toList();
    final retTrips =
        store.trips.where((t) => t.direction == TripDirection.inbound).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BashaBannerHeader(
          height: 118,
          subtitle: 'خط شبين القناطر ↔ جامعة عين شمس • مواعيد ثابتة يوميًا',
        ),
        const SizedBox(height: 14),
        if (sub != null)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: BashaColors.navy,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: BashaColors.yellow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.card_membership,
                      color: BashaColors.navyDark),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${sub.planType.labelAr} (${sub.status.labelAr})',
                        style: const TextStyle(
                          color: BashaColors.yellow,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                      Text(
                        'مقعدك التلقائي #${sub.preferredSeatNumber} • متبقي ${sub.daysRemaining(DateTime.now())} يوم',
                        style: const TextStyle(
                          color: BashaColors.white,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: onOpenTickets,
                  child: const Text('تذاكري'),
                ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () => _openBooking(context),
          icon: const Icon(Icons.add_circle_outline),
          label: const Text('حجز مقعد جديد أو اشتراك (يومي / أسبوعي / شهري)'),
        ),
        const SizedBox(height: 16),
        const Text(
          'الباقات والأسعار المعتمدة',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: BashaColors.navy,
          ),
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.75,
          children: PlanType.values.map((plan) {
            return InkWell(
              onTap: () => _openBooking(context),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: BashaColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: BashaColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      plan.labelAr,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                        color: BashaColors.navy,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${plan.priceEgp.toStringAsFixed(0)} ج.م',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                            color: BashaColors.navyDark,
                          ),
                        ),
                        const Icon(Icons.arrow_circle_left_outlined,
                            size: 18, color: BashaColors.yellowDark),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        const Text(
          'مواعيد الذهاب (شبين القناطر ← جامعة عين شمس)',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: BashaColors.navy,
          ),
        ),
        const SizedBox(height: 8),
        ...outTrips.map((trip) => _TripScheduleCard(
              trip: trip,
              store: store,
              onBook: () => _openBooking(context, tripId: trip.id),
            )),
        const SizedBox(height: 14),
        const Text(
          'مواعيد العودة (جامعة عين شمس ← شبين القناطر)',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: BashaColors.navy,
          ),
        ),
        const SizedBox(height: 8),
        ...retTrips.map((trip) => _TripScheduleCard(
              trip: trip,
              store: store,
              onBook: () => _openBooking(context),
            )),
        const SizedBox(height: 16),
        Card(
          child: ExpansionTile(
            leading: const Icon(Icons.route, color: BashaColors.navy),
            title: const Text(
              'المحطات المعتمدة على الخط (9 محطات)',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
                color: BashaColors.navy,
              ),
            ),
            children: stops
                .map((s) => ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 12,
                        backgroundColor: BashaColors.navy,
                        child: Text(
                          '${s.order}',
                          style: const TextStyle(
                              color: BashaColors.yellow, fontSize: 11),
                        ),
                      ),
                      title: Text(s.name,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      trailing: Text('+${s.offsetMinutes} د',
                          style: const TextStyle(
                              fontSize: 12, color: BashaColors.textSecondary)),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _TripScheduleCard extends StatelessWidget {
  const _TripScheduleCard({
    required this.trip,
    required this.store,
    required this.onBook,
  });

  final Trip trip;
  final BashaStore store;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final available = store.availableSeatsCount(trip.id);
    final vehicle = store.vehicleById(trip.vehicleId);
    final driver = store.driverById(trip.driverId);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: BoxDecoration(
                color: BashaColors.navy,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    trip.departureTime,
                    style: const TextStyle(
                      color: BashaColors.yellow,
                      fontWeight: FontWeight.w900,
                      fontSize: 13.5,
                    ),
                  ),
                  Text(
                    trip.direction.labelAr,
                    style: const TextStyle(
                      color: BashaColors.white,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        vehicle?.codeName ?? 'حافلة باشا',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                          color: BashaColors.navy,
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (trip.status == TripStatus.inProgress)
                        StatusBadge.info('تتحرك الآن')
                      else if (trip.status == TripStatus.delayed)
                        StatusBadge.warning('تأخير ${trip.delayMinutes} د'),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'السائق: ${driver?.name ?? '-'} • وصول متوقع ${trip.arrivalTime}',
                    style: const TextStyle(
                        fontSize: 11.5, color: BashaColors.textSecondary),
                  ),
                  const SizedBox(height: 5),
                  available == 0
                      ? StatusBadge.warning('مكتملة (قائمة انتظار متاحة)')
                      : StatusBadge.success(
                          'متاح $available من ${trip.totalSeats} مقعد'),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: onBook,
              child: Text(available == 0 ? 'انتظار' : 'احجز'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomerBookingsTab extends StatelessWidget {
  const _CustomerBookingsTab({required this.store});

  final BashaStore store;

  void _showCancelPolicyDialog(BuildContext context, Booking booking) {
    bool twoHoursBefore = true;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('إلغاء الحجز / الاعتذار عن اليوم'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'سياسة الشركة: الإلغاء قبل الرحلة بأكثر من ساعتين يحرر المقعد ويرحّل اليوم لحسابك. الإلغاء المتأخر لا يُرحّل.',
                style: TextStyle(fontSize: 12.5, color: BashaColors.textSecondary),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('قبل موعد الرحلة بأكثر من ساعتين؟'),
                value: twoHoursBefore,
                onChanged: (v) => setModalState(() => twoHoursBefore = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('تراجع'),
            ),
            ElevatedButton(
              onPressed: () {
                store.cancelOrExcuseBooking(
                  booking.id,
                  twoHoursBeforeDeparture: twoHoursBefore,
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      twoHoursBefore
                          ? 'تم إلغاء اليوم وترحيل رصيد يوم إضافي للاشتراك'
                          : 'تم إلغاء الحجز بدون ترحيل وفق السياسة',
                    ),
                  ),
                );
              },
              child: const Text('تأكيد الإلغاء'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final customer = store.activeCustomer;
    final subs = store.subscriptionsForCustomer(customer.id);
    final bookings = store.bookingsForCustomer(customer.id);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'اشتراكاتي',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: BashaColors.navy,
          ),
        ),
        const SizedBox(height: 8),
        if (subs.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('لا يوجد اشتراك حالي. يمكنك الاشتراك أسبوعيًا أو شهريًا.'),
            ),
          )
        else
          ...subs.map((sub) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StatusBadge.navy(sub.planType.labelAr),
                          const Spacer(),
                          sub.status == SubscriptionStatus.active
                              ? StatusBadge.success(sub.status.labelAr)
                              : StatusBadge.warning(sub.status.labelAr),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'ينتهي في: ${formatArabicDate(sub.endDate)} (متبقي ${sub.daysRemaining(DateTime.now())} يوم)',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, color: BashaColors.navy),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'الحجز التلقائي: ${sub.autoReserveSeat ? "مفعّل (مقعد #${sub.preferredSeatNumber})" : "غير مفعّل"} • أيام مستخدمة: ${sub.usedDays}/${sub.operatingDaysTotal} • رصيد مرحّل: ${sub.carryOverCredits}',
                        style: const TextStyle(
                            fontSize: 12, color: BashaColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              )),
        const SizedBox(height: 16),
        const Text(
          'سجل الحجوزات',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: BashaColors.navy,
          ),
        ),
        const SizedBox(height: 8),
        ...bookings.map((b) {
          final outTrip = store.tripById(b.outboundTripId);
          final pickup = store.stopById(b.pickupStopId)?.name ?? '-';
          final dropoff = store.stopById(b.dropoffStopId)?.name ?? '-';

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        b.planType.labelAr,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: BashaColors.navy,
                        ),
                      ),
                      const Spacer(),
                      b.status == BookingStatus.confirmed
                          ? StatusBadge.success(b.status.labelAr)
                          : (b.status == BookingStatus.cancelled
                              ? StatusBadge.danger(b.status.labelAr)
                              : StatusBadge.warning(b.status.labelAr)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'التاريخ: ${formatArabicDate(b.bookingDate)} • الذهاب: ${outTrip?.departureTime ?? '-'} (مقعد ${b.outboundSeatNumber == 0 ? 'انتظار' : '#${b.outboundSeatNumber}'})',
                    style: const TextStyle(fontSize: 12.5),
                  ),
                  if (b.returnSeatNumber != null)
                    Text(
                      'العودة: مقعد #${b.returnSeatNumber}',
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  Text(
                    '$pickup ← $dropoff',
                    style: const TextStyle(
                        fontSize: 12, color: BashaColors.textSecondary),
                  ),
                  if (b.policyNote != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      b.policyNote!,
                      style: const TextStyle(
                          fontSize: 11.5, color: BashaColors.info),
                    ),
                  ],
                  if (b.status == BookingStatus.confirmed ||
                      b.status == BookingStatus.pendingPayment) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () => _showCancelPolicyDialog(context, b),
                        icon: const Icon(Icons.event_busy, size: 16),
                        label: const Text('إلغاء / اعتذار عن يوم'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _CustomerPaymentsNotificationsTab extends StatelessWidget {
  const _CustomerPaymentsNotificationsTab({
    required this.store,
    required this.notifications,
  });

  final BashaStore store;
  final List<NotificationItem> notifications;

  @override
  Widget build(BuildContext context) {
    final customer = store.activeCustomer;
    final payments = store.paymentsForCustomer(customer.id);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'الإشعارات والتنبيهات',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: BashaColors.navy,
          ),
        ),
        const SizedBox(height: 8),
        ...notifications.map((n) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: BashaColors.yellowSoft,
                  child: Icon(Icons.notifications_active,
                      color: BashaColors.navy),
                ),
                title: Text(n.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 13.5)),
                subtitle: Text(n.body, style: const TextStyle(fontSize: 12)),
                trailing: Text(formatTimeShort(n.createdAt),
                    style: const TextStyle(
                        fontSize: 11, color: BashaColors.textSecondary)),
              ),
            )),
        const SizedBox(height: 16),
        const Text(
          'سجل المدفوعات والإيصالات',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: BashaColors.navy,
          ),
        ),
        const SizedBox(height: 8),
        ...payments.map((p) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: BashaColors.navy,
                  child: Icon(Icons.payments, color: BashaColors.yellow),
                ),
                title: Text(
                  '${p.amountEgp.toStringAsFixed(0)} ج.م • ${p.method.labelAr}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 13.5),
                ),
                subtitle: Text(
                  '${formatArabicDate(p.createdAt)} ${p.transferRef != null ? '• مرجع: ${p.transferRef}' : ''}',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    p.status == PaymentStatus.confirmed
                        ? StatusBadge.success('مؤكد')
                        : (p.status == PaymentStatus.rejected
                            ? StatusBadge.danger('مرفوض')
                            : StatusBadge.warning('مراجعة')),
                  ],
                ),
                onTap: () => showPaymentReceiptDialog(
                  context,
                  payment: p,
                  customer: customer,
                ),
              ),
            )),
      ],
    );
  }
}
