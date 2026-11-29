import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../../api/kitsana_api.dart';
import '../../core/palette.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/boton_principal.dart';
import '../../core/widgets/sos_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _correo = TextEditingController();
  final _password = TextEditingController();
  bool _ocultarPassword = true;
  bool _cargando = false;
  String? _error;

  @override
  void dispose() {
    _correo.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      await KitSanaApi.login(_correo.text, _password.text);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.textoCompleto);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _autocompletarDemoAdmin() {
    setState(() {
      _correo.text = 'admin@kitsana.local';
      _password.text = 'Admin12345';
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              children: [
                Appear(
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Palette.marino, Palette.marinoClaro],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(Icons.health_and_safety_rounded, color: Palette.celeste, size: 30),
                            ),
                            ActionChip(
                              backgroundColor: Colors.white.withValues(alpha: 0.14),
                              side: BorderSide.none,
                              avatar: const Icon(Icons.admin_panel_settings_rounded, color: Palette.celeste, size: 16),
                              label: const Text(
                                'Demo Admin',
                                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                              onPressed: _autocompletarDemoAdmin,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'KitSana',
                          style: textTheme.headlineLarge?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Primeros auxilios paso a paso con guías animadas, evaluación de síntomas y ruta de aprendizaje.',
                          style: TextStyle(color: Palette.celeste, fontSize: 14, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Appear(
                  delay: const Duration(milliseconds: 80),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: Palette.borde),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Iniciar sesión', style: textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text('Accede a tu ficha médica, contactos y progreso', style: textTheme.bodySmall),
                          const SizedBox(height: 18),
                          TextFormField(
                            controller: _correo,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Correo electrónico',
                              prefixIcon: Icon(Icons.mail_outline_rounded),
                            ),
                            validator: (v) {
                              if (v == null || !v.contains('@')) return 'Ingresa un correo válido';
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _password,
                            obscureText: _ocultarPassword,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _entrar(),
                            decoration: InputDecoration(
                              labelText: 'Contraseña',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                icon: Icon(_ocultarPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                                onPressed: () => setState(() => _ocultarPassword = !_ocultarPassword),
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Ingresa tu contraseña';
                              return null;
                            },
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Palette.rojoSuave,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline_rounded, color: Palette.rojo, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _error!,
                                      style: const TextStyle(color: Palette.rojo, fontSize: 13, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          BotonPrincipal(
                            texto: 'Entrar a KitSana',
                            icono: Icons.login_rounded,
                            cargando: _cargando,
                            onPressed: _entrar,
                          ),
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: () => Navigator.pushNamed(context, '/register'),
                            child: const Text(
                              '¿No tienes cuenta? Regístrate gratis',
                              style: TextStyle(color: Palette.azul, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Appear(
                  delay: const Duration(milliseconds: 130),
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      backgroundColor: Colors.white,
                      foregroundColor: Palette.marino,
                      side: const BorderSide(color: Palette.borde, width: 1.3),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.explore_outlined, color: Palette.azul),
                    label: const Text(
                      'Explorar guías sin cuenta',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Appear(
                  delay: Duration(milliseconds: 170),
                  child: SosButton(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
