class PasoTecnica {
  final int orden;
  final String titulo;
  final String instruccion;
  final List<String>? soloEdad;

  const PasoTecnica({
    required this.orden,
    required this.titulo,
    required this.instruccion,
    this.soloEdad,
  });

  factory PasoTecnica.fromJson(Map<String, dynamic> j) => PasoTecnica(
        orden: (j['orden'] as num).toInt(),
        titulo: j['titulo'] as String,
        instruccion: (j['instruccion'] ?? j['descripcion'] ?? '') as String,
        soloEdad: (j['soloEdad'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      );
}

class CronometroRcp {
  final int duracionSegundos;
  final int ritmoMin;
  final int ritmoMax;

  const CronometroRcp({
    required this.duracionSegundos,
    required this.ritmoMin,
    required this.ritmoMax,
  });

  int get ritmoMedio => ((ritmoMin + ritmoMax) / 2).round();

  factory CronometroRcp.fromJson(Map<String, dynamic> j) => CronometroRcp(
        duracionSegundos: (j['duracionSegundos'] as num? ?? 120).toInt(),
        ritmoMin: (j['ritmoMin'] as num? ?? 100).toInt(),
        ritmoMax: (j['ritmoMax'] as num? ?? 120).toInt(),
      );
}

class Tecnica {
  final String id;
  final String nombre;
  final String categoria;
  final bool urgente;
  final String advertencia;
  final String ilustracion;
  final List<String> aplicaA;
  final int totalPasos;
  final List<PasoTecnica> pasos;
  final CronometroRcp? cronometro;
  final String? edad;

  const Tecnica({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.urgente,
    required this.advertencia,
    required this.ilustracion,
    required this.aplicaA,
    required this.totalPasos,
    this.pasos = const [],
    this.cronometro,
    this.edad,
  });

  factory Tecnica.fromJson(Map<String, dynamic> j) {
    final pasosList = (j['pasos'] as List<dynamic>? ?? [])
        .map((e) => PasoTecnica.fromJson(e as Map<String, dynamic>))
        .toList();
    final crono = j['cronometro'];
    return Tecnica(
      id: j['id'].toString(),
      nombre: (j['nombre'] ?? j['titulo'] ?? '') as String,
      categoria: (j['categoria'] ?? 'otro') as String,
      urgente: (j['urgente'] ?? j['esUrgente'] ?? false) as bool,
      advertencia: (j['advertencia'] ?? j['resumen'] ?? '') as String,
      ilustracion: (j['ilustracion'] ?? j['icono'] ?? 'cruz') as String,
      aplicaA: (j['aplicaA'] as List<dynamic>? ?? const ['adulto', 'nino', 'bebe'])
          .map((e) => e.toString())
          .toList(),
      totalPasos: (j['totalPasos'] as num?)?.toInt() ??
          pasosList.map((p) => p.orden).toSet().length,
      pasos: pasosList,
      cronometro: crono is Map<String, dynamic> ? CronometroRcp.fromJson(crono) : null,
      edad: j['edad'] as String?,
    );
  }

  List<PasoTecnica> pasosPara(String grupoEdad) {
    final filtrados = pasos
        .where((p) => p.soloEdad == null || p.soloEdad!.isEmpty || p.soloEdad!.contains(grupoEdad))
        .toList();
    filtrados.sort((a, b) => a.orden.compareTo(b.orden));
    return filtrados;
  }

  static String etiquetaCategoria(String categoria) {
    switch (categoria) {
      case 'cardiovascular':
        return 'Cardiovascular';
      case 'respiratorio':
        return 'Respiratorio';
      case 'trauma':
        return 'Trauma';
      case 'ambiental':
        return 'Ambiental';
      case 'otro':
        return 'Otros';
      default:
        return categoria;
    }
  }
}
