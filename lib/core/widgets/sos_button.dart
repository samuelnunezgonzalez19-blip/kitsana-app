import 'package:flutter/material.dart';

import '../palette.dart';
import 'boton_principal.dart';
import 'pulse.dart';

/// Botón SOS que late suavemente para acceso inmediato al 123.
class SosButton extends StatelessWidget {
  const SosButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Pulse(
      scale: 1.025,
      child: BotonPrincipal(
        texto: 'Emergencia · Llamar al 123',
        icono: Icons.call_rounded,
        peligro: true,
        onPressed: () => Navigator.pushNamed(context, '/emergencia'),
      ),
    );
  }
}

/// Banner compacto de acceso rápido a emergencias.
class BannerEmergencia123 extends StatelessWidget {
  final VoidCallback onTap;

  const BannerEmergencia123({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Palette.marino,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Palette.rojo,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(Icons.call_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '¿Emergencia vital? Llama al 123',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                    ),
                    SizedBox(height: 1),
                    Text(
                      'Líneas oficiales y contactos de confianza',
                      style: TextStyle(
                        color: Palette.celeste,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, color: Palette.celeste, size: 15),
            ],
          ),
        ),
      ),
    );
  }
}
