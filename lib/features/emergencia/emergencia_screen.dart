import 'package:flutter/material.dart';

import '../../api/kitsana_api.dart';
import '../../core/llamar.dart';
import '../../core/palette.dart';
import '../../core/session.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/pulse.dart';
import '../../models/numero_emergencia.dart';
import '../../models/perfil.dart';

/// Pantalla de emergencia de alto contraste con líneas oficiales (con respaldo offline)
/// y contactos personales de confianza del usuario.
class EmergenciaScreen extends StatefulWidget {
  const EmergenciaScreen({super.key});

  @override
  State<EmergenciaScreen> createState() => _EmergenciaScreenState();
}

class _EmergenciaScreenState extends State<EmergenciaScreen> {
  late Future<List<NumeroEmergencia>> _numerosFuture;
  List<ContactoEmergencia> _contactosPersonales = [];

  @override
  void initState() {
    super.initState();
    _numerosFuture = KitSanaApi.getNumerosEmergencia();
    _cargarContactos();
  }

  Future<void> _cargarContactos() async {
    if (!Session.activa) return;
    try {
      final perfil = await KitSanaApi.getPerfil();
      if (mounted) setState(() => _contactosPersonales = perfil.contactos);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.marino,
      appBar: AppBar(
        backgroundColor: Palette.marino,
        foregroundColor: Colors.white,
        title: const Text('Emergencia', style: TextStyle(color: Colors.white)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Appear(
            child: Column(
              children: [
                const Text(
                  'Mantén la calma. Toca el botón para marcar de inmediato.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Palette.celeste, fontSize: 14),
                ),
                const SizedBox(height: 16),
                RippleRings(
                  size: 210,
                  child: Material(
                    color: Palette.rojo,
                    shape: const CircleBorder(),
                    elevation: 6,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => llamar(context, '123'),
                      child: const SizedBox(
                        width: 146,
                        height: 146,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.call_rounded, color: Colors.white, size: 36),
                            SizedBox(height: 4),
                            Text(
                              '123',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                              ),
                            ),
                            Text(
                              'LLAMAR YA',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_contactosPersonales.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Tus contactos de confianza',
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            ..._contactosPersonales.map(
              (c) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _TarjetaNumero(
                  titulo: c.nombre,
                  subtitulo: c.relacion ?? 'Contacto personal',
                  numero: c.telefono,
                  destacado: true,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          const Text(
            'Líneas oficiales de atención',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          FutureBuilder<List<NumeroEmergencia>>(
            future: _numerosFuture,
            builder: (context, snapshot) {
              final lista = (snapshot.hasData && snapshot.data!.isNotEmpty)
                  ? snapshot.data!
                  : NumeroEmergencia.porDefecto;
              return Column(
                children: lista
                    .map(
                      (n) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _TarjetaNumero(
                          titulo: '${n.nombre} (${n.cobertura})',
                          subtitulo: n.servicio,
                          numero: n.numero,
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TarjetaNumero extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final String numero;
  final bool destacado;

  const _TarjetaNumero({
    required this.titulo,
    required this.subtitulo,
    required this.numero,
    this.destacado = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: destacado ? Palette.celeste.withValues(alpha: 0.16) : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: destacado ? Palette.celeste : Colors.white.withValues(alpha: 0.16),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                ),
                if (subtitulo.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitulo,
                    style: const TextStyle(color: Palette.celeste, fontSize: 12.5),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: () => llamar(context, numero),
            style: FilledButton.styleFrom(
              backgroundColor: Palette.celeste,
              foregroundColor: Palette.marino,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.call_rounded, size: 17),
            label: Text(numero, style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}
