import 'numero_emergencia.dart';

class Diagnostico {
  final String? reporteId;
  final String? gravedad; // 'alta' | 'media' | 'leve' | null
  final String? situacionDetectada;
  final String recomendacion;
  final bool requiereEmergencia;
  final String? tecnicaId;
  final String? tecnicaNombre;
  final List<String> pasosInmediatos;
  final List<String> sugerencias;
  final List<NumeroEmergencia> numerosEmergencia;
  final String aviso;

  const Diagnostico({
    this.reporteId,
    required this.gravedad,
    this.situacionDetectada,
    required this.recomendacion,
    required this.requiereEmergencia,
    this.tecnicaId,
    this.tecnicaNombre,
    this.pasosInmediatos = const [],
    this.sugerencias = const [],
    this.numerosEmergencia = const [],
    required this.aviso,
  });

  factory Diagnostico.fromJson(Map<String, dynamic> j) {
    final d = (j['diagnostico'] is Map<String, dynamic>)
        ? j['diagnostico'] as Map<String, dynamic>
        : j;
    return Diagnostico(
      reporteId: j['id']?.toString(),
      gravedad: d['gravedad'] as String?,
      situacionDetectada: d['situacionDetectada'] as String?,
      recomendacion: (d['recomendacion'] ?? 'Consulta a un profesional de la salud.') as String,
      requiereEmergencia: d['requiereEmergencia'] as bool? ?? false,
      tecnicaId: d['tecnicaId']?.toString(),
      tecnicaNombre: d['tecnicaNombre'] as String?,
      pasosInmediatos: (d['pasosInmediatos'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      sugerencias: (d['sugerencias'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      numerosEmergencia: (d['numerosEmergencia'] as List<dynamic>? ?? const [])
          .map((e) => NumeroEmergencia.fromJson(e as Map<String, dynamic>))
          .toList(),
      aviso: (d['aviso'] ?? 'Esta orientación no reemplaza la atención médica profesional.') as String,
    );
  }
}
