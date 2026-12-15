import 'package:material_ui/material_ui.dart';
import '../models/basha_models.dart';
import '../state/basha_store.dart';
import '../theme/app_theme.dart';
import 'qr_code_widget.dart';

String formatArabicDate(DateTime date) {
  return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
}

String formatTimeShort(DateTime dt) {
  final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
  final period = dt.hour >= 12 ? 'م' : 'ص';
  return '${h.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} $period';
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;

  factory StatusBadge.success(String label, {IconData? icon}) => StatusBadge(
        label: label,
        backgroundColor: BashaColors.successBg,
        textColor: BashaColors.success,
        icon: icon,
      );

  factory StatusBadge.warning(String label, {IconData? icon}) => StatusBadge(
        label: label,
        backgroundColor: BashaColors.warningBg,
        textColor: BashaColors.warning,
        icon: icon,
      );

  factory StatusBadge.danger(String label, {IconData? icon}) => StatusBadge(
        label: label,
        backgroundColor: BashaColors.dangerBg,
        textColor: BashaColors.danger,
        icon: icon,
      );

  factory StatusBadge.info(String label, {IconData? icon}) => StatusBadge(
        label: label,
        backgroundColor: BashaColors.infoBg,
        textColor: BashaColors.info,
        icon: icon,
      );

  factory StatusBadge.navy(String label, {IconData? icon}) => StatusBadge(
        label: label,
        backgroundColor: BashaColors.navy,
        textColor: BashaColors.yellow,
        icon: icon,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class BashaBannerHeader extends StatelessWidget {
  const BashaBannerHeader({
    super.key,
    this.height = 128,
    this.subtitle,
  });

  final double height;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: BashaColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: BashaColors.yellow, width: 2),
        boxShadow: [
          BoxShadow(
            color: BashaColors.navy.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: height,
            child: Image.asset(
              'assets/images/basha_banner.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: BashaColors.navy,
                alignment: Alignment.center,
                child: const Text(
                  'باشا للنقل الجماعي',
                  style: TextStyle(
                    color: BashaColors.yellow,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
          if (subtitle != null)
            Container(
              color: BashaColors.navy,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.directions_bus_filled,
                      color: BashaColors.yellow, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      subtitle!,
                      style: const TextStyle(
                        color: BashaColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class BashaRoleAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BashaRoleAppBar({
    super.key,
    required this.title,
    required this.store,
    this.actions,
  });

  final String title;
  final BashaStore store;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  String _roleLabel(UserRole role) {
    switch (role) {
      case UserRole.customer:
        return 'عميل';
      case UserRole.driver:
        return 'سائق';
      case UserRole.admin:
        return 'إدارة';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: BashaColors.yellow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'باشا',
              style: TextStyle(
                color: BashaColors.navyDark,
                fontWeight: FontWeight.w900,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      actions: [
        ...?actions,
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: BashaColors.navyLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: BashaColors.yellow.withValues(alpha: 0.65), width: 1),
            ),
            child: Text(
              _roleLabel(store.activeRole),
              style: const TextStyle(
                color: BashaColors.yellow,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'تسجيل الخروج',
          icon: const Icon(Icons.logout_rounded, color: BashaColors.yellow),
          onPressed: store.logout,
        ),
      ],
    );
  }
}

class SeatMapSelector extends StatelessWidget {
  const SeatMapSelector({
    super.key,
    required this.totalSeats,
    required this.takenSeats,
    required this.selectedSeat,
    required this.onSelectSeat,
  });

  final int totalSeats;
  final Set<int> takenSeats;
  final int? selectedSeat;
  final ValueChanged<int> onSelectSeat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: BashaColors.surfaceAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BashaColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.airline_seat_recline_normal,
                      color: BashaColors.navy, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'مقدمة الحافلة (السائق)',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: BashaColors.navy,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: BashaColors.navy,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.explore,
                    color: BashaColors.yellow, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: List.generate(totalSeats, (index) {
              final seatNum = index + 1;
              final isTaken = takenSeats.contains(seatNum);
              final isSelected = selectedSeat == seatNum;
              return InkWell(
                onTap: isTaken ? null : () => onSelectSeat(seatNum),
                borderRadius: BorderRadius.circular(10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 52,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isTaken
                        ? BashaColors.dangerBg
                        : (isSelected ? BashaColors.yellow : BashaColors.white),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isTaken
                          ? BashaColors.danger.withValues(alpha: 0.4)
                          : (isSelected
                              ? BashaColors.navyDark
                              : BashaColors.navy.withValues(alpha: 0.4)),
                      width: isSelected ? 2 : 1.2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isTaken ? Icons.block : Icons.event_seat,
                        size: 16,
                        color: isTaken
                            ? BashaColors.danger
                            : (isSelected
                                ? BashaColors.navyDark
                                : BashaColors.navy),
                      ),
                      Text(
                        '$seatNum',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: isTaken
                              ? BashaColors.danger
                              : BashaColors.navyDark,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: const [
              _LegendDot(color: BashaColors.white, label: 'متاح'),
              _LegendDot(color: BashaColors.yellow, label: 'اختيارك'),
              _LegendDot(color: BashaColors.dangerBg, label: 'محجوز'),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: BashaColors.navy.withValues(alpha: 0.4)),
          ),
        ),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(
                fontSize: 11.5, color: BashaColors.textSecondary)),
      ],
    );
  }
}

void showPrintableTicketDialog(
  BuildContext context, {
  required ETicket ticket,
  required BashaStore store,
  required String actorName,
}) {
  final customer = store.customerById(ticket.customerId);
  final trip = store.tripById(ticket.tripId);
  final vehicle = trip != null ? store.vehicleById(trip.vehicleId) : null;

  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: BashaColors.navy,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.print, color: BashaColors.yellow),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'معاينة طباعة التذكرة (المكتب)',
                      style: TextStyle(
                        color: BashaColors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  StatusBadge.navy(ticket.direction.labelAr),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: BashaColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: BashaColors.navy,
                  width: 1.5,
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'شركة باشا للنقل الجماعي',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: BashaColors.navy,
                    ),
                  ),
                  const Text(
                    'خط شبين القناطر ↔ جامعة عين شمس',
                    style: TextStyle(
                      fontSize: 12,
                      color: BashaColors.textSecondary,
                    ),
                  ),
                  const Divider(height: 20),
                  BashaQrCodeWidget(data: ticket.qrPayload, size: 170),
                  const SizedBox(height: 10),
                  SelectableText(
                    ticket.ticketCode,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      letterSpacing: 1.1,
                      color: BashaColors.navy,
                    ),
                  ),
                  Text(
                    'كود التحقق الاحتياطي (أوفلاين): ${ticket.offlinePin}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: BashaColors.warning,
                    ),
                  ),
                  const Divider(height: 20),
                  _TicketRow('الراكب', customer?.name ?? '-'),
                  _TicketRow('الموبايل', customer?.phone ?? '-'),
                  _TicketRow('الاتجاه', ticket.direction.labelAr),
                  _TicketRow('التاريخ', formatArabicDate(ticket.travelDate)),
                  _TicketRow('الموعد', ticket.departureTime),
                  _TicketRow('رقم المقعد', 'مقعد #${ticket.seatNumber}'),
                  _TicketRow('من محطة', ticket.pickupStopName),
                  _TicketRow('إلى محطة', ticket.dropoffStopName),
                  if (vehicle != null)
                    _TicketRow('السيارة', '${vehicle.codeName} (${vehicle.plateNumber})'),
                  _TicketRow('عدد مرات الطباعة', '${ticket.printCount}'),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('إغلاق'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.print_rounded),
                    label: const Text('تأكيد الطباعة'),
                    onPressed: () {
                      store.recordTicketPrint(ticket.id, actorName);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: BashaColors.navy,
                          content: Text(
                            'تم إرسال التذكرة ${ticket.ticketCode} للطباعة وتسجيلها في Audit Log',
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

void showPaymentReceiptDialog(
  BuildContext context, {
  required Payment payment,
  required Customer? customer,
}) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Row(
        children: const [
          Icon(Icons.receipt_long, color: BashaColors.navy),
          SizedBox(width: 8),
          Text('إيصال دفع رسمي - باشا'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _TicketRow('رقم الإيصال', payment.receiptNumber ?? 'قيد الإصدار'),
          _TicketRow('العميل', customer?.name ?? '-'),
          _TicketRow('المبلغ', '${payment.amountEgp.toStringAsFixed(0)} ج.م'),
          _TicketRow('طريقة الدفع', payment.method.labelAr),
          _TicketRow('الحالة', payment.status.labelAr),
          _TicketRow('التاريخ', formatArabicDate(payment.createdAt)),
          if (payment.transferRef != null)
            _TicketRow('مرجع التحويل', payment.transferRef!),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('تم'),
        ),
      ],
    ),
  );
}

class _TicketRow extends StatelessWidget {
  const _TicketRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: BashaColors.textSecondary, fontSize: 12)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: BashaColors.navy,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
