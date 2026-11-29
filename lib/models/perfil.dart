class ContactoEmergencia {
  final String id;
  final String nombre;
  final String telefono;
  final String? relacion;

  const ContactoEmergencia({
    required this.id,
    required this.nombre,
    required this.telefono,
    this.relacion,
  });

  factory ContactoEmergencia.fromJson(Map<String, dynamic> j) => ContactoEmergencia(
        id: j['id'].toString(),
        nombre: j['nombre'] as String,
        telefono: j['telefono'] as String,
        relacion: j['relacion'] as String?,
      );
}

class Perfil {
  final String id;
  final String nombre;
  final String correo;
  final String tipo;
  final bool conocimientoMedico;
  final int? edad;
  final String grupoSanguineo;
  final String alergias;
  final String condicionMedica;
  final List<ContactoEmergencia> contactos;

  const Perfil({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.tipo,
    this.conocimientoMedico = false,
    this.edad,
    required this.grupoSanguineo,
    required this.alergias,
    required this.condicionMedica,
    required this.contactos,
  });

  factory Perfil.fromJson(Map<String, dynamic> j) {
    final u = (j['usuario'] is Map<String, dynamic>) ? j['usuario'] as Map<String, dynamic> : j;
    final rawContactos = (j['contactos'] ?? u['contactos']) as List<dynamic>? ?? const [];
    return Perfil(
      id: u['id'].toString(),
      nombre: u['nombre'] as String,
      correo: u['correo'] as String,
      tipo: (u['tipo'] ?? 'usuario') as String,
      conocimientoMedico: u['conocimientoMedico'] as bool? ?? false,
      edad: (u['edad'] as num?)?.toInt(),
      grupoSanguineo: (u['grupoSanguineo'] ?? u['tipoSangre'] ?? '') as String,
      alergias: (u['alergias'] ?? 'N/A') as String,
      condicionMedica: (u['condicionMedica'] ?? 'N/A') as String,
      contactos: rawContactos
          .map((e) => ContactoEmergencia.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
