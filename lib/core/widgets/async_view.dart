import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../palette.dart';
import 'boton_principal.dart';

/// Contenedor estándar para vistas asíncronas con carga, error y reintento.
class AsyncBody<T> extends StatelessWidget {
  final Future<T> future;
  final Widget Function(BuildContext context, T data) builder;
  final VoidCallback onRetry;

  const AsyncBody({
    super.key,
    required this.future,
    required this.builder,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return ErrorView(error: snapshot.error, onRetry: onRetry);
        }
        return builder(context, snapshot.data as T);
      },
    );
  }
}

class ErrorView extends StatelessWidget {
  final Object? error;
  final VoidCallback onRetry;

  const ErrorView({super.key, required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final mensaje = error is ApiException ? (error as ApiException).textoCompleto : 'Ocurrió un error inesperado.';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Palette.borde),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(color: Palette.fondoSecundario, shape: BoxShape.circle),
                child: const Icon(Icons.cloud_off_rounded, size: 36, color: Palette.azul),
              ),
              const SizedBox(height: 14),
              Text(
                mensaje,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Palette.marino, fontSize: 15, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: 210,
                child: BotonPrincipal(texto: 'Reintentar', icono: Icons.refresh_rounded, onPressed: onRetry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
