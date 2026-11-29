import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../../api/kitsana_api.dart';
import '../../core/llamar.dart';
import '../../core/palette.dart';
import '../../core/session.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/boton_principal.dart';
import '../../core/widgets/kit_app_bar.dart';
import '../../models/perfil.dart';

class PerfilScreen extends StatefulWidget {
  final bool embebida;

  const PerfilScreen({super.key, this.embebida = false});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  late Future<Perfil> _future;

  static const _gruposSanguineos = ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];

  @override
  void initState() {
    super.initState();
    if (Session.activa) {
      _future = KitSanaApi.getPerfil();
    }
  }

  void _refrescar() => setState(() => _future = KitSanaApi.getPerfil());

  Future<void> _editarPerfil(Perfil p) async {
    final nombre = TextEditingController(text: p.nombre);
    final edadCtrl = TextEditingController(text: p.edad != null ? '${p.edad}' : '');
    final alergias = TextEditingController(text: p.alergias);
    final condicion = TextEditingController(text: p.condicionMedica);
    String? grupoSanguineo = _gruposSanguineos.contains(p.grupoSanguineo) ? p.grupoSanguineo : null;

    final guardado = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          title: const Text('Editar ficha médica'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nombre, decoration: const InputDecoration(labelText: 'Nombre')),
                const SizedBox(height: 10),
                TextField(
                  controller: edadCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Edad (años, opcional)'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: grupoSanguineo,
                  decoration: const InputDecoration(labelText: 'Grupo sanguíneo'),
                  items: [
                    const DropdownMenuItem<String>(value: null, child: Text('Sin registrar')),
                    ..._gruposSanguineos.map((t) => DropdownMenuItem(value: t, child: Text(t))),
                  ],
                  onChanged: (v) => setModal(() => grupoSanguineo = v),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: alergias,
                  decoration: const InputDecoration(labelText: 'Alergias conocidas'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: condicion,
                  decoration: const InputDecoration(labelText: 'Condición médica relevante'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () async {
                final edadTexto = edadCtrl.text.trim();
                int? edadParsed;
                if (edadTexto.isNotEmpty) {
                  edadParsed = int.tryParse(edadTexto);
                  if (edadParsed == null || edadParsed < 0 || edadParsed > 120) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(content: Text('La edad debe estar entre 0 y 120 años.')),
                    );
                    return;
                  }
                }
                try {
                  await KitSanaApi.actualizarPerfil(
                    nombre: nombre.text,
                    edad: edadParsed,
                    limpiarEdad: edadTexto.isEmpty,
                    grupoSanguineo: grupoSanguineo ?? '',
                    alergias: alergias.text,
                    condicionMedica: condicion.text,
                  );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on ApiException catch (e) {
                  if (!ctx.mounted) return;
                  ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(e.textoCompleto)));
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    if (guardado == true) _refrescar();
  }

  Future<void> _agregarContacto() async {
    final nombre = TextEditingController();
    final telefono = TextEditingController();
    final relacion = TextEditingController();

    final agregado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo contacto de emergencia'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nombre, decoration: const InputDecoration(labelText: 'Nombre')),
              const SizedBox(height: 10),
              TextField(
                controller: telefono,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Teléfono (7 a 15 dígitos)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: relacion,
                decoration: const InputDecoration(labelText: 'Parentesco o relación (ej. Madre)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () async {
              if (nombre.text.trim().isEmpty || telefono.text.trim().isEmpty) return;
              try {
                await KitSanaApi.agregarContacto(
                  nombre: nombre.text,
                  telefono: telefono.text,
                  relacion: relacion.text,
                );
                if (ctx.mounted) Navigator.pop(ctx, true);
              } on ApiException catch (e) {
                if (!ctx.mounted) return;
                ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(e.textoCompleto)));
              }
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );

    if (agregado == true) _refrescar();
  }

  Future<void> _cerrarSesion() async {
    await Session.clear();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  Widget _bloqueAccesibilidad() {
    return ListenableBuilder(
      listenable: AppSettings.instance,
      builder: (context, _) {
        final settings = AppSettings.instance;
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Palette.borde),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Accesibilidad y lectura', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: settings.altoContraste,
                onChanged: settings.setAltoContraste,
                title: const Text('Modo alto contraste', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Refuerza bordes y contraste de texto en emergencias'),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Tamaño de texto', style: TextStyle(fontWeight: FontWeight.w600)),
                  Text(
                    '${(settings.escalaTexto * 100).round()}%',
                    style: const TextStyle(fontWeight: FontWeight.w800, color: Palette.azul),
                  ),
                ],
              ),
              Slider(
                value: settings.escalaTexto,
                min: 0.9,
                max: 1.3,
                divisions: 4,
                onChanged: settings.setEscalaTexto,
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!Session.activa) {
      final guest = ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Palette.borde),
            ),
            child: Column(
              children: [
                const Icon(Icons.medical_information_outlined, size: 46, color: Palette.azul),
                const SizedBox(height: 12),
                Text('Ficha médica personal', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                const Text(
                  'Inicia sesión para registrar tu grupo sanguíneo, alergias, condiciones médicas y contactos de emergencia.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Palette.gris, fontSize: 14, height: 1.4),
                ),
                const SizedBox(height: 18),
                BotonPrincipal(
                  texto: 'Iniciar sesión o registrarse',
                  icono: Icons.login_rounded,
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _bloqueAccesibilidad(),
        ],
      );
      return widget.embebida ? guest : Scaffold(appBar: kitAppBar('Mi perfil'), body: guest);
    }

    final body = AsyncBody<Perfil>(
      future: _future,
      onRetry: _refrescar,
      builder: (context, perfil) {
        final inicial = perfil.nombre.isNotEmpty ? perfil.nombre[0].toUpperCase() : 'K';

        return RefreshIndicator(
          onRefresh: () async => _refrescar(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Appear(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Palette.marino,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Palette.celeste,
                        foregroundColor: Palette.marino,
                        child: Text(inicial, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              perfil.nombre,
                              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              perfil.correo,
                              style: const TextStyle(color: Palette.celeste, fontSize: 13),
                            ),
                            if (perfil.grupoSanguineo.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Palette.rojo,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'Grupo sanguíneo: ${perfil.grupoSanguineo}',
                                  style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _editarPerfil(perfil),
                        icon: const Icon(Icons.edit_rounded, color: Palette.celeste),
                        tooltip: 'Editar ficha médica',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Appear(
                delay: const Duration(milliseconds: 60),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Palette.borde),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Ficha médica de emergencia', style: Theme.of(context).textTheme.titleMedium),
                          TextButton(
                            onPressed: () => _editarPerfil(perfil),
                            child: const Text('Editar'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _FilaDato(etiqueta: 'Edad', valor: perfil.edad != null ? '${perfil.edad} años' : 'No registrada'),
                      _FilaDato(
                        etiqueta: 'Grupo sanguíneo',
                        valor: perfil.grupoSanguineo.isNotEmpty ? perfil.grupoSanguineo : 'No registrado',
                      ),
                      _FilaDato(etiqueta: 'Alergias', valor: perfil.alergias.isNotEmpty ? perfil.alergias : 'N/A'),
                      _FilaDato(
                        etiqueta: 'Condición médica',
                        valor: perfil.condicionMedica.isNotEmpty ? perfil.condicionMedica : 'N/A',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Appear(
                delay: const Duration(milliseconds: 110),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Palette.borde),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Contactos de confianza (${perfil.contactos.length}/5)',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          if (perfil.contactos.length < 5)
                            IconButton(
                              onPressed: _agregarContacto,
                              icon: const Icon(Icons.person_add_alt_1_rounded, color: Palette.azul),
                            ),
                        ],
                      ),
                      if (perfil.contactos.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'Aún no has agregado contactos de emergencia.',
                            style: TextStyle(color: Palette.gris, fontSize: 13.5),
                          ),
                        )
                      else
                        ...perfil.contactos.map(
                          (c) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(c.nombre, style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text('${c.telefono}${c.relacion != null ? ' · ${c.relacion}' : ''}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.call_rounded, color: Palette.verde),
                                  onPressed: () => llamar(context, c.telefono),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, color: Palette.rojo),
                                  onPressed: () async {
                                    await KitSanaApi.eliminarContacto(c.id);
                                    _refrescar();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Appear(
                delay: const Duration(milliseconds: 150),
                child: _bloqueAccesibilidad(),
              ),
              const SizedBox(height: 20),
              BotonPrincipal(
                texto: 'Cerrar sesión',
                icono: Icons.logout_rounded,
                oscuro: true,
                onPressed: _cerrarSesion,
              ),
            ],
          ),
        );
      },
    );

    if (widget.embebida) return body;
    return Scaffold(appBar: kitAppBar('Mi perfil'), body: body);
  }
}

class _FilaDato extends StatelessWidget {
  final String etiqueta;
  final String valor;

  const _FilaDato({required this.etiqueta, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(etiqueta, style: const TextStyle(color: Palette.gris, fontSize: 13.5)),
          ),
          Expanded(
            child: Text(
              valor,
              style: const TextStyle(color: Palette.marino, fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
