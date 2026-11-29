import 'package:flutter/material.dart';

import '../palette.dart';

/// Botón principal de KitSana con micro-interacción táctil y variantes semánticas.
class BotonPrincipal extends StatefulWidget {
  final String texto;
  final VoidCallback? onPressed;
  final bool oscuro;
  final bool secundario;
  final bool peligro;
  final bool cargando;
  final IconData? icono;

  const BotonPrincipal({
    super.key,
    required this.texto,
    required this.onPressed,
    this.oscuro = false,
    this.secundario = false,
    this.peligro = false,
    this.cargando = false,
    this.icono,
  });

  @override
  State<BotonPrincipal> createState() => _BotonPrincipalState();
}

class _BotonPrincipalState extends State<BotonPrincipal> {
  bool _presionado = false;

  @override
  Widget build(BuildContext context) {
    // Primario: celeste + texto marino (mockup). Oscuro: marino. Secundario: blanco con borde.
    final Color fondo = widget.peligro
        ? Palette.rojo
        : widget.oscuro
            ? Palette.marino
            : widget.secundario
                ? Colors.white
                : Palette.celeste;
    final Color textoColor = (widget.peligro || widget.oscuro) ? Colors.white : Palette.marino;
    final habilitado = widget.onPressed != null && !widget.cargando;

    return GestureDetector(
      onTapDown: habilitado ? (_) => setState(() => _presionado = true) : null,
      onTapUp: habilitado ? (_) => setState(() => _presionado = false) : null,
      onTapCancel: habilitado ? () => setState(() => _presionado = false) : null,
      child: AnimatedScale(
        scale: _presionado ? 0.975 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: FilledButton(
          onPressed: habilitado ? widget.onPressed : null,
          style: FilledButton.styleFrom(
            backgroundColor: fondo,
            foregroundColor: textoColor,
            disabledBackgroundColor: Palette.grisClaro,
            disabledForegroundColor: Palette.gris,
            minimumSize: const Size.fromHeight(52),
            elevation: 0,
            side: widget.secundario ? const BorderSide(color: Palette.marino, width: 1.4) : null,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radios.m)),
          ),
          child: widget.cargando
              ? SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.6, color: textoColor),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icono != null) ...[
                      Icon(widget.icono, size: 20),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        widget.texto,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
