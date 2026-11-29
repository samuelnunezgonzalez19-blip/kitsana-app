import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../../api/kitsana_api.dart';
import '../../core/palette.dart';
import '../../core/session.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/boton_principal.dart';
import '../../core/widgets/kit_app_bar.dart';
import '../../core/widgets/pulse.dart';
import '../../models/aprendizaje.dart';
import '../tecnicas/tecnica_screen.dart';
import 'recompensa.dart';

class AprendizajeScreen extends StatefulWidget {
  final bool embebida;

  const AprendizajeScreen({super.key, this.embebida = false});

  @override
  State<AprendizajeScreen> createState() => _AprendizajeScreenState();
}

class _AprendizajeScreenState extends State<AprendizajeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  late Future<_DatosAprendizaje> _future;

  @override
  void initState() {
    super.initState();
    if (Session.activa) {
      _future = _cargar();
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<_DatosAprendizaje> _cargar() async {
    final resultados = await Future.wait([
      KitSanaApi.getProgreso(),
      KitSanaApi.getRutaAprendizaje(),
      KitSanaApi.getRankingSemanal(),
    ]);
    return _DatosAprendizaje(
      progreso: resultados[0] as Progreso,
      unidades: resultados[1] as List<UnidadRuta>,
      ranking: resultados[2] as RankingSemanal,
    );
  }

  void _refrescar() => setState(() => _future = _cargar());

  Future<void> _abrirLeccion(UnidadRuta unidad, LeccionRuta leccion) async {
    if (leccion.estado == 'completada') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ya completaste esta lección.'), behavior: SnackBarBehavior.floating),
      );
      return;
    }
    if (leccion.estado == 'bloqueada') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Completa la lección anterior para desbloquear esta.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (unidad.tecnicaId == null) {
      try {
        final r = await KitSanaApi.completarLeccion(leccion.id);
        if (!mounted) return;
        await mostrarRecompensa(context, r);
        _refrescar();
      } on ApiException catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.textoCompleto)));
      }
      return;
    }

    final completada = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TecnicaScreen(
          tecnicaId: unidad.tecnicaId!,
          leccionId: leccion.id,
        ),
      ),
    );
    if (completada == true && mounted) _refrescar();
  }

  @override
  Widget build(BuildContext context) {
    if (!Session.activa) {
      final guest = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Palette.borde),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.school_rounded, size: 48, color: Palette.azul),
                const SizedBox(height: 12),
                Text('Ruta de aprendizaje', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                const Text(
                  'Inicia sesión o crea una cuenta gratuita para ganar XP, mantener tu racha diaria y competir en la tabla semanal.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Palette.gris, fontSize: 14, height: 1.4),
                ),
                const SizedBox(height: 18),
                BotonPrincipal(
                  texto: 'Iniciar sesión',
                  icono: Icons.login_rounded,
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                ),
              ],
            ),
          ),
        ),
      );
      return widget.embebida ? guest : Scaffold(appBar: kitAppBar('Aprender'), body: guest);
    }

    final body = AsyncBody<_DatosAprendizaje>(
      future: _future,
      onRetry: _refrescar,
      builder: (context, datos) {
        return Column(
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Palette.marino,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MiniStat(
                    icono: Icons.local_fire_department_rounded,
                    valor: '${datos.progreso.racha}d',
                    etiqueta: 'Racha',
                    color: Palette.dorado,
                  ),
                  _MiniStat(
                    icono: Icons.bolt_rounded,
                    valor: '${datos.progreso.xp}',
                    etiqueta: 'XP Total',
                    color: Palette.celeste,
                  ),
                  _MiniStat(
                    icono: Icons.favorite_rounded,
                    valor: '${datos.progreso.vidas}',
                    etiqueta: 'Vidas',
                    color: Palette.coral,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TabBar(
              controller: _tabs,
              labelColor: Palette.marino,
              unselectedLabelColor: Palette.gris,
              indicatorColor: Palette.azul,
              tabs: const [
                Tab(text: 'Ruta por unidades'),
                Tab(text: 'Tabla semanal'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _VistaRuta(unidades: datos.unidades, onTapLeccion: _abrirLeccion),
                  _VistaRanking(ranking: datos.ranking),
                ],
              ),
            ),
          ],
        );
      },
    );

    if (widget.embebida) return body;
    return Scaffold(appBar: kitAppBar('Aprender'), body: body);
  }
}

class _DatosAprendizaje {
  final Progreso progreso;
  final List<UnidadRuta> unidades;
  final RankingSemanal ranking;

  const _DatosAprendizaje({
    required this.progreso,
    required this.unidades,
    required this.ranking,
  });
}

class _MiniStat extends StatelessWidget {
  final IconData icono;
  final String valor;
  final String etiqueta;
  final Color color;

  const _MiniStat({
    required this.icono,
    required this.valor,
    required this.etiqueta,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, color: color, size: 19),
            const SizedBox(width: 4),
            Text(valor, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 2),
        Text(etiqueta, style: const TextStyle(color: Palette.celeste, fontSize: 11.5)),
      ],
    );
  }
}

class _VistaRuta extends StatelessWidget {
  final List<UnidadRuta> unidades;
  final void Function(UnidadRuta, LeccionRuta) onTapLeccion;

  const _VistaRuta({required this.unidades, required this.onTapLeccion});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
      itemCount: unidades.length,
      itemBuilder: (context, uIdx) {
        final unidad = unidades[uIdx];
        return Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Appear(
                delay: Duration(milliseconds: 60 * uIdx),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Palette.fondoSecundario,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Palette.borde),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          unidad.titulo,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: Palette.marino,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${unidad.leccionesCompletadas}/${unidad.leccionesTotales}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Palette.azul,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...unidad.lecciones.asMap().entries.map((entry) {
                final lIdx = entry.key;
                final leccion = entry.value;
                final completada = leccion.estado == 'completada';
                final actual = leccion.estado == 'actual';

                final Color bg = completada
                    ? Palette.verde
                    : (actual ? Palette.azul : Palette.grisClaro);
                final IconData ic = completada
                    ? Icons.check_rounded
                    : (actual ? Icons.play_arrow_rounded : Icons.lock_rounded);

                final circulo = GestureDetector(
                  onTap: () => onTapLeccion(unidad, leccion),
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: bg,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: bg.withValues(alpha: 0.30),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(ic, color: Colors.white, size: 28),
                  ),
                );

                return Appear(
                  delay: Duration(milliseconds: 60 * uIdx + 40 * lIdx),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => onTapLeccion(unidad, leccion),
                      child: Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: actual ? Palette.azul : Palette.borde,
                            width: actual ? 1.8 : 1.0,
                          ),
                        ),
                        child: Row(
                          children: [
                            actual ? Pulse(scale: 1.07, child: circulo) : circulo,
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    actual
                                        ? 'SIGUIENTE · +${leccion.xp} XP'
                                        : (completada ? 'COMPLETADA · +${leccion.xp} XP' : 'BLOQUEADA · +${leccion.xp} XP'),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: completada
                                          ? Palette.verde
                                          : (actual ? Palette.azul : Palette.gris),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    leccion.titulo,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Palette.marino,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Duración estimada: ${leccion.duracionMin} min',
                                    style: const TextStyle(fontSize: 12, color: Palette.gris),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              actual ? Icons.arrow_forward_ios_rounded : Icons.chevron_right_rounded,
                              size: 16,
                              color: actual ? Palette.azul : Palette.gris,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _VistaRanking extends StatelessWidget {
  final RankingSemanal ranking;

  const _VistaRanking({required this.ranking});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Palette.fondoSecundario,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Palette.borde),
          ),
          child: Row(
            children: [
              const Icon(Icons.emoji_events_rounded, color: Palette.naranja, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Tu posición actual: #${ranking.posicionUsuario} · Quedan ${ranking.diasRestantes} ${ranking.diasRestantes == 1 ? 'día' : 'días'}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: Palette.marino),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...ranking.filas.map((e) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                color: e.esUsuario ? Palette.fondoSecundario : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: e.esUsuario ? Palette.azul : Palette.borde,
                  width: e.esUsuario ? 1.6 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 32,
                    child: e.posicion == 1
                        ? const Icon(Icons.emoji_events_rounded, color: Palette.naranja, size: 22)
                        : Text(
                            '#${e.posicion}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: e.posicion <= 3 ? Palette.azul : Palette.marino,
                            ),
                          ),
                  ),
                  Expanded(
                    child: Text(
                      e.esUsuario ? '${e.nombre} (Tú)' : e.nombre,
                      style: TextStyle(
                        fontWeight: e.esUsuario ? FontWeight.w800 : FontWeight.w600,
                        color: Palette.marino,
                      ),
                    ),
                  ),
                  Text(
                    '${e.xp} XP',
                    style: const TextStyle(fontWeight: FontWeight.w800, color: Palette.azul),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
