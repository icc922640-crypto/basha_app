import 'package:material_ui/material_ui.dart';
import '../../models/basha_models.dart';
import '../../state/basha_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/basha_common.dart';

class AdminCustomersTab extends StatefulWidget {
  const AdminCustomersTab({super.key, required this.store});

  final BashaStore store;

  @override
  State<AdminCustomersTab> createState() => _AdminCustomersTabState();
}

class _AdminCustomersTabState extends State<AdminCustomersTab> {
  String _query = '';

  void _openCustomerForm({Customer? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final workCtrl = TextEditingController(
        text: existing?.facultyOrWork ?? 'جامعة عين شمس');
    String pickup = existing?.defaultPickupStopId ?? 'stp-1';
    String dropoff = existing?.defaultDropoffStopId ?? 'stp-10';
    final stops = widget.store.stopsForRoute('rte-1', TripDirection.outbound);

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text(existing == null ? 'إضافة عميل جديد' : 'تعديل بيانات عميل'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'الاسم الكامل'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'رقم الموبايل'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: workCtrl,
                  decoration: const InputDecoration(labelText: 'الكلية / جهة العمل'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: pickup,
                  decoration: const InputDecoration(labelText: 'محطة الركوب المعتادة'),
                  items: stops
                      .map((s) =>
                          DropdownMenuItem(value: s.id, child: Text(s.name)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => pickup = v);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: dropoff,
                  decoration: const InputDecoration(labelText: 'محطة النزول المعتادة'),
                  items: stops
                      .map((s) =>
                          DropdownMenuItem(value: s.id, child: Text(s.name)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => dropoff = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty ||
                    phoneCtrl.text.trim().isEmpty) {
                  return;
                }
                widget.store.addOrUpdateCustomer(
                  existingId: existing?.id,
                  name: nameCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  pickupStopId: pickup,
                  dropoffStopId: dropoff,
                  facultyOrWork: workCtrl.text.trim(),
                );
                Navigator.pop(ctx);
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  void _openCustomerDetails(Customer customer) {
    final sub = widget.store.activeSubscriptionForCustomer(customer.id);
    final bookings = widget.store.bookingsForCustomer(customer.id);
    final payments = widget.store.paymentsForCustomer(customer.id);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(18),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      customer.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: BashaColors.navy,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, color: BashaColors.navy),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _openCustomerForm(existing: customer);
                    },
                  ),
                ],
              ),
              Text('${customer.phone} • ${customer.facultyOrWork}',
                  style: const TextStyle(color: BashaColors.textSecondary)),
              const Divider(height: 22),
              const Text('الاشتراك الحالي:',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              if (sub == null)
                const Text('لا يوجد اشتراك نشط حاليًا.')
              else
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                      '${sub.planType.labelAr} (${sub.status.labelAr})'),
                  subtitle: Text(
                    'من ${formatArabicDate(sub.startDate)} إلى ${formatArabicDate(sub.endDate)}',
                  ),
                  trailing: OutlinedButton(
                    onPressed: () {
                      widget.store.toggleSubscriptionPause(sub.id);
                      Navigator.pop(ctx);
                    },
                    child: Text(sub.status == SubscriptionStatus.active
                        ? 'إيقاف مؤقت'
                        : 'تفعيل'),
                  ),
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: () {
                      widget.store.renewOrCreateSubscription(
                        customerId: customer.id,
                        planType: PlanType.weeklyRoundTrip,
                        method: PaymentMethod.cashOffice,
                      );
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.autorenew, size: 17),
                    label: const Text('تفعيل أسبوعي (400 ج.م)'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      widget.store.renewOrCreateSubscription(
                        customerId: customer.id,
                        planType: PlanType.monthlyRoundTrip,
                        method: PaymentMethod.cashOffice,
                      );
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.calendar_month, size: 17),
                    label: const Text('تفعيل شهري (1,400 ج.م)'),
                  ),
                ],
              ),
              const Divider(height: 22),
              Text(
                'الحجوزات (${bookings.length}) • المدفوعات (${payments.length})',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              ...payments.take(4).map((p) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                        '${p.amountEgp.toStringAsFixed(0)} ج.م (${p.method.labelAr})'),
                    subtitle: Text(formatArabicDate(p.createdAt)),
                    trailing: Text(p.status.labelAr,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final filtered = store.customers.where((c) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return c.name.toLowerCase().contains(q) || c.phone.contains(q);
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'بحث برقم الموبايل أو اسم العميل...',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton.icon(
              onPressed: () => _openCustomerForm(),
              icon: const Icon(Icons.person_add),
              label: const Text('إضافة'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...filtered.map((c) {
          final sub = store.activeSubscriptionForCustomer(c.id);
          final expiring = sub != null && sub.isExpiringSoon(DateTime.now());
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              onTap: () => _openCustomerDetails(c),
              leading: CircleAvatar(
                backgroundColor: BashaColors.navy,
                child: Text(
                  c.name.characters.first,
                  style: const TextStyle(
                      color: BashaColors.yellow, fontWeight: FontWeight.w900),
                ),
              ),
              title: Text(
                c.name,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                '${c.phone} • ${c.facultyOrWork}',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: sub == null
                  ? StatusBadge.info('حجز يومي')
                  : (expiring
                      ? StatusBadge.warning('ينتهي قريبًا')
                      : StatusBadge.success(sub.planType.labelAr)),
            ),
          );
        }),
      ],
    );
  }
}

class AdminTripsTab extends StatelessWidget {
  const AdminTripsTab({super.key, required this.store});

  final BashaStore store;

  void _openCreateTripDialog(BuildContext context) {
    String vehicleId = store.vehicles.first.id;
    String driverId = store.drivers.first.id;
    TripDirection direction = TripDirection.outbound;
    final depCtrl = TextEditingController(text: '09:00 ص');
    final arrCtrl = TextEditingController(text: '10:15 ص');

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('إنشاء رحلة جديدة'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<TripDirection>(
                  initialValue: direction,
                  decoration: const InputDecoration(labelText: 'الاتجاه'),
                  items: TripDirection.values
                      .map((d) => DropdownMenuItem(
                            value: d,
                            child: Text(d.labelAr),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => direction = v);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: vehicleId,
                  decoration: const InputDecoration(labelText: 'السيارة'),
                  items: store.vehicles
                      .map((v) => DropdownMenuItem(
                            value: v.id,
                            child: Text('${v.codeName} (${v.seatCapacity} مقعد)'),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => vehicleId = v);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: driverId,
                  decoration: const InputDecoration(labelText: 'السائق'),
                  items: store.drivers
                      .map((d) => DropdownMenuItem(
                            value: d.id,
                            child: Text(d.name),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => driverId = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: depCtrl,
                  decoration: const InputDecoration(labelText: 'وقت التحرك'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: arrCtrl,
                  decoration: const InputDecoration(labelText: 'وقت الوصول المتوقع'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                store.createTrip(
                  routeId: 'rte-1',
                  vehicleId: vehicleId,
                  driverId: driverId,
                  direction: direction,
                  departureTime: depCtrl.text.trim(),
                  arrivalTime: arrCtrl.text.trim(),
                );
                Navigator.pop(ctx);
              },
              child: const Text('إضافة الرحلة'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'إدارة الرحلات والمقاعد',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: BashaColors.navy,
              ),
            ),
            FilledButton.icon(
              onPressed: () => _openCreateTripDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('رحلة جديدة'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...store.trips.map((trip) {
          final vehicle = store.vehicleById(trip.vehicleId);
          final driver = store.driverById(trip.driverId);
          final taken = store.takenSeatsForTrip(trip.id).length;
          final available = store.availableSeatsCount(trip.id);
          final waitlist = store.waitlistForTrip(trip.id).length;

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StatusBadge.navy(
                          '${trip.direction.labelAr} • ${trip.departureTime}'),
                      const SizedBox(width: 8),
                      StatusBadge.info(trip.status.labelAr),
                      const Spacer(),
                      if (waitlist > 0) StatusBadge.warning('انتظار: $waitlist'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'السيارة: ${vehicle?.codeName ?? '-'} • السائق: ${driver?.name ?? '-'}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: BashaColors.navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: trip.totalSeats == 0 ? 0 : taken / trip.totalSeats,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                    backgroundColor: BashaColors.surfaceAlt,
                    valueColor: const AlwaysStoppedAnimation(BashaColors.navy),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'محجوز: $taken مقعد • متاح: $available مقعد من أصل ${trip.totalSeats}',
                    style: const TextStyle(
                        fontSize: 12, color: BashaColors.textSecondary),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
