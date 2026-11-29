import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../../api/kitsana_api.dart';
import '../../core/palette.dart';
import '../../core/session.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/badge_gravedad.dart';
import '../../core/widgets/kit_app_bar.dart';
import '../../models/admin.dart';

class AdminScreen extends StatefulWidget {
  final bool embebida;

  const AdminScreen({super.key, this.embebida = false});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  late Future<List<SituacionAdmin>> _situacionesFuture;
  late Future<List<UsuarioAdmin>> _usuariosFuture;

  static const _tecnicasDisponibles = [
    (id: '', label: 'Sin técnica asociada'),
    (id: 'tec-rcp', label: 'RCP (reanimación cardiopulmonar)'),
    (id: 'tec-atragantamiento', label: 'Atragantamiento'),
    (id: 'tec-hemorragia', label: 'Control de hemorragia'),
    (id: 'tec-quemadura', label: 'Quemaduras'),
    (id: 'tec-herida-leve', label: 'Heridas pequeñas y raspones'),
    (id: 'tec-inmovilizacion', label: 'Sospecha de fractura'),
    (id: 'tec-desmayo', label: 'Desmayo o pérdida de conocimiento'),
  ];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _cargar() {
    _situacionesFuture = KitSanaApi.getSituacionesAdmin();
    _usuariosFuture = KitSanaApi.getUsuariosAdmin();
  }

  Future<void> _abrirFormularioSituacion([SituacionAdmin? existente]) async {
    final tipo = TextEditingController(text: existente?.tipo ?? '');
    final descripcion = TextEditingController(text: existente?.descripcion ?? '');
    final sintomas = TextEditingController(text: existente?.sintomas.join(', ') ?? '');
    String nivelUrgencia = existente?.nivelUrgencia ?? 'media';
    String tecnicaId = existente?.tecnicaId ?? '';

    final guardado = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          title: Text(existente == null ? 'Nueva situación clínica' : 'Editar situación'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: tipo,
                  decoration: const InputDecoration(labelText: 'Tipo / categoría (ej. quemadura)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descripcion,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Descripción de la situación'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: nivelUrgencia,
                  decoration: const InputDecoration(labelText: 'Nivel de urgencia'),
                  items: const [
                    DropdownMenuItem(value: 'alta', child: Text('Alta')),
                    DropdownMenuItem(value: 'media', child: Text('Media')),
                    DropdownMenuItem(value: 'leve', child: Text('Leve')),
                  ],
                  onChanged: (v) => setModal(() => nivelUrgencia = v ?? 'media'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: sintomas,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Síntomas clave (separados por coma)'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _tecnicasDisponibles.any((t) => t.id == tecnicaId) ? tecnicaId : '',
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Técnica vinculada (opcional)'),
                  items: _tecnicasDisponibles
                      .map((t) => DropdownMenuItem(value: t.id, child: Text(t.label, overflow: TextOverflow.ellipsis)))
                      .toList(),
                  onChanged: (v) => setModal(() => tecnicaId = v ?? ''),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () async {
                final body = <String, dynamic>{
                  'tipo': tipo.text.trim(),
                  'descripcion': descripcion.text.trim(),
                  'nivelUrgencia': nivelUrgencia,
                  'sintomas': sintomas.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
                  if (tecnicaId.isNotEmpty) 'tecnicaId': tecnicaId,
                };
                try {
                  if (existente == null) {
                    await KitSanaApi.crearSituacionAdmin(body);
                  } else {
                    await KitSanaApi.actualizarSituacionAdmin(existente.id, body);
                  }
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

    if (guardado == true) setState(_cargar);
  }

  @override
  Widget build(BuildContext context) {
    final body = Column(
      children: [
        TabBar(
          controller: _tabs,
          labelColor: Palette.marino,
          unselectedLabelColor: Palette.gris,
          indicatorColor: Palette.azul,
          tabs: const [
            Tab(text: 'Situaciones clínicas'),
            Tab(text: 'Usuarios'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              Scaffold(
                floatingActionButton: FloatingActionButton.extended(
                  onPressed: () => _abrirFormularioSituacion(),
                  backgroundColor: Palette.marino,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Nueva'),
                ),
                body: AsyncBody<List<SituacionAdmin>>(
                  future: _situacionesFuture,
                  onRetry: () => setState(_cargar),
                  builder: (context, lista) => ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 80),
                    itemCount: lista.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final s = lista[i];
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Palette.borde),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  BadgeGravedad(gravedad: s.nivelUrgencia),
                                  const SizedBox(height: 6),
                                  Text(
                                    s.tipo.toUpperCase(),
                                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Palette.azul),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    s.descripcion,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Palette.marino),
                                  ),
                                  if (s.sintomas.isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      'Síntomas: ${s.sintomas.join(', ')}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12, color: Palette.gris),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, color: Palette.azul),
                              onPressed: () => _abrirFormularioSituacion(s),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: Palette.rojo),
                              onPressed: () async {
                                try {
                                  await KitSanaApi.eliminarSituacionAdmin(s.id);
                                  setState(_cargar);
                                } on ApiException catch (e) {
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.textoCompleto)));
                                }
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              AsyncBody<List<UsuarioAdmin>>(
                future: _usuariosFuture,
                onRetry: () => setState(_cargar),
                builder: (context, usuarios) => ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                  itemCount: usuarios.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final u = usuarios[i];
                    final esPropia = u.id == Session.userId || u.correo == Session.correo;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Palette.borde),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(u.nombre, style: const TextStyle(fontWeight: FontWeight.w700)),
                                Text('${u.correo} · ${u.tipo}', style: const TextStyle(fontSize: 12.5, color: Palette.gris)),
                              ],
                            ),
                          ),
                          Switch(
                            value: u.activo,
                            onChanged: esPropia
                                ? null
                                : (v) async {
                                    try {
                                      await KitSanaApi.toggleUsuarioActivo(u.id, v);
                                      setState(_cargar);
                                    } on ApiException catch (e) {
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.textoCompleto)));
                                    }
                                  },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (widget.embebida) return body;
    return Scaffold(appBar: kitAppBar('Administración'), body: body);
  }
}
