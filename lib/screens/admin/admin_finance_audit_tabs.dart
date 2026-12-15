import 'package:material_ui/material_ui.dart';
import '../../models/basha_models.dart';
import '../../state/basha_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/basha_common.dart';

class AdminFinanceTab extends StatelessWidget {
  const AdminFinanceTab({super.key, required this.store});

  final BashaStore store;

  void _showRejectDialog(BuildContext context, Payment payment) {
    final reasonCtrl =
        TextEditingController(text: 'صورة التحويل غير واضحة أو المبلغ غير مطابق');
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('رفض إثبات التحويل'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'سبب الرفض'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: BashaColors.danger),
            onPressed: () {
              store.rejectPayment(payment.id, reasonCtrl.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('تأكيد الرفض'),
          ),
        ],
      ),
    );
  }

  void _showAddExpenseDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    String category = 'وقود';
    String? vehicleId = store.vehicles.first.id;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('تسجيل مصروف جديد'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'بيان المصروف'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'المبلغ (ج.م)'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'البند'),
                  items: const ['وقود', 'صيانة', 'تشغيل', 'رواتب']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => category = v);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: vehicleId,
                  decoration: const InputDecoration(labelText: 'السيارة'),
                  items: store.vehicles
                      .map((v) => DropdownMenuItem(
                            value: v.id,
                            child: Text(v.codeName),
                          ))
                      .toList(),
                  onChanged: (v) => setModalState(() => vehicleId = v),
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
                final amount = double.tryParse(amountCtrl.text.trim()) ?? 0;
                if (titleCtrl.text.trim().isEmpty || amount <= 0) return;
                store.addExpense(
                  title: titleCtrl.text.trim(),
                  category: category,
                  amountEgp: amount,
                  vehicleId: vehicleId,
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

  void _showRecordCashDialog(BuildContext context) {
    String customerId = store.customers.first.id;
    PlanType plan = PlanType.dailyRoundTrip;
    final outTrip =
        store.trips.firstWhere((t) => t.direction == TripDirection.outbound);
    final retTrip =
        store.trips.firstWhere((t) => t.direction == TripDirection.inbound);

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('تحصيل نقدي في المكتب + إصدار تذكرة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: customerId,
                decoration: const InputDecoration(labelText: 'العميل'),
                items: store.customers
                    .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModalState(() => customerId = v);
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<PlanType>(
                initialValue: plan,
                decoration: const InputDecoration(labelText: 'الباقة'),
                items: PlanType.values
                    .map((p) => DropdownMenuItem(
                          value: p,
                          child: Text('${p.labelAr} (${p.priceEgp.toInt()} ج.م)'),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModalState(() => plan = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                final outSeat = store.firstAvailableSeat(outTrip.id) ?? 1;
                final retSeat = store.firstAvailableSeat(retTrip.id) ?? 1;
                store.createBooking(
                  customerId: customerId,
                  outboundTripId: outTrip.id,
                  returnTripId: plan.includesReturn ? retTrip.id : null,
                  pickupStopId: 'stp-1',
                  dropoffStopId: 'stp-10',
                  outboundSeatNumber: outSeat,
                  returnSeatNumber: plan.includesReturn ? retSeat : null,
                  planType: plan,
                  paymentMethod: PaymentMethod.cashOffice,
                  confirmCashImmediately: true,
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم التحصيل النقدي وإصدار تذاكر QR بنجاح'),
                  ),
                );
              },
              child: const Text('تحصيل وإصدار'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingPayments = store.payments
        .where((p) => p.status == PaymentStatus.pendingReview)
        .toList();
    final profitMap = store.profitByVehicle();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: _FinanceKpi(
                label: 'إيراد اليوم',
                value: '${store.todayRevenue.toStringAsFixed(0)} ج.م',
                color: BashaColors.navy,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _FinanceKpi(
                label: 'إجمالي الإيرادات',
                value: '${store.confirmedRevenue.toStringAsFixed(0)} ج.م',
                color: BashaColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _FinanceKpi(
                label: 'المصروفات',
                value: '${store.totalExpenses.toStringAsFixed(0)} ج.م',
                color: BashaColors.danger,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _FinanceKpi(
                label: 'صافي الربح',
                value: '${store.netProfit.toStringAsFixed(0)} ج.م',
                color: BashaColors.navyDark,
                highlight: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _FinanceKpi(
                label: 'مبالغ مستحقة / قيد المراجعة',
                value: '${store.pendingAndOverdueAmount.toStringAsFixed(0)} ج.م',
                color: BashaColors.warning,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _FinanceKpi(
                label: 'المشتركون النشطون',
                value: '${store.activeSubscribersCount}',
                color: BashaColors.info,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _showRecordCashDialog(context),
                icon: const Icon(Icons.point_of_sale),
                label: const Text('تحصيل نقدي بالمكتب'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _showAddExpenseDialog(context),
                icon: const Icon(Icons.money_off),
                label: const Text('تسجيل مصروف'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'مراجعة إثباتات التحويل (${pendingPayments.length})',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: BashaColors.navy,
          ),
        ),
        const SizedBox(height: 8),
        if (pendingPayments.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text('لا توجد تحويلات معلقة للمراجعة حاليًا.'),
            ),
          )
        else
          ...pendingPayments.map((p) {
            final cust = store.customerById(p.customerId);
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
                          cust?.name ?? 'عميل',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 14),
                        ),
                        const Spacer(),
                        StatusBadge.warning('${p.amountEgp.toInt()} ج.م'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${p.method.labelAr} • مرجع: ${p.transferRef ?? '-'} • ${p.proofLabel ?? 'مرفق'}',
                      style: const TextStyle(
                          fontSize: 12, color: BashaColors.textSecondary),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _showRejectDialog(context, p),
                            child: const Text('رفض'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: FilledButton.icon(
                            onPressed: () {
                              store.confirmPayment(p.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'تم تأكيد الدفع وإصدار تذاكر QR للعميل تلقائيًا!'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.verified),
                            label: const Text('تأكيد وإصدار التذكرة'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        const SizedBox(height: 14),
        const Text(
          'أرباح السيارات والخطوط',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: BashaColors.navy,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: profitMap.entries
                  .map((e) => ListTile(
                        dense: true,
                        leading: const Icon(Icons.directions_bus,
                            color: BashaColors.navy),
                        title: Text(e.key,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        trailing: Text(
                          '${e.value.toStringAsFixed(0)} ج.م',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: e.value >= 0
                                ? BashaColors.success
                                : BashaColors.danger,
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'أحدث المصروفات',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: BashaColors.navy,
          ),
        ),
        const SizedBox(height: 8),
        ...store.expenses.take(5).map((e) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                dense: true,
                title: Text(e.title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${e.category} • ${formatArabicDate(e.date)}'),
                trailing: Text(
                  '-${e.amountEgp.toStringAsFixed(0)} ج.م',
                  style: const TextStyle(
                    color: BashaColors.danger,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            )),
      ],
    );
  }
}

class AdminTicketsAuditTab extends StatefulWidget {
  const AdminTicketsAuditTab({super.key, required this.store});

  final BashaStore store;

  @override
  State<AdminTicketsAuditTab> createState() => _AdminTicketsAuditTabState();
}

class _AdminTicketsAuditTabState extends State<AdminTicketsAuditTab> {
  int _segment = 0;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<int>(
          segments: [
            ButtonSegment(
              value: 0,
              label: Text('التذاكر والطباعة (${store.tickets.length})'),
              icon: const Icon(Icons.print),
            ),
            ButtonSegment(
              value: 1,
              label: Text('سجل Audit Log (${store.auditLogs.length})'),
              icon: const Icon(Icons.fact_check),
            ),
          ],
          selected: {_segment},
          onSelectionChanged: (s) => setState(() => _segment = s.first),
        ),
        const SizedBox(height: 14),
        if (_segment == 0)
          ...store.tickets.reversed.map((t) {
            final cust = store.customerById(t.customerId);
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: BashaColors.navy,
                  child: Text(
                    '${t.seatNumber}',
                    style: const TextStyle(
                        color: BashaColors.yellow, fontWeight: FontWeight.w900),
                  ),
                ),
                title: Text(
                  '${t.ticketCode} • ${cust?.name ?? ''}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 13.5),
                ),
                subtitle: Text(
                  '${t.direction.labelAr} (${t.departureTime}) • ${t.status.labelAr} • طباعة: ${t.printCount}',
                  style: const TextStyle(fontSize: 11.5),
                ),
                trailing: FilledButton.icon(
                  onPressed: () => showPrintableTicketDialog(
                    context,
                    ticket: t,
                    store: store,
                    actorName: store.activeAdminName,
                  ),
                  icon: const Icon(Icons.print, size: 17),
                  label: const Text('طباعة'),
                ),
              ),
            );
          })
        else
          ...store.auditLogs.map((log) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: log.action ==
                                AuditActionType.duplicateScanBlocked ||
                            log.action == AuditActionType.invalidScanRejected ||
                            log.action == AuditActionType.paymentRejected
                        ? BashaColors.dangerBg
                        : (log.isOffline
                            ? BashaColors.warningBg
                            : BashaColors.infoBg),
                    child: Icon(
                      log.isOffline
                          ? Icons.cloud_off
                          : Icons.history_edu,
                      size: 18,
                      color: BashaColors.navy,
                    ),
                  ),
                  title: Text(
                    log.action.labelAr,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                  subtitle: Text(
                    '${log.summary}\nبواسطة: ${log.actorName}',
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  trailing: Text(
                    formatTimeShort(log.timestamp),
                    style: const TextStyle(
                        fontSize: 11, color: BashaColors.textSecondary),
                  ),
                ),
              )),
      ],
    );
  }
}

class _FinanceKpi extends StatelessWidget {
  const _FinanceKpi({
    required this.label,
    required this.value,
    required this.color,
    this.highlight = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: highlight ? BashaColors.yellowSoft : BashaColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: highlight ? BashaColors.yellow : BashaColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              color: BashaColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
