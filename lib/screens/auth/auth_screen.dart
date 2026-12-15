import 'package:material_ui/material_ui.dart';
import '../../models/basha_models.dart';
import '../../state/basha_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/basha_common.dart';
import 'register_screen.dart';

class AuthPortalScreen extends StatefulWidget {
  const AuthPortalScreen({super.key, required this.store});

  final BashaStore store;

  @override
  State<AuthPortalScreen> createState() => _AuthPortalScreenState();
}

class _AuthPortalScreenState extends State<AuthPortalScreen> {
  final _phoneCtrl = TextEditingController(text: '01012345678');
  final _otpCtrl = TextEditingController();
  bool _otpSent = false;
  String? _errorMsg;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  void _sendOtp() {
    final phone = _phoneCtrl.text.trim();
    if (phone.length < 10) {
      setState(() => _errorMsg = 'يرجى إدخال رقم موبايل صحيح (11 رقم).');
      return;
    }
    widget.store.requestOtp(phone);
    setState(() {
      _otpSent = true;
      _errorMsg = null;
      _otpCtrl.text = '4829';
    });
  }

  void _verifyOtp() {
    final cleanPhone = _phoneCtrl.text.trim();
    final existing = widget.store.findUserByPhone(cleanPhone);
    if (existing == null) {
      setState(() {
        _errorMsg =
            'هذا الرقم غير مسجل. اضغط "إنشاء حساب جديد" للتسجيل بالموبايل أو جوجل.';
      });
      return;
    }
    final ok = widget.store.verifyOtpAndLogin(
      phone: cleanPhone,
      otp: _otpCtrl.text,
    );
    if (!ok) {
      setState(() => _errorMsg = 'كود التحقق غير صحيح. جرب 4829.');
    }
  }

  void _openRegister({bool googleMode = false}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RegisterScreen(
          store: widget.store,
          initialGoogleMode: googleMode,
        ),
      ),
    );
  }

  void _signInWithGoogleQuickDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: const [
            CircleAvatar(
              radius: 15,
              backgroundColor: BashaColors.surfaceAlt,
              child: Text(
                'G',
                style: TextStyle(
                  color: BashaColors.navy,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            SizedBox(width: 8),
            Text('اختر حساب Google'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: BashaColors.navy,
                child: Text('ز', style: TextStyle(color: BashaColors.yellow)),
              ),
              title: const Text('زياد محمد عبد الله'),
              subtitle: const Text('ziad.basha@gmail.com'),
              onTap: () {
                Navigator.pop(ctx);
                widget.store.loginOrRegisterWithGoogle(
                  email: 'ziad.basha@gmail.com',
                  name: 'زياد محمد عبد الله',
                );
              },
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: BashaColors.yellowSoft,
                child: Icon(Icons.person_add, color: BashaColors.navy),
              ),
              title: const Text('استخدام حساب Google آخر'),
              subtitle: const Text('إنشاء حساب جديد بالبريد الإلكتروني'),
              onTap: () {
                Navigator.pop(ctx);
                _openRegister(googleMode: true);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _signInWithRolePhone(String phone) {
    widget.store.requestOtp(phone);
    widget.store.verifyOtpAndLogin(phone: phone, otp: '4829');
  }

  String _roleTitle(UserRole role) {
    switch (role) {
      case UserRole.customer:
        return 'تطبيق العميل';
      case UserRole.driver:
        return 'تطبيق السائق';
      case UserRole.admin:
        return 'لوحة الإدارة والمكتب';
    }
  }

  @override
  Widget build(BuildContext context) {
    final recognizedUser = widget.store.findUserByPhone(_phoneCtrl.text);

    return Scaffold(
      backgroundColor: BashaColors.navy,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const BashaBannerHeader(
              height: 155,
              subtitle: 'خط شبين القناطر ↔ جامعة عين شمس • رايح باشا وجاي باشا',
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: BashaColors.yellowSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.verified_user,
                              color: BashaColors.navy),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'تسجيل الدخول (Login)',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: BashaColors.navy,
                                ),
                              ),
                              Text(
                                'لو مسجل هيدخلك على الهوم مباشرة حسب صلاحيتك',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: BashaColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      onChanged: (_) => setState(() => _errorMsg = null),
                      decoration: const InputDecoration(
                        labelText: 'رقم الموبايل',
                        hintText: '01012345678',
                        prefixIcon: Icon(Icons.call_outlined),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (recognizedUser != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: BashaColors.yellowSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.badge_outlined,
                                size: 17, color: BashaColors.navy),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${recognizedUser.name} • الصلاحية: ${_roleTitle(recognizedUser.role)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: BashaColors.navy,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      const Text(
                        'رقم غير مسجل؟ يمكنك إنشاء حساب جديد بالأسفل.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: BashaColors.textSecondary,
                        ),
                      ),
                    if (_otpSent) ...[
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
                      const SizedBox(height: 8),
                      Text(
                        _errorMsg!,
                        style: const TextStyle(
                          color: BashaColors.danger,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    if (!_otpSent)
                      FilledButton.icon(
                        onPressed: _sendOtp,
                        icon: const Icon(Icons.sms_outlined),
                        label: const Text('إرسال كود OTP'),
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _sendOtp,
                              child: const Text('إعادة إرسال'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: FilledButton.icon(
                              onPressed: _verifyOtp,
                              icon: const Icon(Icons.login_rounded),
                              label: const Text('دخول'),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: const [
                        Expanded(child: Divider()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'أو',
                            style: TextStyle(
                                fontSize: 12,
                                color: BashaColors.textSecondary),
                          ),
                        ),
                        Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _signInWithGoogleQuickDialog,
                      icon: const CircleAvatar(
                        radius: 11,
                        backgroundColor: BashaColors.navy,
                        child: Text(
                          'G',
                          style: TextStyle(
                            color: BashaColors.yellow,
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      label: const Text('المتابعة بحساب جوجل (Google)'),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: () => _openRegister(),
                      icon: const Icon(Icons.person_add_alt_1),
                      label: const Text('حساب جديد؟ إنشاء حساب (موبايل / جوجل)'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'حسابات اختبار الصلاحيات (تسجيل دخول مباشر عبر Auth)',
              style: TextStyle(
                color: BashaColors.yellow,
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 10),
            _AccountRoleCard(
              icon: Icons.directions_bus_filled,
              title: 'حساب عميل (زياد محمد)',
              phone: '01012345678',
              subtitle: 'Role: customer ← يفتح تطبيق العميل فقط',
              badge: 'عميل',
              onTap: () => _signInWithRolePhone('01012345678'),
            ),
            const SizedBox(height: 10),
            _AccountRoleCard(
              icon: Icons.qr_code_scanner,
              title: 'حساب سائق (كابتن أحمد سلامة)',
              phone: '01098765432',
              subtitle: 'Role: driver ← يفتح تطبيق السائق وقارئ QR فقط',
              badge: 'سائق',
              onTap: () => _signInWithRolePhone('01098765432'),
            ),
            const SizedBox(height: 10),
            _AccountRoleCard(
              icon: Icons.admin_panel_settings,
              title: 'حساب إدارة المكتب (أ. مصطفى)',
              phone: '01001122334',
              subtitle: 'Role: admin ← يفتح لوحة تحكم الإدارة والمكتب فقط',
              badge: 'إدارة',
              onTap: () => _signInWithRolePhone('01001122334'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountRoleCard extends StatelessWidget {
  const _AccountRoleCard({
    required this.icon,
    required this.title,
    required this.phone,
    required this.subtitle,
    required this.badge,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String phone;
  final String subtitle;
  final String badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BashaColors.white.withValues(alpha: 0.98),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: BashaColors.navy,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: BashaColors.yellow, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                              color: BashaColors.navy,
                            ),
                          ),
                        ),
                        StatusBadge.navy(badge),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$phone • $subtitle',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: BashaColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.arrow_forward_ios_rounded,
                  size: 16, color: BashaColors.navy),
            ],
          ),
        ),
      ),
    );
  }
}
