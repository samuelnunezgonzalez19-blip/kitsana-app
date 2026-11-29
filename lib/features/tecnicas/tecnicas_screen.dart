import 'package:flutter/material.dart';

import '../../api/kitsana_api.dart';
import '../../core/palette.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/kit_app_bar.dart';
import '../../models/tecnica.dart';
import 'tecnica_screen.dart';

class TecnicasScreen extends StatefulWidget {
  final String? categoriaInicial;
  final bool embebida;

  const TecnicasScreen({
    super.key,
    this.categoriaInicial,
    this.embebida = false,
  });

  @override
  State<TecnicasScreen> createState() => _TecnicasScreenState();
}

class _TecnicasScreenState extends State<TecnicasScreen> {
  final _busqueda = TextEditingController();
  late String _categoria;
  bool _soloUrgentes = false;
  late Future<List<Tecnica>> _future;

  // Claves exactas aceptadas por el backend (`GET /api/v1/tecnicas?categoria=...`)
  static const List<({String id, String label})> _categorias = [
    (id: '', label: 'Todas'),
    (id: 'cardiovascular', label: 'Cardiovascular'),
    (id: 'respiratorio', label: 'Respiratorio'),
    (id: 'trauma', label: 'Trauma'),
    (id: 'ambiental', label: 'Ambiental'),
    (id: 'otro', label: 'Otros'),
  ];

  @override
  void initState() {
    super.initState();
    _categoria = widget.categoriaInicial ?? '';
    _cargar();
  }

  @override
  void didUpdateWidget(covariant TecnicasScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.categoriaInicial != null && widget.categoriaInicial != oldWidget.categoriaInicial) {
      setState(() {
        _categoria = widget.categoriaInicial!;
        _cargar();
      });
    }
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  void _cargar() {
    _future = KitSanaApi.getTecnicas(
      categoria: _categoria.isEmpty ? null : _categoria,
      q: _busqueda.text.trim().isEmpty ? null : _busqueda.text.trim(),
      soloUrgentes: _soloUrgentes,
    );
  }

  IconData _iconoPorClave(String clave) {
    switch (clave) {
      case 'rcp':
        return Icons.favorite_rounded;
      case 'atragantamiento':
        return Icons.air_rounded;
      case 'hemorragia':
        return Icons.water_drop_rounded;
      case 'quemadura':
        return Icons.local_fire_department_rounded;
      case 'herida':
        return Icons.healing_rounded;
      case 'inmovilizacion':
        return Icons.accessibility_new_rounded;
      case 'desmayo':
        return Icons.hotel_rounded;
      default:
        return Icons.medical_services_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: TextField(
            controller: _busqueda,
            onChanged: (_) => setState(_cargar),
            decoration: InputDecoration(
              hintText: 'Buscar guía (ej. RCP, quemadura, fractura...)',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _busqueda.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _busqueda.clear();
                        setState(_cargar);
                      },
                    ),
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  selected: _soloUrgentes,
                  selectedColor: Palette.rojoSuave,
                  checkmarkColor: Palette.rojo,
                  label: Text(
                    'Urgentes',
                    style: TextStyle(
                      color: _soloUrgentes ? Palette.rojo : Palette.marino,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                  onSelected: (v) => setState(() {
                    _soloUrgentes = v;
                    _cargar();
                  }),
                ),
              ),
              ..._categorias.map((cat) {
                final seleccionada = _categoria == cat.id;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    selected: seleccionada,
                    selectedColor: Palette.marino,
                    label: Text(
                      cat.label,
                      style: TextStyle(
                        color: seleccionada ? Colors.white : Palette.marino,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                    ),
                    onSelected: (_) => setState(() {
                      _categoria = cat.id;
                      _cargar();
                    }),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: AsyncBody<List<Tecnica>>(
            future: _future,
            onRetry: () => setState(_cargar),
            builder: (context, lista) {
              if (lista.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No encontramos guías con ese filtro.',
                      style: TextStyle(color: Palette.gris, fontSize: 15),
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: () async => setState(_cargar),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  itemCount: lista.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final t = lista[index];
                    return Appear(
                      delay: Duration(milliseconds: 35 * index),
                      child: _TarjetaTecnica(
                        tecnica: t,
                        icono: _iconoPorClave(t.ilustracion),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => TecnicaScreen(tecnicaId: t.id)),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );

    if (widget.embebida) return body;
    return Scaffold(appBar: kitAppBar('Guías de primeros auxilios'), body: body);
  }
}

class _TarjetaTecnica extends StatelessWidget {
  final Tecnica tecnica;
  final IconData icono;
  final VoidCallback onTap;

  const _TarjetaTecnica({
    required this.tecnica,
    required this.icono,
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: tecnica.urgente ? Palette.rojo.withValues(alpha: 0.35) : Palette.borde,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: tecnica.urgente ? Palette.rojoSuave : Palette.fondoSecundario,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icono,
                color: tecnica.urgente ? Palette.rojo : Palette.azul,
                size: 25,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '${Tecnica.etiquetaCategoria(tecnica.categoria).toUpperCase()} · ${tecnica.totalPasos} PASOS',
                          style: const TextStyle(
                            color: Palette.azul,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                      if (tecnica.urgente) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Palette.rojoSuave,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'URGENTE',
                            style: TextStyle(color: Palette.rojo, fontSize: 10, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tecnica.nombre,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Palette.marino),
                  ),
                  if (tecnica.advertencia.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      tecnica.advertencia,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, color: Palette.gris, height: 1.35),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded, color: Palette.gris),
          ],
        ),
      ),
    );
  }
}
