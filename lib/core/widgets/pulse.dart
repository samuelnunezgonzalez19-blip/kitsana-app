import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Latido continuo suave para llamadas a la acción críticas y lecciones activas.
class Pulse extends StatefulWidget {
  final Widget child;
  final double scale;
  final Duration duration;

  const Pulse({
    super.key,
    required this.child,
    this.scale = 1.05,
    this.duration = const Duration(milliseconds: 1150),
  });

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: widget.duration)..repeat(reverse: true);
  late final Animation<double> _scale =
      Tween<double>(begin: 1.0, end: widget.scale).chain(CurveTween(curve: Curves.easeInOut)).animate(_controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(scale: _scale, child: widget.child);
}

/// Ondas radar concéntricas que se expanden alrededor del botón de emergencia.
class RippleRings extends StatefulWidget {
  final Widget child;
  final double size;

  const RippleRings({
    super.key,
    required this.child,
    this.size = 240,
  });

  @override
  State<RippleRings> createState() => _RippleRingsState();
}

class _RippleRingsState extends State<RippleRings> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: CustomPaint(painter: _RingsPainter(_controller))),
          widget.child,
        ],
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  final Animation<double> t;

  _RingsPainter(this.t) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final minR = size.width * 0.30;
    final maxR = size.width * 0.50;
    for (var i = 0; i < 3; i++) {
      final phase = (t.value + i / 3) % 1.0;
      final radius = minR + (maxR - minR) * phase;
      final alpha = math.max(0.0, 0.50 * (1.0 - phase));
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = Color.fromRGBO(56, 189, 248, alpha);
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RingsPainter oldDelegate) => false;
}
