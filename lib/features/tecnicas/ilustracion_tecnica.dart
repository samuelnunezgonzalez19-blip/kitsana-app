import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/palette.dart';

/// Ilustración vectorial animada para las 7 claves del backend:
/// `rcp`, `atragantamiento`, `hemorragia`, `quemadura`, `herida`, `inmovilizacion`, `desmayo`.
class IlustracionTecnica extends StatefulWidget {
  final String clave;
  final double height;

  const IlustracionTecnica({
    super.key,
    required this.clave,
    this.height = 192,
  });

  @override
  State<IlustracionTecnica> createState() => _IlustracionTecnicaState();
}

class _IlustracionTecnicaState extends State<IlustracionTecnica>
    with SingleTickerProviderStateMixin {
  Duration get _duracion =>
      Duration(milliseconds: widget.clave == 'rcp' ? 545 : 2800);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duracion,
  )..repeat();

  @override
  void didUpdateWidget(covariant IlustracionTecnica oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clave != widget.clave) {
      _controller.duration = _duracion;
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _etiqueta {
    switch (widget.clave) {
      case 'rcp':
        return 'Ritmo objetivo: 100 – 120 compresiones/min';
      case 'atragantamiento':
        return '5 golpes en espalda + 5 compresiones';
      case 'hemorragia':
        return 'Presión directa firme con paño limpio';
      case 'quemadura':
        return 'Enfriar con agua fresca corriente 10 – 20 min';
      case 'herida':
        return 'Lavar con agua y jabón y cubrir con gasa';
      case 'inmovilizacion':
        return 'Inmovilizar sin intentar alinear el hueso';
      case 'desmayo':
        return 'Acostar boca arriba y elevar piernas';
      default:
        return 'Sigue cada paso con calma y verifica seguridad';
    }
  }

  CustomPainter _escena() {
    switch (widget.clave) {
      case 'rcp':
        return _RcpEscena(_controller);
      case 'atragantamiento':
        return _AtragantamientoEscena(_controller);
      case 'hemorragia':
        return _HemorragiaEscena(_controller);
      case 'quemadura':
        return _QuemaduraEscena(_controller);
      case 'herida':
        return _HeridaEscena(_controller);
      case 'inmovilizacion':
        return _InmovilizacionEscena(_controller);
      case 'desmayo':
        return _DesmayoEscena(_controller);
      default:
        return _CruzEscena(_controller);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Palette.marino, Palette.marinoClaro],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 34),
              child: CustomPaint(painter: _escena()),
            ),
          ),
          Positioned(
            left: 14,
            right: 14,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                _etiqueta,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Palette.celeste,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const Color _piel = Color(0xFFF3CBA5);
const Color _suelo = Color(0xFF335B82);
const Color _agua = Palette.celesteIntenso;
const Color _carton = Color(0xFFD4A373);

Paint _relleno(Color c) => Paint()..color = c;

Paint _trazo(Color c, double ancho) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = StrokeCap.round;

void _caja(Canvas canvas, Rect r, double radio, Paint p) {
  canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(radio)), p);
}

double _acotar(double v) => v < 0 ? 0.0 : (v > 1 ? 1.0 : v);

void _flecha(Canvas canvas, Offset a, Offset b, Color color) {
  canvas.drawLine(a, b, _trazo(color, 3.5));
  final angulo = math.atan2(b.dy - a.dy, b.dx - a.dx);
  const largo = 8.0;
  final p = Path()
    ..moveTo(b.dx, b.dy)
    ..lineTo(b.dx - largo * math.cos(angulo - 0.5), b.dy - largo * math.sin(angulo - 0.5))
    ..lineTo(b.dx - largo * math.cos(angulo + 0.5), b.dy - largo * math.sin(angulo + 0.5))
    ..close();
  canvas.drawPath(p, _relleno(color));
}

abstract class _Escena extends CustomPainter {
  final Animation<double> t;
  _Escena(this.t) : super(repaint: t);

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RcpEscena extends _Escena {
  _RcpEscena(super.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final d = math.sin(t.value * math.pi);
    final suelo = h * 0.84;
    final yCuerpo = suelo - 28;
    final hundido = 7.5 * d;
    final xPecho = w * 0.45;

    _caja(canvas, Rect.fromLTWH(w * 0.06, suelo, w * 0.88, 5), 3, _relleno(_suelo));
    _caja(canvas, Rect.fromLTRB(w * 0.60, yCuerpo + 8, w * 0.90, suelo), 11, _relleno(Palette.celeste.withValues(alpha: 0.35)));
    _caja(canvas, Rect.fromLTRB(w * 0.28, yCuerpo + hundido, w * 0.62, suelo), 13, _relleno(Palette.celeste));
    canvas.drawCircle(Offset(w * 0.20, yCuerpo + 15), 15, _relleno(_piel));

    final yHombro = h * 0.15 + hundido;
    final yMano = yCuerpo - 7 + hundido;
    _caja(canvas, Rect.fromCenter(center: Offset(xPecho, yHombro), width: 78, height: 20), 10, _relleno(Colors.white.withValues(alpha: 0.25)));
    canvas.drawLine(Offset(xPecho, yHombro), Offset(xPecho, yMano), _trazo(_piel, 11));
    _caja(canvas, Rect.fromCenter(center: Offset(xPecho, yMano), width: 28, height: 11), 5, _relleno(_piel));

    _flecha(canvas, Offset(w * 0.74, h * 0.18), Offset(w * 0.74, h * 0.18 + 18 + 12 * d), Palette.coral);
    final pulso = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = Color.fromRGBO(248, 113, 113, 1.0 - t.value);
    canvas.drawCircle(Offset(xPecho, yCuerpo + 18), 8 + 22 * t.value, pulso);
  }
}

class _AtragantamientoEscena extends _Escena {
  _AtragantamientoEscena(super.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final v = t.value;
    final d = v < 0.4 ? math.sin(math.pi * (v / 0.4)) : 0.0;

    canvas.drawCircle(Offset(cx, h * 0.20), 17, _relleno(_piel));
    _caja(canvas, Rect.fromLTRB(cx - 32, h * 0.34, cx + 32, h * 0.82), 16, _relleno(Palette.celeste));
    _caja(canvas, Rect.fromLTRB(cx - 24, h * 0.80, cx - 4, h * 0.96), 7, _relleno(Colors.white.withValues(alpha: 0.3)));
    _caja(canvas, Rect.fromLTRB(cx + 4, h * 0.80, cx + 24, h * 0.96), 7, _relleno(Colors.white.withValues(alpha: 0.3)));

    final punio = Offset(cx, h * 0.62 - 11 * d);
    final izq = Path()
      ..moveTo(cx - 56, h * 0.40)
      ..quadraticBezierTo(cx - 46, h * 0.64, punio.dx - 5, punio.dy);
    final der = Path()
      ..moveTo(cx + 56, h * 0.40)
      ..quadraticBezierTo(cx + 46, h * 0.64, punio.dx + 5, punio.dy);
    canvas.drawPath(izq, _trazo(Colors.white, 10));
    canvas.drawPath(der, _trazo(Colors.white, 10));
    canvas.drawCircle(punio, 10, _relleno(_piel));
    if (d > 0.15) {
      _flecha(canvas, Offset(cx + 44, h * 0.74), Offset(cx + 44, h * 0.56), Palette.coral);
    }

    if (v < 0.85) {
      final p = _acotar((v - 0.25) / 0.45);
      final obj = Offset(cx + 6 + 66 * p, h * 0.24 - 22 * p);
      final alfa = v > 0.55 ? _acotar(1 - (v - 0.55) / 0.3) : 1.0;
      canvas.drawCircle(obj, 5.5, _relleno(Color.fromRGBO(248, 113, 113, alfa)));
    }
  }
}

class _HemorragiaEscena extends _Escena {
  _HemorragiaEscena(super.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final presion = 0.5 + 0.5 * math.sin(2 * math.pi * t.value);

    _caja(canvas, Rect.fromLTRB(w * 0.12, h * 0.58, w * 0.88, h * 0.78), 16, _relleno(_piel));
    _caja(canvas, Rect.fromCenter(center: Offset(cx, h * 0.64), width: 24, height: 6), 3, _relleno(Palette.rojo));
    _caja(canvas, Rect.fromCenter(center: Offset(cx, h * 0.59), width: 60, height: 26), 6, _relleno(Colors.white));

    final yMano = h * 0.35 + 7 * presion;
    canvas.drawLine(Offset(cx + 6, yMano - 8), Offset(w * 0.70, 0), _trazo(_piel, 14));
    _caja(canvas, Rect.fromCenter(center: Offset(cx, yMano), width: 44, height: 20), 9, _relleno(_piel));

    final anillo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = Color.fromRGBO(248, 113, 113, 1.0 - t.value);
    canvas.drawCircle(Offset(cx, h * 0.59), 18 + 24 * t.value, anillo);
  }
}

class _QuemaduraEscena extends _Escena {
  _QuemaduraEscena(super.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final xAgua = w * 0.44;

    _caja(canvas, Rect.fromLTWH(w * 0.22, h * 0.08, w * 0.30, h * 0.09), 5, _relleno(Palette.celeste));
    _caja(canvas, Rect.fromLTWH(xAgua - 7, h * 0.16, 14, h * 0.06), 3, _relleno(Palette.celeste));
    canvas.drawLine(Offset(xAgua, h * 0.22), Offset(xAgua, h * 0.64), _trazo(_agua, 4.5));

    for (var i = 0; i < 6; i++) {
      final fase = (t.value + i / 6) % 1.0;
      final y = h * 0.24 + h * 0.38 * fase;
      final alfa = 1.0 - fase * 0.8;
      canvas.drawCircle(Offset(xAgua + (i.isEven ? 8 : -8), y), 3.2, _relleno(Color.fromRGBO(56, 189, 248, alfa)));
    }

    _caja(canvas, Rect.fromLTRB(w * 0.22, h * 0.68, w * 0.70, h * 0.86), 14, _relleno(_piel));
    canvas.drawCircle(Offset(xAgua, h * 0.76), 12, _relleno(Palette.coral));

    final ondas = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = Color.fromRGBO(56, 189, 248, 1.0 - t.value);
    canvas.drawCircle(Offset(xAgua, h * 0.72), 10 + 20 * t.value, ondas);

    canvas.drawArc(
      Rect.fromCircle(center: Offset(w * 0.84, h * 0.32), radius: 20),
      -math.pi / 2,
      2 * math.pi * t.value,
      false,
      _trazo(Palette.celesteIntenso, 4.5),
    );
    canvas.drawCircle(Offset(w * 0.84, h * 0.32), 20, _trazo(Colors.white.withValues(alpha: 0.25), 2));
  }
}

class _HeridaEscena extends _Escena {
  _HeridaEscena(super.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.56;
    final v = t.value;

    _caja(canvas, Rect.fromLTRB(w * 0.12, h * 0.40, w * 0.88, h * 0.72), 20, _relleno(_piel));
    canvas.drawLine(Offset(cx - 14, cy - 3), Offset(cx + 14, cy + 3), _trazo(Palette.rojo, 4));

    if (v < 0.35) {
      for (var i = 0; i < 3; i++) {
        final fase = (v / 0.35 + i / 3) % 1.0;
        canvas.drawCircle(Offset(cx - 18 + i * 18.0, h * 0.14 + h * 0.26 * fase), 3.5, _relleno(_agua));
      }
    }
    final p = Curves.easeOutBack.transform(_acotar((v - 0.38) / 0.30));
    final desvanecer = v > 0.92 ? _acotar(1 - (v - 0.92) / 0.08) : 1.0;
    if (v > 0.38 && p > 0) {
      canvas.save();
      canvas.translate(cx, cy);
      canvas.scale(p);
      _caja(canvas, Rect.fromCenter(center: Offset.zero, width: 54, height: 38), 6, _relleno(Color.fromRGBO(255, 255, 255, desvanecer)));
      canvas.drawLine(const Offset(-30, -13), const Offset(30, -13), _trazo(Color.fromRGBO(56, 189, 248, desvanecer), 4));
      canvas.drawLine(const Offset(-30, 13), const Offset(30, 13), _trazo(Color.fromRGBO(56, 189, 248, desvanecer), 4));
      canvas.restore();
    }
  }
}

class _InmovilizacionEscena extends _Escena {
  _InmovilizacionEscena(super.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final v = t.value;

    _caja(canvas, Rect.fromLTRB(w * 0.12, h * 0.42, w * 0.78, h * 0.62), 18, _relleno(_piel));
    canvas.drawCircle(Offset(w * 0.84, h * 0.52), 18, _relleno(_piel));
    final aparece = _acotar(v / 0.15);
    _caja(
      canvas,
      Rect.fromLTRB(w * 0.14, h * 0.61, w * (0.14 + 0.66 * aparece), h * 0.70),
      4,
      _relleno(_carton),
    );
    for (var i = 0; i < 3; i++) {
      final inicio = 0.20 + 0.18 * i;
      final p = _acotar((v - inicio) / 0.12);
      if (p <= 0) continue;
      final x = w * (0.24 + 0.20 * i);
      final alto = (h * 0.36) * p;
      _caja(canvas, Rect.fromLTWH(x, h * 0.52 - alto / 2, 15, alto), 4, _relleno(Palette.celeste));
    }
    final pulso = 0.5 + 0.5 * math.sin(2 * math.pi * v * 2);
    canvas.drawCircle(Offset(w * 0.50, h * 0.20), 11 + 2 * pulso, _trazo(Palette.coral, 2.8));
    canvas.drawLine(Offset(w * 0.50 - 7, h * 0.20 + 7), Offset(w * 0.50 + 7, h * 0.20 - 7), _trazo(Palette.coral, 2.8));
  }
}

class _DesmayoEscena extends _Escena {
  _DesmayoEscena(super.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final v = t.value;
    final suelo = h * 0.84;
    final yCuerpo = suelo - 26;

    double subida;
    if (v < 0.35) {
      subida = Curves.easeInOut.transform(v / 0.35);
    } else if (v < 0.80) {
      subida = 1.0;
    } else {
      subida = 1.0 - Curves.easeInOut.transform((v - 0.80) / 0.20);
    }
    final angulo = -0.60 * subida;

    _caja(canvas, Rect.fromLTWH(w * 0.06, suelo, w * 0.88, 5), 3, _relleno(_suelo));
    canvas.drawCircle(Offset(w * 0.18, yCuerpo + 13), 15, _relleno(_piel));
    _caja(canvas, Rect.fromLTRB(w * 0.26, yCuerpo, w * 0.58, suelo), 13, _relleno(Palette.celeste));

    final cadera = Offset(w * 0.56, yCuerpo + 13);
    canvas.save();
    canvas.translate(cadera.dx, cadera.dy);
    canvas.rotate(angulo);
    _caja(canvas, Rect.fromLTWH(0, -11, w * 0.32, 22), 11, _relleno(Colors.white.withValues(alpha: 0.4)));
    canvas.restore();

    if (subida > 0.2) {
      _flecha(canvas, Offset(w * 0.86, h * 0.62), Offset(w * 0.86, h * 0.32), Palette.celesteIntenso);
    }
  }
}

class _CruzEscena extends _Escena {
  _CruzEscena(super.t);

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.height / 2);
    final escala = 1.0 + 0.08 * math.sin(2 * math.pi * t.value);
    canvas.save();
    canvas.translate(centro.dx, centro.dy);
    canvas.scale(escala);
    _caja(canvas, Rect.fromCenter(center: Offset.zero, width: 22, height: 68), 7, _relleno(Palette.celeste));
    _caja(canvas, Rect.fromCenter(center: Offset.zero, width: 68, height: 22), 7, _relleno(Palette.celeste));
    canvas.restore();
  }
}
