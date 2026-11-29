import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/palette.dart';
import '../../core/widgets/boton_principal.dart';
import '../../models/aprendizaje.dart';

Future<void> mostrarRecompensa(BuildContext context, ResultadoLeccion r) {
  HapticFeedback.heavyImpact();
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => _DialogoRecompensa(resultado: r),
  );
}

class _DialogoRecompensa extends StatefulWidget {
  final ResultadoLeccion resultado;

  const _DialogoRecompensa({required this.resultado});

  @override
  State<_DialogoRecompensa> createState() => _DialogoRecompensaState();
}

class _DialogoRecompensaState extends State<_DialogoRecompensa>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  )..forward();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.resultado;
    final ratio = r.meta > 0 ? (r.xpHoy / r.meta).clamp(0.0, 1.0) : 1.0;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut),
              child: Container(
                width: 78,
                height: 78,
                decoration: const BoxDecoration(
                  color: Palette.marino,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.emoji_events_rounded, color: Palette.dorado, size: 42),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '¡Lección completada!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (r.leccionTitulo.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                r.leccionTitulo,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Palette.gris, fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            ],
            const SizedBox(height: 6),
            TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: r.xpGanado),
              duration: const Duration(milliseconds: 700),
              builder: (_, val, __) => Text(
                '+$val XP ganados',
                style: const TextStyle(color: Palette.azul, fontSize: 22, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Chip(
                  avatar: const Icon(Icons.local_fire_department_rounded, color: Palette.dorado, size: 18),
                  label: Text('Racha: ${r.racha}d', style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 8),
                Chip(
                  avatar: const Icon(Icons.bolt_rounded, color: Palette.azul, size: 18),
                  label: Text('${r.xpTotal} XP', style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  r.metaCumplida ? '¡Meta diaria cumplida!' : 'Meta diaria',
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                Text('${r.xpHoy}/${r.meta} XP', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                backgroundColor: Palette.fondoSecundario,
                valueColor: const AlwaysStoppedAnimation<Color>(Palette.verde),
              ),
            ),
            const SizedBox(height: 20),
            BotonPrincipal(
              texto: 'Continuar',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
