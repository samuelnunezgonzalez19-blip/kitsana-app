class SituacionAdmin {
  final String id;
  final String tipo;
  final String descripcion;
  final List<String> sintomas;
  final String nivelUrgencia; // 'leve' | 'media' | 'alta'
  final String? tecnicaId;
  final String? actualizadaEn;

  const SituacionAdmin({
    required this.id,
    required this.tipo,
    required this.descripcion,
    required this.sintomas,
    required this.nivelUrgencia,
    this.tecnicaId,
    this.actualizadaEn,
  });

  factory SituacionAdmin.fromJson(Map<String, dynamic> j) => SituacionAdmin(
        id: j['id'].toString(),
        tipo: (j['tipo'] ?? '') as String,
        descripcion: (j['descripcion'] ?? '') as String,
        sintomas: (j['sintomas'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        nivelUrgencia: (j['nivelUrgencia'] ?? 'media') as String,
        tecnicaId: j['tecnicaId']?.toString(),
        actualizadaEn: j['actualizadaEn'] as String?,
      );
}

class UsuarioAdmin {
  final String id;
  final String nombre;
  final String correo;
  final String tipo;
  final bool activo;
  final bool conocimientoMedico;

  const UsuarioAdmin({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.tipo,
    required this.activo,
    this.conocimientoMedico = false,
  });

  factory UsuarioAdmin.fromJson(Map<String, dynamic> j) => UsuarioAdmin(
        id: j['id'].toString(),
        nombre: j['nombre'] as String,
        correo: j['correo'] as String,
        tipo: (j['tipo'] ?? 'usuario') as String,
        activo: j['activo'] as bool? ?? true,
        conocimientoMedico: j['conocimientoMedico'] as bool? ?? false,
      );
}
