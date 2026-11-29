import 'package:flutter/material.dart';

import '../../api/kitsana_api.dart';
import '../../core/palette.dart';
import '../../core/session.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/sos_button.dart';
import '../../models/aprendizaje.dart';
import '../tecnicas/tecnica_screen.dart';

class HomeScreen extends StatefulWidget {
  final int refreshSignal;
  final void Function({String? categoria}) onIrAGuias;
  final VoidCallback onIrADiagnostico;
  final VoidCallback onIrAAprender;

  const HomeScreen({
    super.key,
    this.refreshSignal = 0,
    required this.onIrAGuias,
    required this.onIrADiagnostico,
    required this.onIrAAprender,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Progreso? _progreso;

  @override
  void initState() {
    super.initState();
    _cargarProgreso();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshSignal != oldWidget.refreshSignal) {
      _cargarProgreso();
    }
  }

  Future<void> _cargarProgreso() async {
    if (!Session.activa) {
      if (mounted && _progreso != null) setState(() => _progreso = null);
      return;
    }
    try {
      final p = await KitSanaApi.getProgreso();
      if (mounted) setState(() => _progreso = p);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final nombre = Session.nombre?.split(' ').first ?? 'Invitado';
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: _cargarProgreso,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Appear(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hola, $nombre',
                  style: textTheme.headlineMedium,
                ),
                const SizedBox(height: 3),
                Text(
                  '¿En qué situación podemos ayudarte hoy?',
                  style: textTheme.bodyMedium?.copyWith(color: Palette.gris),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Appear(
            delay: Duration(milliseconds: 50),
            child: SosButton(),
          ),
          const SizedBox(height: 16),
          if (_progreso != null)
            Appear(
              delay: const Duration(milliseconds: 90),
              child: _TarjetaProgreso(progreso: _progreso!, onTap: widget.onIrAAprender),
            )
          else if (!Session.activa)
            Appear(
              delay: const Duration(milliseconds: 90),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Palette.marino,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shield_outlined, color: Palette.celeste, size: 28),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Modo de consulta rápida',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14.5),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Inicia sesión para guardar tu ficha médica y progreso.',
                            style: TextStyle(color: Palette.celeste, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/login'),
                      child: const Text('Entrar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 20),
          Appear(
            delay: const Duration(milliseconds: 130),
            child: Text('Acciones principales', style: textTheme.titleMedium),
          ),
          const SizedBox(height: 10),
          Appear(
            delay: const Duration(milliseconds: 160),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.12,
              children: [
                _AccesoRapido(
                  icono: Icons.troubleshoot_rounded,
                  titulo: 'Evaluar síntomas',
                  subtitulo: 'Diagnóstico inmediato',
                  colorFondo: Palette.marino,
                  colorTexto: Colors.white,
                  colorIcono: Palette.celeste,
                  onTap: widget.onIrADiagnostico,
                ),
                _AccesoRapido(
                  icono: Icons.favorite_rounded,
                  titulo: 'RCP y Paro',
                  subtitulo: 'Cronómetro 110 CPM',
                  colorFondo: Palette.rojoSuave,
                  colorTexto: Palette.rojo,
                  colorIcono: Palette.rojo,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TecnicaScreen(tecnicaId: 'tec-rcp')),
                  ),
                ),
                _AccesoRapido(
                  icono: Icons.medical_services_rounded,
                  titulo: 'Todas las guías',
                  subtitulo: 'Heridas, quemaduras...',
                  colorFondo: Colors.white,
                  colorTexto: Palette.marino,
                  colorIcono: Palette.azul,
                  onTap: () => widget.onIrAGuias(categoria: ''),
                ),
                _AccesoRapido(
                  icono: Icons.school_rounded,
                  titulo: 'Ruta de práctica',
                  subtitulo: 'Gana XP y racha',
                  colorFondo: Palette.fondoSecundario,
                  colorTexto: Palette.marino,
                  colorIcono: Palette.azul,
                  onTap: widget.onIrAAprender,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Appear(
            delay: const Duration(milliseconds: 200),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Palette.borde),
              ),
              child: const Row(
                children: [
                  Icon(Icons.verified_user_outlined, color: Palette.azul, size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Recuerda mantener actualizados tu grupo sanguíneo, alergias y contactos de confianza en la pestaña Perfil.',
                      style: TextStyle(fontSize: 13, color: Palette.gris, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaProgreso extends StatelessWidget {
  final Progreso progreso;
  final VoidCallback onTap;

  const _TarjetaProgreso({required this.progreso, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ratio = progreso.meta > 0
        ? (progreso.xpHoy / progreso.meta).clamp(0.0, 1.0)
        : 0.0;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Palette.marino, Palette.marinoClaro],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _StatChip(icono: Icons.local_fire_department_rounded, valor: '${progreso.racha}d', color: Palette.dorado),
                const SizedBox(width: 8),
                _StatChip(icono: Icons.bolt_rounded, valor: '${progreso.xp} XP', color: Palette.celeste),
                const SizedBox(width: 8),
                _StatChip(icono: Icons.favorite_rounded, valor: '${progreso.vidas}', color: Palette.coral),
                const Spacer(),
                const Icon(Icons.chevron_right_rounded, color: Palette.celeste),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Meta diaria de aprendizaje',
                  style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                ),
                Text(
                  '${progreso.xpHoy} / ${progreso.meta} XP',
                  style: const TextStyle(color: Palette.celeste, fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                backgroundColor: Colors.white.withValues(alpha: 0.16),
                valueColor: const AlwaysStoppedAnimation<Color>(Palette.celesteIntenso),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icono;
  final String valor;
  final Color color;

  const _StatChip({required this.icono, required this.valor, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 15, color: color),
          const SizedBox(width: 4),
          Text(valor, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _AccesoRapido extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String subtitulo;
  final Color colorFondo;
  final Color colorTexto;
  final Color colorIcono;
  final VoidCallback onTap;

  const _AccesoRapido({
    required this.icono,
    required this.titulo,
    required this.subtitulo,
    required this.colorFondo,
    required this.colorTexto,
    required this.colorIcono,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorFondo,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: colorFondo == Colors.white ? Palette.borde : colorFondo,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colorIcono.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icono, color: colorIcono, size: 24),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: TextStyle(color: colorTexto, fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitulo,
                  style: TextStyle(color: colorTexto.withValues(alpha: 0.78), fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
