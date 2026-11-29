import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Abre el marcador telefónico con el número y copia el número al portapapeles.
Future<void> llamar(BuildContext context, String numero) async {
  HapticFeedback.heavyImpact();
  await Clipboard.setData(ClipboardData(text: numero));
  if (!context.mounted) return;

  final messenger = ScaffoldMessenger.of(context);
  final aviso = SnackBar(
    content: Text('Número $numero copiado. Si estás en PC, márcalo desde tu teléfono.'),
    behavior: SnackBarBehavior.floating,
  );
  try {
    final ok = await launchUrl(Uri(scheme: 'tel', path: numero));
    if (!ok) messenger.showSnackBar(aviso);
  } catch (_) {
    messenger.showSnackBar(aviso);
  }
}
