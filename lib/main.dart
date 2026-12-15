import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'models/basha_models.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/customer/customer_shell.dart';
import 'screens/driver/driver_shell.dart';
import 'state/basha_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const BashaTransportApp());
}

class BashaTransportApp extends StatefulWidget {
  const BashaTransportApp({super.key, this.store});

  final BashaStore? store;

  @override
  State<BashaTransportApp> createState() => _BashaTransportAppState();
}

class _BashaTransportAppState extends State<BashaTransportApp> {
  late final BashaStore _store = widget.store ?? BashaStore();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'باشا للنقل الجماعي',
      debugShowCheckedModeBanner: false,
      theme: BashaTheme.buildTheme(),
      locale: const Locale('ar', 'EG'),
      supportedLocales: const [
        Locale('ar', 'EG'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: AnimatedBuilder(
        animation: _store,
        builder: (context, _) {
          if (!_store.isLoggedIn) {
            return AuthPortalScreen(store: _store);
          }
          switch (_store.activeRole) {
            case UserRole.customer:
              return CustomerShell(store: _store);
            case UserRole.driver:
              return DriverShell(store: _store);
            case UserRole.admin:
              return AdminShell(store: _store);
          }
        },
      ),
    );
  }
}
