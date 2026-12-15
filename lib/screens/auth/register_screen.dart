import 'package:material_ui/material_ui.dart';
import '../../models/basha_models.dart';
import '../../state/basha_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/basha_common.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.store,
    this.initialGoogleMode = false,
  });

  final BashaStore store;
  final bool initialGoogleMode;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late bool _isGoogleTab = widget.initialGoogleMode;

  // Phone registration fields
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _otpSent = false;

  // Google registration fields
  final _googleEmailCtrl =
      TextEditingController(text: 'new.passenger@gmail.com');
  final _googleNameCtrl = TextEditingController(text: 'عمر خالد');
  final _googlePhoneCtrl = TextEditingController(text: '01099887766');

  String _pickupStopId = 'stp-1';
  String _dropoffStopId = 'stp-10';
  String? _errorMsg;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _googleEmailCtrl.dispose();
    _googleNameCtrl.dispose();
    _googlePhoneCtrl.dispose();
    super.dispose();
  }

  void _sendOtp() {
    if (_phoneCtrl.text.trim().length < 10) {
      setState(() => _errorMsg = 'يرجى إدخال رقم موبايل صحيح (11 رقم).');
      return;
    }
    widget.store.requestOtp(_phoneCtrl.text);
    setState(() {
      _otpSent = true;
      _errorMsg = null;
      _otpCtrl.text = '4829';
    });
  }

  void _submitPhoneRegister() {
    final err = widget.store.registerWithPhone(
      name: _nameCtrl.text,
      phone: _phoneCtrl.text,
      otp: _otpCtrl.text,
      pickupStopId: _pickupStopId,
      dropoffStopId: _dropoffStopId,
    );
    if (err != null) {
      setState(() => _errorMsg = err);
      return;
    }
    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  void _submitGoogleRegister() {
    final email = _googleEmailCtrl.text.trim();
    if (!email.contains('@')) {
      setState(() => _errorMsg = 'يرجى إدخال بريد إلكتروني صحيح لحساب Google.');
      return;
    }
    widget.store.loginOrRegisterWithGoogle(
      email: email,
      name: _googleNameCtrl.text,
      phone: _googlePhoneCtrl.text,
      pickupStopId: _pickupStopId,
      dropoffStopId: _dropoffStopId,
    );
    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stops =
        widget.store.stopsForRoute('rte-1', TripDirection.outbound);

    return Scaffold(
      backgroundColor: BashaColors.navy,
      appBar: AppBar(
        title: const Text('إنشاء حساب جديد'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const BashaBannerHeader(
              height: 112,
              subtitle: 'انضم لباشا • خط شبين القناطر ↔ جامعة عين شمس',
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: false,
                          icon: Icon(Icons.phone_android),
                          label: Text('التسجيل بالموبايل'),
                        ),
                        ButtonSegment(
                          value: true,
                          icon: Icon(Icons.g_mobiledata_rounded, size: 22),
                          label: Text('التسجيل بجوجل'),
                        ),
                      ],
                      selected: {_isGoogleTab},
                      onSelectionChanged: (s) {
                        setState(() {
                          _isGoogleTab = s.first;
                          _errorMsg = null;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    if (!_isGoogleTab) ...[
                      TextField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'الاسم الكامل',
                          hintText: 'مثال: سارة محمود',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'رقم الموبايل',
                          hintText: '010XXXXXXXX',
                          prefixIcon: Icon(Icons.call_outlined),
                        ),
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: BashaColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: BashaColors.border),
                        ),
                        child: Row(
                          children: const [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: BashaColors.white,
                              child: Text(
                                'G',
                                style: TextStyle(
                                  color: BashaColors.navy,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'اختر أو أدخل حساب Google لإنشاء حساب راكب وربطه برحلاتك.',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: BashaColors.navy,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _googleEmailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'البريد الإلكتروني (Google)',
                          prefixIcon: Icon(Icons.alternate_email),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _googleNameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'الاسم الظاهر في الحساب',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _googlePhoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'رقم الموبايل للتواصل (اختياري)',
                          prefixIcon: Icon(Icons.call_outlined),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _pickupStopId,
                      decoration: const InputDecoration(
                        labelText: 'محطة الركوب المعتادة',
                        prefixIcon: Icon(Icons.my_location),
                      ),
                      items: stops
                          .map((s) => DropdownMenuItem(
                                value: s.id,
                                child: Text(s.name),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _pickupStopId = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _dropoffStopId,
                      decoration: const InputDecoration(
                        labelText: 'محطة النزول المعتادة',
                        prefixIcon: Icon(Icons.flag_outlined),
                      ),
                      items: stops
                          .map((s) => DropdownMenuItem(
                                value: s.id,
                                child: Text(s.name),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _dropoffStopId = v);
                      },
                    ),
                    if (!_isGoogleTab && _otpSent) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: BashaColors.infoBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'تم إرسال كود التحقق SMS (كود المعاينة: 4829)',
                          style: TextStyle(
                            color: BashaColors.info,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _otpCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'كود التحقق (OTP)',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                      ),
                    ],
                    if (_errorMsg != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _errorMsg!,
                        style: const TextStyle(
                          color: BashaColors.danger,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    if (!_isGoogleTab)
                      (!_otpSent
                          ? FilledButton.icon(
                              onPressed: _sendOtp,
                              icon: const Icon(Icons.sms_outlined),
                              label: const Text('إرسال كود OTP للتسجيل'),
                            )
                          : FilledButton.icon(
                              onPressed: _submitPhoneRegister,
                              icon: const Icon(Icons.person_add_alt_1),
                              label: const Text('تأكيد وإنشاء الحساب'),
                            ))
                    else
                      FilledButton.icon(
                        onPressed: _submitGoogleRegister,
                        icon: const Icon(Icons.g_mobiledata_rounded, size: 24),
                        label: const Text('إنشاء حساب ومتابعة بـ Google'),
                      ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('لديك حساب بالفعل؟ العودة لتسجيل الدخول'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
