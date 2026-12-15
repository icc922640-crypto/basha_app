import 'package:material_ui/material_ui.dart';
import '../../models/basha_models.dart';
import '../../state/basha_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/basha_common.dart';
import 'admin_customers_trips_tabs.dart';
import 'admin_finance_audit_tabs.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key, required this.store});

  final BashaStore store;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final pages = [
      _AdminOverviewTab(
        store: store,
        onNavigateTab: (i) => setState(() => _tabIndex = i),
      ),
      AdminCustomersTab(store: store),
      AdminTripsTab(store: store),
      AdminFinanceTab(store: store),
      AdminTicketsAuditTab(store: store),
    ];

    return Scaffold(
      appBar: BashaRoleAppBar(
        title: 'لوحة الإدارة والمكتب',
        store: store,
      ),
      body: pages[_tabIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'العملاء',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route),
            label: 'الرحلات',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'المالية',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_2_outlined),
            selectedIcon: Icon(Icons.qr_code_2),
            label: 'التذاكر',
          ),
        ],
      ),
    );
  }
}

class _AdminOverviewTab extends StatefulWidget {
  const _AdminOverviewTab({
    required this.store,
    required this.onNavigateTab,
  });

  final BashaStore store;
  final ValueChanged<int> onNavigateTab;

  @override
  State<_AdminOverviewTab> createState() => _AdminOverviewTabState();
}

class _AdminOverviewTabState extends State<_AdminOverviewTab> {
  String _selectedTripId = 'trp-out-1';

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final expiringSubs = store.expiringSoonSubscriptions;
    final pendingPayments = store.payments
        .where((p) => p.status == PaymentStatus.pendingReview)
        .length;
    final openComplaints =
        store.complaints.where((c) => !c.isResolved).toList();

    final trip = store.tripById(_selectedTripId) ?? store.trips.first;
    final att = store.attendanceForTrip(trip.id);
    final boarded =
        att.where((a) => a.status == AttendanceStatus.boarded).toList();
    final notBoarded =
        att.where((a) => a.status != AttendanceStatus.boarded).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BashaBannerHeader(
          height: 106,
          subtitle: 'مركز التشغيل والتحكم • شبين القناطر ↔ جامعة عين شمس',
        ),
        const SizedBox(height: 14),
        if (expiringSubs.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: BashaColors.warningBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: BashaColors.warning),
            ),
            child: Row(
              children: [
                const Icon(Icons.notification_important,
                    color: BashaColors.warning),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'تنبيه اشتراكات: ${expiringSubs.length} اشتراك ينتهي خلال 3 أيام (${expiringSubs.map((s) => store.customerById(s.customerId)?.name ?? '').join('، ')}).',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: BashaColors.navyDark,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => widget.onNavigateTab(1),
                  child: const Text('مراجعة'),
                ),
              ],
            ),
          ),
        if (pendingPayments > 0)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: BashaColors.infoBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: BashaColors.info),
            ),
            child: Row(
              children: [
                const Icon(Icons.receipt_long, color: BashaColors.info),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'يوجد $pendingPayments إثبات تحويل إلكتروني بانتظار المراجعة والاعتماد.',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: BashaColors.navy,
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: () => widget.onNavigateTab(3),
                  child: const Text('مراجعة الدفع'),
                ),
              ],
            ),
          ),
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.9,
          children: [
            _OverviewTile(
              title: 'إيرادات مؤكدة',
              value: '${store.confirmedRevenue.toStringAsFixed(0)} ج.م',
              icon: Icons.payments,
              onTap: () => widget.onNavigateTab(3),
            ),
            _OverviewTile(
              title: 'المشتركون النشطون',
              value: '${store.activeSubscribersCount} مشترك',
              icon: Icons.card_membership,
              onTap: () => widget.onNavigateTab(1),
            ),
            _OverviewTile(
              title: 'التذاكر المصدرة',
              value: '${store.tickets.length} تذكرة',
              icon: Icons.qr_code_2,
              onTap: () => widget.onNavigateTab(4),
            ),
            _OverviewTile(
              title: 'سجل Audit Log',
              value: '${store.auditLogs.length} حدث',
              icon: Icons.fact_check,
              onTap: () => widget.onNavigateTab(4),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'لوحة متابعة الصعود (الركاب الذين صعدوا والذين لم يصعدوا)',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: BashaColors.navy,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: trip.id,
          decoration: const InputDecoration(
            labelText: 'اختر الرحلة',
            prefixIcon: Icon(Icons.directions_bus),
          ),
          items: store.trips
              .map((t) => DropdownMenuItem(
                    value: t.id,
                    child: Text('${t.direction.labelAr} • ${t.departureTime}'),
                  ))
              .toList(),
          onChanged: (v) {
            if (v != null) setState(() => _selectedTripId = v);
          },
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Card(
                color: BashaColors.successBg,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'صعدوا الحافلة (${boarded.length})',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: BashaColors.success,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (boarded.isEmpty)
                        const Text('لا يوجد', style: TextStyle(fontSize: 12))
                      else
                        ...boarded.map((a) => Text(
                              '• ${store.customerById(a.customerId)?.name ?? ''} (#${a.seatNumber})',
                              style: const TextStyle(fontSize: 12),
                            )),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Card(
                color: BashaColors.warningBg,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'لم يصعدوا (${notBoarded.length})',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: BashaColors.warning,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (notBoarded.isEmpty)
                        const Text('الجميع صعدوا ✓',
                            style: TextStyle(fontSize: 12))
                      else
                        ...notBoarded.map((a) => Text(
                              '• ${store.customerById(a.customerId)?.name ?? ''} (#${a.seatNumber})',
                              style: const TextStyle(fontSize: 12),
                            )),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'البلاغات والشكاوى (${openComplaints.length} مفتوحة)',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: BashaColors.navy,
          ),
        ),
        const SizedBox(height: 8),
        ...store.complaints.map((c) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      c.isResolved ? BashaColors.successBg : BashaColors.dangerBg,
                  child: Icon(
                    c.isResolved ? Icons.check : Icons.report_problem,
                    color: c.isResolved ? BashaColors.success : BashaColors.danger,
                  ),
                ),
                title: Text(c.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 13.5)),
                subtitle: Text(
                  '${c.senderName}: ${c.details}',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: c.isResolved
                    ? StatusBadge.success('تم الحل')
                    : TextButton(
                        onPressed: () => store.resolveComplaint(c.id),
                        child: const Text('إغلاق'),
                      ),
              ),
            )),
      ],
    );
  }
}

class _OverviewTile extends StatelessWidget {
  const _OverviewTile({
    required this.title,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: BashaColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: BashaColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: BashaColors.navy,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: BashaColors.yellow, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: BashaColors.textSecondary,
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      color: BashaColors.navy,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
