import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../api/api_client.dart';
import '../../api/kitsana_api.dart';
import '../../core/palette.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/boton_principal.dart';
import '../../core/widgets/kit_app_bar.dart';
import '../../core/widgets/sos_button.dart';
import '../../models/tecnica.dart';
import '../aprendizaje/recompensa.dart';
import 'ilustracion_tecnica.dart';

class TecnicaScreen extends StatefulWidget {
  final String tecnicaId;
  final String grupoEdadInicial;
  final String? leccionId;

  const TecnicaScreen({
    super.key,
    required this.tecnicaId,
    this.grupoEdadInicial = 'adulto',
    this.leccionId,
  });

  @override
  State<TecnicaScreen> createState() => _TecnicaScreenState();
}

class _TecnicaScreenState extends State<TecnicaScreen> {
  late Future<Tecnica> _future;
  late String _grupoEdad;
  final Set<int> _pasosCompletados = {};
  bool _completandoLeccion = false;

  @override
  void initState() {
    super.initState();
    _grupoEdad = widget.grupoEdadInicial;
    _cargar();
  }

  void _cargar() {
    _future = KitSanaApi.getTecnica(widget.tecnicaId, edad: _grupoEdad);
  }

  Future<void> _completarLeccion() async {
    if (widget.leccionId == null) return;
    setState(() => _completandoLeccion = true);
    try {
      final res = await KitSanaApi.completarLeccion(widget.leccionId!);
      if (!mounted) return;
      await mostrarRecompensa(context, res);
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.textoCompleto)));
    } finally {
      if (mounted) setState(() => _completandoLeccion = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: kitAppBar('Protocolo paso a paso'),
      body: AsyncBody<Tecnica>(
        future: _future,
        onRetry: () => setState(_cargar),
        builder: (context, tecnica) {
          final pasos = tecnica.pasosPara(_grupoEdad);
          final progreso = pasos.isEmpty ? 0.0 : (_pasosCompletados.length / pasos.length).clamp(0.0, 1.0);

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  children: [
                    BannerEmergencia123(
                      onTap: () => Navigator.pushNamed(context, '/emergencia'),
                    ),
                    const SizedBox(height: 14),
                    Appear(
                      child: IlustracionTecnica(clave: tecnica.ilustracion),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      Tecnica.etiquetaCategoria(tecnica.categoria).toUpperCase(),
                      style: const TextStyle(
                        color: Palette.azul,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(tecnica.nombre, style: Theme.of(context).textTheme.headlineSmall),
                    if (tecnica.advertencia.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: tecnica.urgente ? Palette.rojoSuave : Palette.naranjaSuave,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: (tecnica.urgente ? Palette.rojo : Palette.naranja).withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: tecnica.urgente ? Palette.rojo : Palette.naranja,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                tecnica.advertencia,
                                style: TextStyle(
                                  color: tecnica.urgente ? Palette.rojo : Palette.marino,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  height: 1.38,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (tecnica.cronometro != null) ...[
                      const SizedBox(height: 14),
                      _TemporizadorRcp(cronometro: tecnica.cronometro!),
                    ],
                    if (tecnica.aplicaA.length > 1) ...[
                      const SizedBox(height: 16),
                      SegmentedButton<String>(
                        segments: [
                          if (tecnica.aplicaA.contains('adulto'))
                            const ButtonSegment(value: 'adulto', label: Text('Adulto'), icon: Icon(Icons.person_rounded)),
                          if (tecnica.aplicaA.contains('nino'))
                            const ButtonSegment(value: 'nino', label: Text('Niño'), icon: Icon(Icons.child_care_rounded)),
                          if (tecnica.aplicaA.contains('bebe'))
                            const ButtonSegment(value: 'bebe', label: Text('Bebé'), icon: Icon(Icons.crib_rounded)),
                        ],
                        selected: {_grupoEdad},
                        onSelectionChanged: (s) => setState(() {
                          _grupoEdad = s.first;
                          _pasosCompletados.clear();
                          _cargar();
                        }),
                      ),
                    ],
                    if (pasos.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Lista de verificación',
                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Palette.marino),
                          ),
                          Text(
                            '${_pasosCompletados.length} de ${pasos.length} pasos',
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Palette.azul),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progreso,
                          minHeight: 7,
                          backgroundColor: Palette.fondoSecundario,
                          valueColor: const AlwaysStoppedAnimation<Color>(Palette.verde),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    ...pasos.asMap().entries.map((entry) {
                      final i = entry.key;
                      final paso = entry.value;
                      final hecho = _pasosCompletados.contains(paso.orden);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Appear(
                          delay: Duration(milliseconds: 40 * i),
                          child: _TarjetaPaso(
                            numero: i + 1,
                            paso: paso,
                            completado: hecho,
                            onToggle: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                if (hecho) {
                                  _pasosCompletados.remove(paso.orden);
                                } else {
                                  _pasosCompletados.add(paso.orden);
                                }
                              });
                            },
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              if (widget.leccionId != null)
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Palette.borde)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: BotonPrincipal(
                      texto: 'Completar lección (+20 XP)',
                      icono: Icons.emoji_events_rounded,
                      cargando: _completandoLeccion,
                      onPressed: _completarLeccion,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _TarjetaPaso extends StatelessWidget {
  final int numero;
  final PasoTecnica paso;
  final bool completado;
  final VoidCallback onToggle;

  const _TarjetaPaso({
    required this.numero,
    required this.paso,
    required this.completado,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: completado ? Palette.verdeSuave.withValues(alpha: 0.45) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: completado ? Palette.verde.withValues(alpha: 0.5) : Palette.borde,
          width: completado ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: completado ? Palette.verde : Palette.marino,
                  foregroundColor: Colors.white,
                  child: completado
                      ? const Icon(Icons.check_rounded, size: 17)
                      : Text('$numero', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    paso.titulo,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Palette.marino,
                      decoration: completado ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
                Checkbox(
                  value: completado,
                  activeColor: Palette.verde,
                  onChanged: (_) => onToggle(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            paso.instruccion,
            style: const TextStyle(fontSize: 14.5, color: Palette.marino, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _TemporizadorRcp extends StatefulWidget {
  final CronometroRcp cronometro;

  const _TemporizadorRcp({required this.cronometro});

  @override
  State<_TemporizadorRcp> createState() => _TemporizadorRcpState();
}

class _TemporizadorRcpState extends State<_TemporizadorRcp> {
  late int _restante;
  int _compresiones = 0;
  Timer? _timer;
  Timer? _metronomo;
  bool _activo = false;
  bool _pulso = false;

  @override
  void initState() {
    super.initState();
    _restante = widget.cronometro.duracionSegundos;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _metronomo?.cancel();
    super.dispose();
  }

  void _toggle() {
    if (_activo) {
      _detener();
      return;
    }
    if (_restante == 0) {
      _restante = widget.cronometro.duracionSegundos;
      _compresiones = 0;
    }
    final msPorPulso = (60000 / widget.cronometro.ritmoMedio).round();
    setState(() => _activo = true);

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_restante <= 1) {
        HapticFeedback.heavyImpact();
        setState(() {
          _restante = 0;
          _activo = false;
        });
        _detener();
      } else {
        setState(() => _restante--);
      }
    });

    _metronomo = Timer.periodic(Duration(milliseconds: msPorPulso), (_) {
      if (!mounted) return;
      HapticFeedback.lightImpact();
      setState(() {
        _pulso = !_pulso;
        _compresiones++;
      });
    });
  }

  void _detener() {
    _timer?.cancel();
    _metronomo?.cancel();
    if (mounted) setState(() => _activo = false);
  }

  void _reiniciar() {
    _detener();
    setState(() {
      _restante = widget.cronometro.duracionSegundos;
      _compresiones = 0;
    });
  }

  String _formato(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final r = (s % 60).toString().padLeft(2, '0');
    return '$m:$r';
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.cronometro.duracionSegundos;
    final ratio = total > 0 ? (_restante / total).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Palette.marino,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: ratio,
                  strokeWidth: 4.5,
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
                  valueColor: const AlwaysStoppedAnimation<Color>(Palette.celesteIntenso),
                ),
                AnimatedScale(
                  scale: (_activo && _pulso) ? 1.28 : 1.0,
                  duration: const Duration(milliseconds: 140),
                  child: const Icon(Icons.favorite_rounded, color: Palette.coral, size: 23),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _formato(_restante),
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    if (_compresiones > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$_compresiones comp.',
                          style: const TextStyle(color: Palette.celeste, fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  'Metrónomo RCP: ${widget.cronometro.ritmoMin}–${widget.cronometro.ritmoMax} CPM',
                  style: const TextStyle(color: Palette.celeste, fontSize: 11.5),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _reiniciar,
            icon: const Icon(Icons.replay_rounded, color: Palette.celeste),
            tooltip: 'Reiniciar',
          ),
          FilledButton(
            onPressed: _toggle,
            style: FilledButton.styleFrom(
              backgroundColor: _activo ? Palette.rojo : Palette.celeste,
              foregroundColor: _activo ? Colors.white : Palette.marino,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(_activo ? 'Pausar' : 'Iniciar', style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}
