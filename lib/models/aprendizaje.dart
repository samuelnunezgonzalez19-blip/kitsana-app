class Progreso {
  final int racha;
  final int xp;
  final int vidas;
  final int xpHoy;
  final int meta;
  final int leccionesCompletadas;
  final int leccionesTotales;

  const Progreso({
    required this.racha,
    required this.xp,
    required this.vidas,
    required this.xpHoy,
    required this.meta,
    required this.leccionesCompletadas,
    required this.leccionesTotales,
  });

  factory Progreso.fromJson(Map<String, dynamic> j) {
    final metaMap = j['metaDiaria'] is Map<String, dynamic>
        ? j['metaDiaria'] as Map<String, dynamic>
        : null;
    return Progreso(
      racha: (j['racha'] ?? j['rachaDias'] ?? 0 as num).toInt(),
      xp: (j['xp'] ?? j['xpTotal'] ?? 0 as num).toInt(),
      vidas: (j['vidas'] as num? ?? 5).toInt(),
      xpHoy: (metaMap?['xpHoy'] ?? j['xpHoy'] ?? 0 as num).toInt(),
      meta: (metaMap?['meta'] ?? (j['metaDiaria'] is num ? j['metaDiaria'] : 40) as num).toInt(),
      leccionesCompletadas: (j['leccionesCompletadas'] as num? ?? 0).toInt(),
      leccionesTotales: (j['leccionesTotales'] as num? ?? 12).toInt(),
    );
  }
}

class LeccionRuta {
  final String id;
  final String titulo;
  final int duracionMin;
  final int xp;
  final String estado; // 'completada' | 'actual' | 'bloqueada'

  const LeccionRuta({
    required this.id,
    required this.titulo,
    required this.duracionMin,
    required this.xp,
    required this.estado,
  });

  factory LeccionRuta.fromJson(Map<String, dynamic> j) => LeccionRuta(
        id: j['id'].toString(),
        titulo: j['titulo'] as String,
        duracionMin: (j['duracionMin'] as num? ?? 4).toInt(),
        xp: (j['xp'] as num? ?? 20).toInt(),
        estado: (j['estado'] ?? 'bloqueada') as String,
      );
}

class UnidadRuta {
  final String id;
  final String titulo;
  final String? tecnicaId;
  final String estado;
  final int leccionesCompletadas;
  final int leccionesTotales;
  final List<LeccionRuta> lecciones;

  const UnidadRuta({
    required this.id,
    required this.titulo,
    this.tecnicaId,
    required this.estado,
    required this.leccionesCompletadas,
    required this.leccionesTotales,
    required this.lecciones,
  });

  factory UnidadRuta.fromJson(Map<String, dynamic> j) => UnidadRuta(
        id: j['id'].toString(),
        titulo: j['titulo'] as String,
        tecnicaId: j['tecnicaId']?.toString(),
        estado: (j['estado'] ?? 'bloqueada') as String,
        leccionesCompletadas: (j['leccionesCompletadas'] as num? ?? 0).toInt(),
        leccionesTotales: (j['leccionesTotales'] as num? ?? 0).toInt(),
        lecciones: (j['lecciones'] as List<dynamic>? ?? const [])
            .map((e) => LeccionRuta.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class ResultadoLeccion {
  final String leccionTitulo;
  final int xpGanado;
  final int xpTotal;
  final int racha;
  final int xpHoy;
  final int meta;
  final bool metaCumplida;
  final String? siguienteLeccionId;

  const ResultadoLeccion({
    this.leccionTitulo = '',
    required this.xpGanado,
    required this.xpTotal,
    required this.racha,
    required this.xpHoy,
    required this.meta,
    required this.metaCumplida,
    this.siguienteLeccionId,
  });

  factory ResultadoLeccion.fromJson(Map<String, dynamic> j) {
    final metaMap = j['metaDiaria'] is Map<String, dynamic>
        ? j['metaDiaria'] as Map<String, dynamic>
        : null;
    final lecMap = j['leccion'] is Map<String, dynamic>
        ? j['leccion'] as Map<String, dynamic>
        : null;
    return ResultadoLeccion(
      leccionTitulo: (lecMap?['titulo'] ?? '') as String,
      xpGanado: (j['xpGanado'] as num? ?? 20).toInt(),
      xpTotal: (j['xpTotal'] as num? ?? 0).toInt(),
      racha: (j['racha'] as num? ?? 1).toInt(),
      xpHoy: (metaMap?['xpHoy'] ?? 20 as num).toInt(),
      meta: (metaMap?['meta'] ?? 40 as num).toInt(),
      metaCumplida: metaMap?['cumplida'] as bool? ?? false,
      siguienteLeccionId: j['siguienteLeccionId']?.toString(),
    );
  }
}

class FilaRanking {
  final int posicion;
  final String nombre;
  final int xp;
  final bool esUsuario;

  const FilaRanking({
    required this.posicion,
    required this.nombre,
    required this.xp,
    required this.esUsuario,
  });

  factory FilaRanking.fromJson(Map<String, dynamic> j) => FilaRanking(
        posicion: (j['posicion'] as num).toInt(),
        nombre: j['nombre'] as String,
        xp: (j['xp'] ?? j['xpTotal'] ?? 0 as num).toInt(),
        esUsuario: j['esUsuario'] as bool? ?? false,
      );
}

class RankingSemanal {
  final int diasRestantes;
  final int posicionUsuario;
  final List<FilaRanking> filas;

  const RankingSemanal({
    required this.diasRestantes,
    required this.posicionUsuario,
    required this.filas,
  });

  factory RankingSemanal.fromJson(Map<String, dynamic> j) => RankingSemanal(
        diasRestantes: (j['diasRestantes'] as num? ?? 7).toInt(),
        posicionUsuario: (j['posicionUsuario'] as num? ?? 1).toInt(),
        filas: (j['ranking'] as List<dynamic>? ?? const [])
            .map((e) => FilaRanking.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
