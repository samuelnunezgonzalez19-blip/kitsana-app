import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../../api/kitsana_api.dart';
import '../../core/llamar.dart';
import '../../core/palette.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/badge_gravedad.dart';
import '../../core/widgets/boton_principal.dart';
import '../../core/widgets/kit_app_bar.dart';
import '../../models/diagnostico.dart';
import '../tecnicas/tecnica_screen.dart';
import '../tecnicas/tecnicas_screen.dart';

class BuscarScreen extends StatefulWidget {
  final bool embebida;

  const BuscarScreen({super.key, this.embebida = false});

  @override
  State<BuscarScreen> createState() => _BuscarScreenState();
}

class _BuscarScreenState extends State<BuscarScreen> {
  final _descripcion = TextEditingController();
  String _grupoEdad = 'adulto';
  bool _evaluando = false;
  String? _error;
  Diagnostico? _resultado;

  static const _ejemplosRapidos = [
    'No respira y no responde',
    'Se atragantó comiendo y no puede hablar',
    'Sangrado abundante que no se detiene',
    'Quemadura con agua caliente en el brazo',
    'Se desmayó hace un momento',
    'Sospecha de fractura en el brazo',
  ];

  @override
  void dispose() {
    _descripcion.dispose();
    super.dispose();
  }

  Future<void> _evaluar({String? tipo}) async {
    final escrito = _descripcion.text.trim();
    final texto = escrito.length >= 3 ? escrito : (tipo ?? escrito);
    if (texto.length < 3) {
      setState(() => _error = 'Describe brevemente lo que ocurre (mínimo 3 caracteres).');
      return;
    }
    setState(() {
      _evaluando = true;
      _error = null;
    });
    try {
      final diag = await KitSanaApi.evaluarSintomas(
        descripcion: texto,
        edad: _grupoEdad,
        tipo: tipo,
      );
      if (!mounted) return;
      setState(() => _resultado = diag);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.textoCompleto);
    } finally {
      if (mounted) setState(() => _evaluando = false);
    }
  }

  void _abrirGuiaRelacionada(Diagnostico diag) {
    if (diag.tecnicaId != null && diag.tecnicaId!.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TecnicaScreen(
            tecnicaId: diag.tecnicaId!,
            grupoEdadInicial: _grupoEdad,
          ),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TecnicasScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final body = ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Appear(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Palette.borde),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '¿Qué está pasando?',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Describe los síntomas o selecciona un ejemplo rápido para evaluar la gravedad y ver los pasos inmediatos.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _descripcion,
                  maxLines: 3,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    hintText: 'Ej: Mi papá no respira y no responde...',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _ejemplosRapidos.map((ej) {
                    return ActionChip(
                      label: Text(ej, style: const TextStyle(fontSize: 12)),
                      backgroundColor: Palette.fondo,
                      onPressed: () {
                        setState(() => _descripcion.text = ej);
                        _evaluar();
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Grupo de edad de la persona',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Palette.marino),
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'adulto', label: Text('Adulto'), icon: Icon(Icons.person_rounded)),
                    ButtonSegment(value: 'nino', label: Text('Niño'), icon: Icon(Icons.child_care_rounded)),
                    ButtonSegment(value: 'bebe', label: Text('Bebé'), icon: Icon(Icons.crib_rounded)),
                  ],
                  selected: {_grupoEdad},
                  onSelectionChanged: (s) => setState(() => _grupoEdad = s.first),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: const TextStyle(color: Palette.rojo, fontSize: 13, fontWeight: FontWeight.w600)),
                ],
                const SizedBox(height: 16),
                BotonPrincipal(
                  texto: 'Evaluar situación',
                  icono: Icons.search_rounded,
                  cargando: _evaluando,
                  onPressed: () => _evaluar(),
                ),
              ],
            ),
          ),
        ),
        if (_resultado != null) ...[
          const SizedBox(height: 18),
          Appear(
            key: ValueKey('${_resultado!.reporteId}-${_resultado!.gravedad}'),
            child: _TarjetaResultado(
              diagnostico: _resultado!,
              onVerGuia: () => _abrirGuiaRelacionada(_resultado!),
              onSugerencia: (tipo) => _evaluar(tipo: tipo),
            ),
          ),
        ],
      ],
    );

    if (widget.embebida) return body;
    return Scaffold(appBar: kitAppBar('Evaluar síntomas'), body: body);
  }
}

class _TarjetaResultado extends StatelessWidget {
  final Diagnostico diagnostico;
  final VoidCallback onVerGuia;
  final void Function(String tipo) onSugerencia;

  const _TarjetaResultado({
    required this.diagnostico,
    required this.onVerGuia,
    required this.onSugerencia,
  });

  @override
  Widget build(BuildContext context) {
    final esAlta = diagnostico.gravedad == 'alta';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: esAlta ? Palette.rojo.withValues(alpha: 0.55) : Palette.borde,
          width: esAlta ? 1.8 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: BadgeGravedad(gravedad: diagnostico.gravedad),
          ),
          if (diagnostico.situacionDetectada != null && diagnostico.situacionDetectada!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              diagnostico.situacionDetectada!,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
          const SizedBox(height: 8),
          Text(
            diagnostico.recomendacion,
            style: TextStyle(
              color: esAlta ? Palette.rojo : Palette.marino,
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              height: 1.42,
            ),
          ),
          if (diagnostico.pasosInmediatos.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Qué hacer ahora mismo',
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Palette.marino),
            ),
            const SizedBox(height: 10),
            ...diagnostico.pasosInmediatos.asMap().entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: Palette.marino,
                      foregroundColor: Colors.white,
                      child: Text(
                        '${entry.key + 1}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        entry.value,
                        style: const TextStyle(fontSize: 14, height: 1.4, color: Palette.marino),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          if (diagnostico.sugerencias.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              '¿Se parece a alguna de estas categorías?',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Palette.marino),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: diagnostico.sugerencias.map((s) {
                return ActionChip(
                  label: Text(s, style: const TextStyle(fontWeight: FontWeight.w600)),
                  backgroundColor: Palette.fondoSecundario,
                  onPressed: () => onSugerencia(s),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 14),
          if (diagnostico.numerosEmergencia.isNotEmpty) ...[
            BotonPrincipal(
              texto: 'Llamar línea de emergencia (${diagnostico.numerosEmergencia.first.numero})',
              icono: Icons.call_rounded,
              peligro: esAlta || diagnostico.requiereEmergencia,
              onPressed: () => llamar(context, diagnostico.numerosEmergencia.first.numero),
            ),
            const SizedBox(height: 10),
          ],
          OutlinedButton.icon(
            onPressed: onVerGuia,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              side: const BorderSide(color: Palette.azul, width: 1.4),
              foregroundColor: Palette.azul,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.menu_book_rounded),
            label: Text(
              diagnostico.tecnicaNombre != null
                  ? 'Abrir guía: ${diagnostico.tecnicaNombre}'
                  : 'Explorar guías de primeros auxilios',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            diagnostico.aviso,
            style: const TextStyle(fontSize: 12, color: Palette.gris, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}
