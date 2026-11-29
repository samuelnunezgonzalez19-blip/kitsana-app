import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../../api/kitsana_api.dart';
import '../../core/palette.dart';
import '../../core/widgets/boton_principal.dart';
import '../../core/widgets/kit_app_bar.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _password = TextEditingController();
  final _confirmar = TextEditingController();
  bool _ocultar = true;
  bool _conocimientoMedico = false;
  bool _cargando = false;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _password.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      await KitSanaApi.register(
        nombre: _nombre.text,
        correo: _correo.text,
        password: _password.text,
        conocimientoMedico: _conocimientoMedico,
      );
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.textoCompleto);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: kitAppBar('Crear cuenta'),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Container(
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
                        Text('Únete a KitSana', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          'Guarda tu grupo sanguíneo, contactos de emergencia y avances en primeros auxilios.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _nombre,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Nombre completo',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: (v) => (v == null || v.trim().length < 2) ? 'Ingresa tu nombre (mínimo 2 caracteres)' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _correo,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Correo electrónico',
                            prefixIcon: Icon(Icons.mail_outline_rounded),
                          ),
                          validator: (v) {
                            if (v == null || !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim())) {
                              return 'Ingresa un correo electrónico válido';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _password,
                          obscureText: _ocultar,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'Contraseña (mínimo 8 caracteres)',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              icon: Icon(_ocultar ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                              onPressed: () => setState(() => _ocultar = !_ocultar),
                            ),
                          ),
                          validator: (v) => (v == null || v.length < 8) ? 'Debe tener al menos 8 caracteres' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _confirmar,
                          obscureText: _ocultar,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'Confirmar contraseña',
                            prefixIcon: Icon(Icons.lock_reset_rounded),
                          ),
                          validator: (v) => (v != _password.text) ? 'Las contraseñas no coinciden' : null,
                        ),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: Palette.fondo,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Palette.borde),
                          ),
                          child: SwitchListTile(
                            value: _conocimientoMedico,
                            onChanged: (v) => setState(() => _conocimientoMedico = v),
                            title: const Text(
                              'Tengo formación médica o en salud',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Palette.marino),
                            ),
                            subtitle: const Text(
                              'Opcional · Nos ayuda a contextualizar tu perfil',
                              style: TextStyle(fontSize: 12, color: Palette.gris),
                            ),
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Palette.rojoSuave,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _error!,
                              style: const TextStyle(color: Palette.rojo, fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        BotonPrincipal(
                          texto: 'Crear cuenta',
                          icono: Icons.check_circle_outline_rounded,
                          cargando: _cargando,
                          onPressed: _registrar,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
