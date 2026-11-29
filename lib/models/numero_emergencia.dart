class NumeroEmergencia {
  final String id;
  final String nombre;
  final String numero;
  final String servicio;
  final String cobertura;

  const NumeroEmergencia({
    required this.id,
    required this.nombre,
    required this.numero,
    required this.servicio,
    required this.cobertura,
  });

  factory NumeroEmergencia.fromJson(Map<String, dynamic> j) => NumeroEmergencia(
        id: j['id'].toString(),
        nombre: j['nombre'] as String,
        numero: j['numero'] as String,
        servicio: (j['servicio'] ?? j['descripcion'] ?? '') as String,
        cobertura: (j['cobertura'] ?? j['alcance'] ?? 'Nacional') as String,
      );

  static const List<NumeroEmergencia> porDefecto = [
    NumeroEmergencia(
      id: 'num-123',
      nombre: 'Línea de emergencias',
      numero: '123',
      servicio: 'Emergencias generales (Policía, Ambulancia, Bomberos)',
      cobertura: 'Nacional',
    ),
    NumeroEmergencia(
      id: 'num-137',
      nombre: 'Línea 137 Salud',
      numero: '137',
      servicio: 'Orientación y urgencias en salud',
      cobertura: 'Bogotá (Secretaría Distrital de Salud)',
    ),
    NumeroEmergencia(
      id: 'num-119',
      nombre: 'Bomberos',
      numero: '119',
      servicio: 'Incendios, rescates y emergencias',
      cobertura: 'Nacional',
    ),
  ];
}
