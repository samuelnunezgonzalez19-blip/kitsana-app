import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'core/palette.dart';
import 'core/session.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/emergencia/emergencia_screen.dart';
import 'features/shell/main_shell.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey<ScaffoldMessengerState>();

class KitSanaApp extends StatefulWidget {
  const KitSanaApp({super.key});

  @override
  State<KitSanaApp> createState() => _KitSanaAppState();
}

class _KitSanaAppState extends State<KitSanaApp> {
  bool _cerrando = false;

  @override
  void initState() {
    super.initState();
    ApiClient.onUnauthorized = _manejarSesionVencida;
  }

  @override
  void dispose() {
    ApiClient.onUnauthorized = null;
    super.dispose();
  }

  Future<void> _manejarSesionVencida() async {
    if (_cerrando) return;
    _cerrando = true;
    await Session.clear();
    navigatorKey.currentState?.pushNamedAndRemoveUntil('/login', (_) => false);
    messengerKey.currentState?.showSnackBar(
      const SnackBar(
        content: Text('Tu sesión venció. Inicia sesión nuevamente.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    _cerrando = false;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([AppSettings.instance, Session.instance]),
      builder: (context, _) {
        final settings = AppSettings.instance;
        return MaterialApp(
          navigatorKey: navigatorKey,
          scaffoldMessengerKey: messengerKey,
          title: 'KitSana',
          debugShowCheckedModeBanner: false,
          theme: KitTheme.build(altoContraste: settings.altoContraste),
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(settings.escalaTexto),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: Session.activa ? const MainShell() : const LoginScreen(),
          routes: {
            '/login': (_) => const LoginScreen(),
            '/register': (_) => const RegisterScreen(),
            '/home': (_) => const MainShell(),
            '/emergencia': (_) => const EmergenciaScreen(),
          },
        );
      },
    );
  }
}
