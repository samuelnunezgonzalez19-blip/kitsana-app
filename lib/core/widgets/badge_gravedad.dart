import 'package:flutter/material.dart';

import '../palette.dart';

/// Etiqueta semántica de gravedad ('alta', 'media', 'leve', null).
class BadgeGravedad extends StatelessWidget {
  final String? gravedad;

  const BadgeGravedad({super.key, required this.gravedad});

  @override
  Widget build(BuildContext context) {
    late Color bg;
    late Color fg;
    late String texto;
    late IconData icono;

    switch (gravedad) {
      case 'alta':
        bg = Palette.rojoSuave;
        fg = Palette.rojo;
        texto = 'GRAVEDAD ALTA · EMERGENCIA';
        icono = Icons.warning_rounded;
        break;
      case 'media':
        bg = Palette.naranjaSuave;
        fg = Palette.naranja;
        texto = 'GRAVEDAD MEDIA · VALORACIÓN';
        icono = Icons.error_outline_rounded;
        break;
      case 'leve':
        bg = Palette.verdeSuave;
        fg = Palette.verde;
        texto = 'GRAVEDAD LEVE · CUIDADO BÁSICO';
        icono = Icons.check_circle_outline_rounded;
        break;
      default:
        bg = Palette.fondoSecundario;
        fg = Palette.marino;
        texto = 'SIN COINCIDENCIA EXACTA';
        icono = Icons.help_outline_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 15, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              texto,
              style: TextStyle(
                color: fg,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
