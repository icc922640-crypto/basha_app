import 'package:material_ui/material_ui.dart';
import '../../models/basha_models.dart';
import '../../state/basha_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/basha_common.dart';

class BookingFlowScreen extends StatefulWidget {
  const BookingFlowScreen({
    super.key,
    required this.store,
    this.initialOutboundTripId,
  });

  final BashaStore store;
  final String? initialOutboundTripId;

  @override
  State<BookingFlowScreen> createState() => _BookingFlowScreenState();
}

class _BookingFlowScreenState extends State<BookingFlowScreen> {
  PlanType _planType = PlanType.dailyRoundTrip;
  late String _pickupStopId;
  late String _dropoffStopId;
  late String _outboundTripId;
  String? _returnTripId;
  int? _outboundSeat;
  int? _returnSeat;
  PaymentMethod _paymentMethod = PaymentMethod.instaPay;
  final _transferRefCtrl = TextEditingController(text: 'INSTA-202612');
  String? _uploadedProofName;

  @override
  void initState() {
    super.initState();
    final customer = widget.store.activeCustomer;
    _pickupStopId = customer.defaultPickupStopId;
    _dropoffStopId = customer.defaultDropoffStopId;

    final outTrips = widget.store.trips
        .where((t) => t.direction == TripDirection.outbound)
        .toList();
    final retTrips = widget.store.trips
        .where((t) => t.direction == TripDirection.inbound)
        .toList();

    _outboundTripId = widget.initialOutboundTripId ?? outTrips.first.id;
    _returnTripId = retTrips.isNotEmpty ? retTrips.first.id : null;
    _outboundSeat = widget.store.firstAvailableSeat(_outboundTripId);
    if (_returnTripId != null) {
      _returnSeat = widget.store.firstAvailableSeat(_returnTripId!);
    }
  }

  @override
  void dispose() {
    _transferRefCtrl.dispose();
    super.dispose();
  }

  void _simulateProofUpload() {
    setState(() {
      _uploadedProofName =
          'receipt_${_paymentMethod.name}_${DateTime.now().minute}.jpg';
    });
  }

  void _submitBooking() {
    final outFull = widget.store.availableSeatsCount(_outboundTripId) == 0;
    final retFull = _planType.includesReturn &&
        _returnTripId != null &&
        widget.store.availableSeatsCount(_returnTripId!) == 0;

    if (!outFull && _outboundSeat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار مقعد رحلة الذهاب أولاً')),
      );
      return;
    }
    if (_planType.includesReturn &&
        _returnTripId != null &&
        !retFull &&
        _returnSeat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار مقعد رحلة العودة أولاً')),
      );
      return;
    }
    if (_paymentMethod.requiresProof && _uploadedProofName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('يرجى رفع صورة إثبات التحويل قبل تأكيد الطلب')),
      );
      return;
    }

    try {
      final booking = widget.store.createBooking(
        customerId: widget.store.activeCustomerId,
        outboundTripId: _outboundTripId,
        returnTripId: _planType.includesReturn ? _returnTripId : null,
        pickupStopId: _pickupStopId,
        dropoffStopId: _dropoffStopId,
        outboundSeatNumber: _outboundSeat ?? 0,
        returnSeatNumber: _planType.includesReturn ? _returnSeat : null,
        planType: _planType,
        paymentMethod: _paymentMethod,
        transferRef:
            _paymentMethod.requiresProof ? _transferRefCtrl.text.trim() : null,
        proofLabel: _uploadedProofName,
      );

      Navigator.pop(context);
      final msg = booking.status == BookingStatus.waitlisted
          ? 'الرحلة مكتملة: تم تسجيلك في قائمة الانتظار (#${booking.waitlistPosition})'
          : 'تم تسجيل الحجز بنجاح! بمجرد اعتماد الدفع ستظهر تذاكر QR تلقائيًا.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: BashaColors.navy,
          content: Text(msg),
        ),
      );
    } on StateError catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: BashaColors.danger,
          content: Text(e.message),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final outStops = store.stopsForRoute('rte-1', TripDirection.outbound);
    final outTrips =
        store.trips.where((t) => t.direction == TripDirection.outbound).toList();
    final retTrips =
        store.trips.where((t) => t.direction == TripDirection.inbound).toList();
    final selectedOutTrip = store.tripById(_outboundTripId)!;
    final selectedRetTrip =
        _returnTripId != null ? store.tripById(_returnTripId!) : null;

    final outFull = store.availableSeatsCount(_outboundTripId) == 0;
    final retFull = _planType.includesReturn &&
        selectedRetTrip != null &&
        store.availableSeatsCount(selectedRetTrip.id) == 0;

    return Scaffold(
      appBar: AppBar(title: const Text('حجز مقعد / اشتراك جديد')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionTitle('1. اختر نوع الحجز أو الاشتراك'),
          const SizedBox(height: 8),
          ...PlanType.values.map((plan) {
            final selected = _planType == plan;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => setState(() => _planType = plan),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: selected ? BashaColors.navy : BashaColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? BashaColors.yellow : BashaColors.border,
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: selected ? BashaColors.yellow : BashaColors.navy,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              plan.labelAr,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: selected
                                    ? BashaColors.white
                                    : BashaColors.navy,
                              ),
                            ),
                            Text(
                              plan.subtitleAr,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: selected
                                    ? BashaColors.white.withValues(alpha: 0.85)
                                    : BashaColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: selected
                              ? BashaColors.yellow
                              : BashaColors.yellowSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${plan.priceEgp.toStringAsFixed(0)} ج.م',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: BashaColors.navyDark,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 14),
          _SectionTitle('2. نقاط الركوب والنزول المعتمدة'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _pickupStopId,
                    decoration: const InputDecoration(
                      labelText: 'محطة الركوب (الذهاب)',
                      prefixIcon: Icon(Icons.my_location),
                    ),
                    items: outStops
                        .map((s) => DropdownMenuItem(
                              value: s.id,
                              child: Text(s.name),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _pickupStopId = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _dropoffStopId,
                    decoration: const InputDecoration(
                      labelText: 'محطة النزول (الوصول)',
                      prefixIcon: Icon(Icons.flag_outlined),
                    ),
                    items: outStops
                        .map((s) => DropdownMenuItem(
                              value: s.id,
                              child: Text(s.name),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _dropoffStopId = val);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _SectionTitle('3. موعد ومقعد الذهاب (شبين القناطر ← جامعة عين شمس)'),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _outboundTripId,
            decoration: const InputDecoration(
              labelText: 'موعد رحلة الذهاب',
              prefixIcon: Icon(Icons.schedule),
            ),
            items: outTrips.map((t) {
              final left = store.availableSeatsCount(t.id);
              return DropdownMenuItem(
                value: t.id,
                child: Text(
                  '${t.departureTime} • ${left == 0 ? 'مكتملة (انتظار)' : 'متاح $left مقعد'}',
                ),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) {
                setState(() {
                  _outboundTripId = val;
                  _outboundSeat = store.firstAvailableSeat(val);
                });
              }
            },
          ),
          const SizedBox(height: 10),
          if (outFull)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: BashaColors.warningBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: BashaColors.warning),
              ),
              child: const Row(
                children: [
                  Icon(Icons.hourglass_top, color: BashaColors.warning),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'هذه الرحلة مكتملة حاليًا. عند الإتمام سيتم إدراجك تلقائيًا في قائمة الانتظار.',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                        color: BashaColors.navyDark,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            SeatMapSelector(
              totalSeats: selectedOutTrip.totalSeats,
              takenSeats: store.takenSeatsForTrip(_outboundTripId),
              selectedSeat: _outboundSeat,
              onSelectSeat: (s) => setState(() => _outboundSeat = s),
            ),
          if (_planType.includesReturn && retTrips.isNotEmpty) ...[
            const SizedBox(height: 16),
            _SectionTitle('4. موعد ومقعد العودة (جامعة عين شمس ← شبين القناطر)'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _returnTripId,
              decoration: const InputDecoration(
                labelText: 'موعد رحلة العودة',
                prefixIcon: Icon(Icons.keyboard_return),
              ),
              items: retTrips.map((t) {
                final left = store.availableSeatsCount(t.id);
                return DropdownMenuItem(
                  value: t.id,
                  child: Text(
                    '${t.departureTime} • ${left == 0 ? 'مكتملة (انتظار)' : 'متاح $left مقعد'}',
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _returnTripId = val;
                    _returnSeat = store.firstAvailableSeat(val);
                  });
                }
              },
            ),
            const SizedBox(height: 10),
            if (!retFull && selectedRetTrip != null)
              SeatMapSelector(
                totalSeats: selectedRetTrip.totalSeats,
                takenSeats: store.takenSeatsForTrip(selectedRetTrip.id),
                selectedSeat: _returnSeat,
                onSelectSeat: (s) => setState(() => _returnSeat = s),
              ),
          ],
          const SizedBox(height: 16),
          _SectionTitle('5. طريقة الدفع وإثبات التحويل'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: PaymentMethod.values.map((method) {
                      final active = _paymentMethod == method;
                      return ChoiceChip(
                        label: Text(method.labelAr),
                        selected: active,
                        onSelected: (_) =>
                            setState(() => _paymentMethod = method),
                      );
                    }).toList(),
                  ),
                  if (_paymentMethod.requiresProof) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: BashaColors.infoBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'بيانات التحويل: إنستا باي basha@instapay • فودافون كاش 01001122334',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: BashaColors.navy,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _transferRefCtrl,
                      decoration: const InputDecoration(
                        labelText: 'رقم مرجع التحويل / آخر 4 أرقام',
                        prefixIcon: Icon(Icons.tag),
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _simulateProofUpload,
                      icon: Icon(
                        _uploadedProofName == null
                            ? Icons.cloud_upload_outlined
                            : Icons.check_circle,
                        color: _uploadedProofName == null
                            ? BashaColors.navy
                            : BashaColors.success,
                      ),
                      label: Text(
                        _uploadedProofName == null
                            ? 'رفع صورة إثبات التحويل'
                            : 'تم إرفاق: $_uploadedProofName',
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 10),
                    const Text(
                      'سيتم حجز مقعدك مؤقتًا لحين السداد النقدي في مكتب شبين القناطر وإصدار التذاكر.',
                      style: TextStyle(
                          fontSize: 12, color: BashaColors.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _submitBooking,
            icon: Icon((outFull || retFull)
                ? Icons.hourglass_bottom
                : Icons.check_circle_outline),
            label: Text(
              (outFull || retFull)
                  ? 'التسجيل في قائمة الانتظار'
                  : 'تأكيد الحجز (${_planType.priceEgp.toStringAsFixed(0)} ج.م)',
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w800,
        color: BashaColors.navy,
      ),
    );
  }
}
