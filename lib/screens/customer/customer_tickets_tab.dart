import 'package:material_ui/material_ui.dart';
import '../../models/basha_models.dart';
import '../../state/basha_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/basha_common.dart';
import '../../widgets/qr_code_widget.dart';

class CustomerTicketsTab extends StatefulWidget {
  const CustomerTicketsTab({super.key, required this.store});

  final BashaStore store;

  @override
  State<CustomerTicketsTab> createState() => _CustomerTicketsTabState();
}

class _CustomerTicketsTabState extends State<CustomerTicketsTab> {
  TicketStatus? _filterStatus;

  @override
  Widget build(BuildContext context) {
    final allTickets =
        widget.store.ticketsForCustomer(widget.store.activeCustomerId);
    final tickets = _filterStatus == null
        ? allTickets
        : allTickets.where((t) => t.status == _filterStatus).toList();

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
              const Icon(Icons.qr_code_2, color: BashaColors.yellow, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'تذاكرك الإلكترونية (E-Tickets)',
                      style: TextStyle(
                        color: BashaColors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      'تصدر تذكرة QR منفصلة لكل اتجاه (ذهاب / عودة) وتُستخدم لمرة واحدة فقط.',
                      style: TextStyle(
                        color: BashaColors.white.withValues(alpha: 0.8),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: Text('الكل (${allTickets.length})'),
                selected: _filterStatus == null,
                onSelected: (_) => setState(() => _filterStatus = null),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('صالحة'),
                selected: _filterStatus == TicketStatus.valid,
                onSelected: (_) =>
                    setState(() => _filterStatus = TicketStatus.valid),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('تم المسح'),
                selected: _filterStatus == TicketStatus.used,
                onSelected: (_) =>
                    setState(() => _filterStatus = TicketStatus.used),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('ملغاة'),
                selected: _filterStatus == TicketStatus.cancelled,
                onSelected: (_) =>
                    setState(() => _filterStatus = TicketStatus.cancelled),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (tickets.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'لا توجد تذاكر مطابقة لهذا التصنيف حاليًا.',
                  style: TextStyle(color: BashaColors.textSecondary),
                ),
              ),
            ),
          )
        else
          ...tickets.map((ticket) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _CustomerTicketCard(
                  ticket: ticket,
                  store: widget.store,
                ),
              )),
      ],
    );
  }
}

class _CustomerTicketCard extends StatelessWidget {
  const _CustomerTicketCard({required this.ticket, required this.store});

  final ETicket ticket;
  final BashaStore store;

  StatusBadge _statusBadge() {
    switch (ticket.status) {
      case TicketStatus.valid:
        return StatusBadge.success('صالحة للركوب', icon: Icons.verified);
      case TicketStatus.used:
        return StatusBadge.info('تم المسح (صعد)', icon: Icons.check_circle);
      case TicketStatus.cancelled:
        return StatusBadge.danger('ملغاة', icon: Icons.cancel);
      case TicketStatus.expired:
        return StatusBadge.warning('منتهية', icon: Icons.schedule);
    }
  }

  void _openFullQr(BuildContext context) {
    final customer = store.customerById(ticket.customerId);
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: BashaColors.navy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'تذكرة ${ticket.direction.labelAr}',
                    style: const TextStyle(
                      color: BashaColors.yellow,
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                    ),
                  ),
                  _statusBadge(),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: BashaColors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    BashaQrCodeWidget(data: ticket.qrPayload, size: 210),
                    const SizedBox(height: 10),
                    Text(
                      ticket.ticketCode,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                        color: BashaColors.navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'PIN الاحتياطي (بدون نت): ${ticket.offlinePin}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: BashaColors.warning,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                '${customer?.name ?? ''} • مقعد #${ticket.seatNumber} • ${ticket.departureTime}',
                style: const TextStyle(
                  color: BashaColors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${ticket.pickupStopName} ← ${ticket.dropoffStopName}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: BashaColors.white.withValues(alpha: 0.8),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إغلاق'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trip = store.tripById(ticket.tripId);
    final vehicle = trip != null ? store.vehicleById(trip.vehicleId) : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                StatusBadge.navy(ticket.direction.labelAr,
                    icon: ticket.direction == TripDirection.outbound
                        ? Icons.north_east
                        : Icons.south_west),
                const SizedBox(width: 8),
                Text(
                  ticket.ticketCode,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: BashaColors.navy,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                _statusBadge(),
              ],
            ),
            const Divider(height: 18),
            Row(
              children: [
                GestureDetector(
                  onTap: () => _openFullQr(context),
                  child: BashaQrCodeWidget(data: ticket.qrPayload, size: 105),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'مقعد رقم ${ticket.seatNumber} • ${ticket.departureTime}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: BashaColors.navy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'التاريخ: ${formatArabicDate(ticket.travelDate)}',
                        style: const TextStyle(
                            fontSize: 12, color: BashaColors.textSecondary),
                      ),
                      Text(
                        'من: ${ticket.pickupStopName}',
                        style: const TextStyle(
                            fontSize: 12, color: BashaColors.textSecondary),
                      ),
                      Text(
                        'إلى: ${ticket.dropoffStopName}',
                        style: const TextStyle(
                            fontSize: 12, color: BashaColors.textSecondary),
                      ),
                      if (vehicle != null)
                        Text(
                          'العربية: ${vehicle.codeName}',
                          style: const TextStyle(
                              fontSize: 12, color: BashaColors.textSecondary),
                        ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: BashaColors.yellowSoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'كود أوفلاين: ${ticket.offlinePin}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: BashaColors.navyDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openFullQr(context),
                    icon: const Icon(Icons.zoom_out_map, size: 18),
                    label: const Text('عرض QR مكبّر للسائق'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
