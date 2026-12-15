import 'package:material_ui/material_ui.dart';
import '../../models/basha_models.dart';
import '../../state/basha_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/basha_common.dart';

class DriverShell extends StatefulWidget {
  const DriverShell({super.key, required this.store});

  final BashaStore store;

  @override
  State<DriverShell> createState() => _DriverShellState();
}

class _DriverShellState extends State<DriverShell> {
  int _tabIndex = 0;
  String? _selectedTripId;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final driver = store.activeDriver;
    final assignedTrips =
        store.trips.where((t) => t.driverId == driver.id).toList();
    final fallbackTrips = assignedTrips.isNotEmpty ? assignedTrips : store.trips;
    final activeTrip = (_selectedTripId != null &&
            fallbackTrips.any((t) => t.id == _selectedTripId))
        ? fallbackTrips.firstWhere((t) => t.id == _selectedTripId)
        : fallbackTrips.first;

    final pages = [
      _DriverTripsTab(
        store: store,
        driver: driver,
        trips: fallbackTrips,
        selectedTripId: activeTrip.id,
        onSelectTrip: (id) => setState(() => _selectedTripId = id),
        onOpenScanner: (id) => setState(() {
          _selectedTripId = id;
          _tabIndex = 1;
        }),
      ),
      _DriverQrScannerTab(
        store: store,
        driver: driver,
        trip: activeTrip,
        trips: fallbackTrips,
        onChangeTrip: (id) => setState(() => _selectedTripId = id),
      ),
      _DriverPassengersTab(
        store: store,
        driver: driver,
        trip: activeTrip,
        trips: fallbackTrips,
        onChangeTrip: (id) => setState(() => _selectedTripId = id),
      ),
    ];

    return Scaffold(
      appBar: BashaRoleAppBar(
        title: 'بوابة السائق • ${driver.name}',
        store: store,
        actions: [
          if (store.isOfflineMode)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Icon(Icons.cloud_off, color: BashaColors.yellow),
            ),
        ],
      ),
      body: pages[_tabIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.directions_bus_outlined),
            selectedIcon: Icon(Icons.directions_bus),
            label: 'رحلاتي',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner_outlined),
            selectedIcon: Icon(Icons.qr_code_scanner),
            label: 'مسح QR',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'الركاب والحضور',
          ),
        ],
      ),
    );
  }
}

class _DriverTripsTab extends StatelessWidget {
  const _DriverTripsTab({
    required this.store,
    required this.driver,
    required this.trips,
    required this.selectedTripId,
    required this.onSelectTrip,
    required this.onOpenScanner,
  });

  final BashaStore store;
  final Driver driver;
  final List<Trip> trips;
  final String selectedTripId;
  final ValueChanged<String> onSelectTrip;
  final ValueChanged<String> onOpenScanner;

  void _showReportDialog(BuildContext context, Trip trip) {
    final titleCtrl = TextEditingController(text: 'تأخير مروري على الطريق');
    final detailsCtrl = TextEditingController();
    int delayMin = 15;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('الإبلاغ عن تأخير أو عطل'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'نوع البلاغ'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: detailsCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'التفاصيل',
                    hintText: 'مثال: زحام عند قليوب أو عطل بسيط',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  initialValue: delayMin,
                  decoration: const InputDecoration(labelText: 'التأخير المتوقع'),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('بدون تأخير (بلاغ فقط)')),
                    DropdownMenuItem(value: 10, child: Text('10 دقائق')),
                    DropdownMenuItem(value: 15, child: Text('15 دقيقة')),
                    DropdownMenuItem(value: 30, child: Text('30 دقيقة')),
                  ],
                  onChanged: (v) => setModalState(() => delayMin = v ?? 0),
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
                store.reportDriverIssue(
                  tripId: trip.id,
                  driverName: driver.name,
                  issueTitle: titleCtrl.text.trim(),
                  details: detailsCtrl.text.trim().isEmpty
                      ? 'تم الإبلاغ من السائق أثناء التشغيل'
                      : detailsCtrl.text.trim(),
                  delayMinutes: delayMin,
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم إرسال البلاغ للإدارة وإشعار الركاب.'),
                  ),
                );
              },
              child: const Text('إرسال البلاغ'),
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
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: BashaColors.navy,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 24,
                backgroundColor: BashaColors.yellow,
                child: Icon(Icons.support_agent,
                    color: BashaColors.navyDark, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'غرفة عمليات الإدارة والمكتب',
                      style: TextStyle(
                        color: BashaColors.yellow,
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                    Text(
                      'هاتف الطوارئ: ${driver.officeSupportPhone} • رخصة: ${driver.licenseNumber}',
                      style: const TextStyle(
                        color: BashaColors.white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'الرحلات المكلف بها اليوم',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: BashaColors.navy,
          ),
        ),
        const SizedBox(height: 10),
        ...trips.map((trip) {
          final vehicle = store.vehicleById(trip.vehicleId);
          final att = store.attendanceForTrip(trip.id);
          final boarded =
              att.where((a) => a.status == AttendanceStatus.boarded).length;
          final isSelected = trip.id == selectedTripId;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: isSelected ? BashaColors.yellow : BashaColors.border,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StatusBadge.navy(
                        '${trip.direction.labelAr} • ${trip.departureTime}',
                      ),
                      const SizedBox(width: 8),
                      trip.status == TripStatus.inProgress
                          ? StatusBadge.info(trip.status.labelAr)
                          : (trip.status == TripStatus.completed
                              ? StatusBadge.success(trip.status.labelAr)
                              : (trip.status == TripStatus.delayed
                                  ? StatusBadge.danger(
                                      'متأخرة ${trip.delayMinutes} د')
                                  : StatusBadge.warning(trip.status.labelAr))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    trip.direction.fullLabelAr,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: BashaColors.navy,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'السيارة: ${vehicle?.codeName ?? '-'} (${vehicle?.plateNumber ?? '-'}) • الركاب المسجلون: ${att.length} • صعدوا: $boarded',
                    style: const TextStyle(
                        fontSize: 12, color: BashaColors.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: () => onOpenScanner(trip.id),
                        icon: const Icon(Icons.qr_code_scanner, size: 18),
                        label: const Text('فتح قارئ QR'),
                      ),
                      if (trip.status == TripStatus.scheduled ||
                          trip.status == TripStatus.delayed)
                        ElevatedButton.icon(
                          onPressed: () {
                            onSelectTrip(trip.id);
                            store.updateTripLifecycle(
                                trip.id, TripStatus.inProgress);
                          },
                          icon: const Icon(Icons.play_arrow, size: 18),
                          label: const Text('بدء الرحلة'),
                        ),
                      if (trip.status == TripStatus.inProgress)
                        ElevatedButton.icon(
                          onPressed: () {
                            onSelectTrip(trip.id);
                            store.updateTripLifecycle(
                                trip.id, TripStatus.completed);
                          },
                          icon: const Icon(Icons.flag, size: 18),
                          label: const Text('إنهاء الرحلة'),
                        ),
                      OutlinedButton.icon(
                        onPressed: () => _showReportDialog(context, trip),
                        icon: const Icon(Icons.warning_amber, size: 18),
                        label: const Text('إبلاغ تأخير / عطل'),
                      ),
                    ],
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

class _DriverQrScannerTab extends StatefulWidget {
  const _DriverQrScannerTab({
    required this.store,
    required this.driver,
    required this.trip,
    required this.trips,
    required this.onChangeTrip,
  });

  final BashaStore store;
  final Driver driver;
  final Trip trip;
  final List<Trip> trips;
  final ValueChanged<String> onChangeTrip;

  @override
  State<_DriverQrScannerTab> createState() => _DriverQrScannerTabState();
}

class _DriverQrScannerTabState extends State<_DriverQrScannerTab> {
  final _codeCtrl = TextEditingController();
  ScanVerificationResult? _lastResult;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  void _scanInput(String value) {
    final res = widget.store.verifyAndScanTicket(
      rawInput: value,
      tripId: widget.trip.id,
      driverId: widget.driver.id,
    );
    setState(() => _lastResult = res);
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final tripTickets = store.ticketsForTrip(widget.trip.id);
    final pendingSync = store.pendingOfflineSyncCount;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButtonFormField<String>(
          initialValue: widget.trip.id,
          decoration: const InputDecoration(
            labelText: 'الرحلة النشطة للمسح',
            prefixIcon: Icon(Icons.directions_bus),
          ),
          items: widget.trips
              .map((t) => DropdownMenuItem(
                    value: t.id,
                    child: Text('${t.direction.labelAr} • ${t.departureTime}'),
                  ))
              .toList(),
          onChanged: (v) {
            if (v != null) {
              widget.onChangeTrip(v);
              setState(() => _lastResult = null);
            }
          },
        ),
        const SizedBox(height: 12),
        Card(
          color: store.isOfflineMode ? BashaColors.warningBg : BashaColors.white,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'وضع التحقق الاحتياطي (بدون إنترنت)',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                  ),
                  subtitle: Text(
                    store.isOfflineMode
                        ? 'مفعّل: يتم التحقق بالتوقيع المشفر والبيانات المحفوظة محليًا'
                        : 'متصل: يتم التحقق المباشر عبر Backend ومنع التكرار لحظيًا',
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  value: store.isOfflineMode,
                  onChanged: (v) => store.toggleOfflineMode(v),
                ),
                if (pendingSync > 0)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      onPressed: () {
                        final count = store.syncOfflineScans();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('تمت مزامنة $count تذكرة مع الـ Backend'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.cloud_sync),
                      label: Text('مزامنة $pendingSync مسحة أوفلاين الآن'),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Simulated Camera Viewfinder
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: BashaColors.navyDark,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: BashaColors.yellow, width: 2),
          ),
          child: Column(
            children: [
              Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: BashaColors.navy,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: BashaColors.yellow.withValues(alpha: 0.7),
                      width: 2),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.qr_code_scanner,
                        size: 56, color: BashaColors.yellow),
                    const SizedBox(height: 8),
                    Text(
                      store.isOfflineMode
                          ? 'الماسح جاهز (وضع أوفلاين احتياطي)'
                          : 'الماسح جاهز (تحقق فوري Backend)',
                      style: const TextStyle(
                        color: BashaColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Text(
                      'وجّه الكاميرا نحو QR التذكرة أو أدخل الكود يدويًا',
                      style: TextStyle(color: Colors.white70, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _codeCtrl,
                      style: const TextStyle(color: BashaColors.navy),
                      decoration: const InputDecoration(
                        hintText: 'كود التذكرة (BSH-...) أو PIN أوفلاين',
                        filled: true,
                        fillColor: BashaColors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => _scanInput(_codeCtrl.text),
                    child: const Text('تحقق'),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_lastResult != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _lastResult!.isValid
                  ? BashaColors.successBg
                  : BashaColors.dangerBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _lastResult!.isValid
                    ? BashaColors.success
                    : BashaColors.danger,
                width: 1.5,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  _lastResult!.isValid
                      ? Icons.verified_rounded
                      : Icons.gpp_bad_rounded,
                  color: _lastResult!.isValid
                      ? BashaColors.success
                      : BashaColors.danger,
                  size: 32,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _lastResult!.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14.5,
                          color: _lastResult!.isValid
                              ? BashaColors.success
                              : BashaColors.danger,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _lastResult!.message,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: BashaColors.navyDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        const Text(
          'تجربة مسح سريع لتذاكر هذه الرحلة (اضغط لمحاكاة مسح QR)',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13,
            color: BashaColors.navy,
          ),
        ),
        const SizedBox(height: 8),
        if (tripTickets.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text('لا توجد تذاكر مصدرة لهذه الرحلة بعد.'),
            ),
          )
        else
          ...tripTickets.map((t) {
            final cust = store.customerById(t.customerId);
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: t.status == TicketStatus.used
                      ? BashaColors.successBg
                      : BashaColors.navy,
                  child: Text(
                    '${t.seatNumber}',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: t.status == TicketStatus.used
                          ? BashaColors.success
                          : BashaColors.yellow,
                    ),
                  ),
                ),
                title: Text(
                  '${cust?.name ?? 'راكب'} (${t.ticketCode})',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13),
                ),
                subtitle: Text(
                  'PIN: ${t.offlinePin} • ${t.status.labelAr}',
                  style: const TextStyle(fontSize: 11.5),
                ),
                trailing: FilledButton(
                  onPressed: () => _scanInput(t.qrPayload),
                  child: Text(t.status == TicketStatus.used
                      ? 'تجربة إعادة المسح'
                      : 'مسح QR'),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _DriverPassengersTab extends StatefulWidget {
  const _DriverPassengersTab({
    required this.store,
    required this.driver,
    required this.trip,
    required this.trips,
    required this.onChangeTrip,
  });

  final BashaStore store;
  final Driver driver;
  final Trip trip;
  final List<Trip> trips;
  final ValueChanged<String> onChangeTrip;

  @override
  State<_DriverPassengersTab> createState() => _DriverPassengersTabState();
}

class _DriverPassengersTabState extends State<_DriverPassengersTab> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final all = store.attendanceForTrip(widget.trip.id);
    final boarded =
        all.where((a) => a.status == AttendanceStatus.boarded).toList();
    final notBoarded =
        all.where((a) => a.status != AttendanceStatus.boarded).toList();

    final list = _filter == 'boarded'
        ? boarded
        : (_filter == 'not_boarded' ? notBoarded : all);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButtonFormField<String>(
          initialValue: widget.trip.id,
          decoration: const InputDecoration(
            labelText: 'قائمة ركاب الرحلة',
            prefixIcon: Icon(Icons.list_alt),
          ),
          items: widget.trips
              .map((t) => DropdownMenuItem(
                    value: t.id,
                    child: Text('${t.direction.labelAr} • ${t.departureTime}'),
                  ))
              .toList(),
          onChanged: (v) {
            if (v != null) widget.onChangeTrip(v);
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'صعدوا',
                count: boarded.length,
                color: BashaColors.success,
                bg: BashaColors.successBg,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                label: 'لم يصعدوا',
                count: notBoarded.length,
                color: BashaColors.warning,
                bg: BashaColors.warningBg,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'all', label: Text('الكل (${all.length})')),
            ButtonSegment(
                value: 'boarded', label: Text('صعدوا (${boarded.length})')),
            ButtonSegment(
                value: 'not_boarded',
                label: Text('لم يصعدوا (${notBoarded.length})')),
          ],
          selected: {_filter},
          onSelectionChanged: (s) => setState(() => _filter = s.first),
        ),
        const SizedBox(height: 12),
        if (list.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: Text('لا يوجد ركاب في هذا التصنيف')),
            ),
          )
        else
          ...list.map((rec) {
            final cust = store.customerById(rec.customerId);
            final pickup =
                cust != null ? store.stopById(cust.defaultPickupStopId)?.name : '';
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: BashaColors.navy,
                  child: Text(
                    '${rec.seatNumber}',
                    style: const TextStyle(
                      color: BashaColors.yellow,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                title: Text(
                  cust?.name ?? 'راكب',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  '${pickup ?? ''} • ${rec.status.labelAr}',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: PopupMenuButton<AttendanceStatus>(
                  onSelected: (status) => store.setManualAttendance(
                      rec.id, status, widget.driver.name),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: AttendanceStatus.boarded,
                      child: Text('تسجيل صعود (حاضر)'),
                    ),
                    PopupMenuItem(
                      value: AttendanceStatus.absent,
                      child: Text('تسجيل غياب'),
                    ),
                    PopupMenuItem(
                      value: AttendanceStatus.notBoarded,
                      child: Text('إعادة لقائمة الانتظار'),
                    ),
                  ],
                  child: rec.status == AttendanceStatus.boarded
                      ? StatusBadge.success('صعد')
                      : (rec.status == AttendanceStatus.absent
                          ? StatusBadge.danger('غائب')
                          : StatusBadge.warning('لم يصعد')),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.count,
    required this.color,
    required this.bg,
  });

  final String label;
  final int count;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
