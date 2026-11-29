import '../core/session.dart';
import '../models/admin.dart';
import '../models/aprendizaje.dart';
import '../models/diagnostico.dart';
import '../models/numero_emergencia.dart';
import '../models/perfil.dart';
import '../models/tecnica.dart';
import 'api_client.dart';

/// Fachada para los endpoints de `kitsana-backend` v2 (PostgreSQL en Neon, `/api/v1`).
///
/// El backend responde `{ ok: true, <clave>: ... }` (por ejemplo `{ ok, tecnicas }`,
/// `{ ok, perfil }`, `{ ok, progreso }`). Aquí se desenvuelve cada respuesta y se
/// adapta a los modelos de la app, para que las pantallas no dependan del formato.
class KitSanaApi {
  static Map<String, dynamic> _mapa(dynamic v) =>
      v is Map<String, dynamic> ? v : <String, dynamic>{};

  static List<dynamic> _lista(dynamic raw, String clave) {
    if (raw is List) return raw;
    final v = _mapa(raw)[clave];
    return v is List ? v : const [];
  }

  /// Hace una petición ligera a `/health` para despertar el servidor (Render gratuito se duerme
  /// tras ~15 min sin uso) mientras el usuario ve la pantalla de inicio. Nunca lanza errores.
  static Future<void> despertarServidor() async {
    try {
      await ApiClient.getRaw('/health', auth: false);
    } catch (_) {
      // Si falla, las pantallas mostrarán el error normal cuando hagan su propia petición.
    }
  }

  // --- Autenticación ---
  static Future<void> login(String correo, String password) async {
    final data = await ApiClient.post(
      '/auth/login',
      {'correo': correo.trim(), 'password': password},
      false,
    ) as Map<String, dynamic>;
    final u = data['usuario'] as Map<String, dynamic>;
    await Session.save(
      nuevoToken: data['token'] as String,
      nuevoNombre: u['nombre'] as String,
      nuevoTipo: u['tipo'] as String,
      nuevoId: u['id']?.toString(),
      nuevoCorreo: u['correo'] as String?,
    );
  }

  static Future<void> register({
    required String nombre,
    required String correo,
    required String password,
    bool conocimientoMedico = false,
  }) async {
    final data = await ApiClient.post(
      '/auth/registro',
      {
        'nombre': nombre.trim(),
        'correo': correo.trim(),
        'password': password,
        'conocimientoMedico': conocimientoMedico,
      },
      false,
    ) as Map<String, dynamic>;
    final u = data['usuario'] as Map<String, dynamic>;
    await Session.save(
      nuevoToken: data['token'] as String,
      nuevoNombre: u['nombre'] as String,
      nuevoTipo: u['tipo'] as String,
      nuevoId: u['id']?.toString(),
      nuevoCorreo: u['correo'] as String?,
    );
  }

  // --- Técnicas de primeros auxilios ---
  static Future<List<Tecnica>> getTecnicas({
    String? categoria,
    String? q,
    bool soloUrgentes = false,
  }) async {
    final data = await ApiClient.get(
      '/tecnicas',
      query: {
        'categoria': categoria,
        'q': q,
        if (soloUrgentes) 'urgente': 'true',
      },
      auth: false,
    );
    return _lista(data, 'tecnicas')
        .map((e) => Tecnica.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<Tecnica> getTecnica(String id, {String? edad}) async {
    final data = await ApiClient.get(
      '/tecnicas/$id',
      query: {'edad': edad},
      auth: false,
    );
    final m = _mapa(data);
    return Tecnica.fromJson(_mapa(m['tecnica']).isNotEmpty ? _mapa(m['tecnica']) : m);
  }

  // --- Líneas de emergencia ---
  static Future<List<NumeroEmergencia>> getNumerosEmergencia() async {
    final data = await ApiClient.get('/numeros-emergencia', auth: false);
    return _lista(data, 'numerosEmergencia')
        .map((e) => NumeroEmergencia.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // --- Diagnóstico por síntomas (`POST /reportes`) ---
  static Future<Diagnostico> evaluarSintomas({
    required String descripcion,
    String? edad,
    String? tipo,
  }) async {
    final body = <String, dynamic>{
      'descripcion': descripcion.trim(),
      if (edad != null && edad.isNotEmpty) 'edad': edad,
      if (tipo != null && tipo.isNotEmpty) 'tipo': tipo,
    };
    final raw = _mapa(await ApiClient.post('/reportes', body, true));
    final diag = Map<String, dynamic>.from(_mapa(raw['diagnostico']));
    final tecnica = _mapa(diag['tecnica']);
    final coincidencias = (diag['coincidencias'] as List<dynamic>? ?? const []);

    // Pasos que se muestran de inmediato: los del grupo de edad indicado (o todos).
    final pasos = (tecnica['pasos'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .where((p) {
      final solo = p['soloEdad'];
      return edad == null || solo == null || (solo is List && solo.contains(edad));
    }).map((p) => '${p['titulo']}: ${p['instruccion']}').toList();

    diag['id'] = diag['reporteId'] ?? _mapa(raw['reporte'])['id'];
    diag['tecnicaNombre'] = tecnica['nombre'];
    diag['situacionDetectada'] = coincidencias.isNotEmpty ? coincidencias.first.toString() : null;
    diag['pasosInmediatos'] = pasos;
    return Diagnostico.fromJson(diag);
  }

  // --- Perfil de salud y contactos ---
  /// El backend entrega `{ perfil: { ..., perfilSalud: {...}, contactosEmergencia: [...] } }`.
  static Perfil _perfilDe(dynamic raw) {
    final m = _mapa(raw);
    final p = _mapa(m['perfil']).isNotEmpty ? _mapa(m['perfil']) : m;
    return Perfil.fromJson({
      ...p,
      ..._mapa(p['perfilSalud']),
      'contactos': p['contactosEmergencia'] ?? p['contactos'] ?? const [],
    });
  }

  static Future<Perfil> getPerfil() async => _perfilDe(await ApiClient.get('/perfil'));

  static Future<Perfil> actualizarPerfil({
    String? nombre,
    int? edad,
    bool limpiarEdad = false,
    String? grupoSanguineo,
    String? alergias,
    String? condicionMedica,
  }) async {
    final body = <String, dynamic>{
      if (nombre != null && nombre.trim().isNotEmpty) 'nombre': nombre.trim(),
      if (limpiarEdad) 'edad': null else if (edad != null) 'edad': edad,
      if (grupoSanguineo != null) 'grupoSanguineo': grupoSanguineo,
      if (alergias != null) 'alergias': alergias.trim(),
      if (condicionMedica != null) 'condicionMedica': condicionMedica.trim(),
    };
    return _perfilDe(await ApiClient.put('/perfil', body));
  }

  static Future<void> agregarContacto({
    required String nombre,
    required String telefono,
    String? relacion,
  }) async {
    await ApiClient.post('/contactos', {
      'nombre': nombre.trim(),
      'telefono': telefono.trim(),
      if (relacion != null && relacion.trim().isNotEmpty) 'relacion': relacion.trim(),
    });
  }

  static Future<void> eliminarContacto(String id) async {
    await ApiClient.delete('/contactos/$id');
  }

  // --- Aprendizaje gamificado (`/aprendizaje/*`) ---
  static Future<Progreso> getProgreso() async {
    final m = _mapa(await ApiClient.get('/aprendizaje/progreso'));
    final p = _mapa(m['progreso']).isNotEmpty ? _mapa(m['progreso']) : m;
    return Progreso.fromJson(p);
  }

  /// El backend marca cada lección como `completada: true/false`. La app necesita además
  /// "actual" (la primera pendiente) y "bloqueada" (las siguientes), que se calculan aquí.
  static Future<List<UnidadRuta>> getRutaAprendizaje() async {
    final data = await ApiClient.get('/aprendizaje/ruta');
    final unidades = _lista(data, 'unidades').whereType<Map<String, dynamic>>().toList();

    var actualAsignada = false;
    final resultado = <UnidadRuta>[];
    for (final u in unidades) {
      final lecciones = (u['lecciones'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();
      final convertidas = <Map<String, dynamic>>[];
      var hechas = 0;
      var contieneActual = false;
      for (final l in lecciones) {
        final String estado;
        if (l['completada'] == true) {
          estado = 'completada';
          hechas++;
        } else if (!actualAsignada) {
          estado = 'actual';
          actualAsignada = true;
          contieneActual = true;
        } else {
          estado = 'bloqueada';
        }
        convertidas.add({...l, 'estado': estado});
      }
      final totales = (u['totalLecciones'] as num?)?.toInt() ?? lecciones.length;
      resultado.add(UnidadRuta.fromJson({
        ...u,
        'estado': (totales > 0 && hechas == totales)
            ? 'completada'
            : (contieneActual ? 'actual' : 'bloqueada'),
        'leccionesCompletadas': hechas,
        'leccionesTotales': totales,
        'lecciones': convertidas,
      }));
    }
    return resultado;
  }

  /// `POST /aprendizaje/lecciones/:id/completar` devuelve el progreso actualizado;
  /// de ahí se arma el resultado (XP ganado, racha, meta diaria y lección siguiente).
  static Future<ResultadoLeccion> completarLeccion(String id) async {
    final m = _mapa(await ApiClient.post('/aprendizaje/lecciones/$id/completar'));
    final p = _mapa(m['progreso']).isNotEmpty ? _mapa(m['progreso']) : m;

    var xpGanado = 20;
    final historial = p['historialLecciones'] as List<dynamic>? ?? const [];
    for (final h in historial) {
      if (h is Map<String, dynamic> && h['leccionId'] == id) {
        xpGanado = (h['xpGanado'] as num?)?.toInt() ?? xpGanado;
      }
    }

    String titulo = '';
    String? siguiente;
    try {
      final ruta = await getRutaAprendizaje();
      final todas = [for (final u in ruta) ...u.lecciones];
      final i = todas.indexWhere((l) => l.id == id);
      if (i >= 0) titulo = todas[i].titulo;
      final pendiente = todas.where((l) => l.estado == 'actual');
      if (pendiente.isNotEmpty) siguiente = pendiente.first.id;
    } catch (_) {
      // La lección ya quedó guardada; si falla esta consulta solo se omite la sugerencia.
    }

    const meta = 40;
    final xpHoy = (p['xpHoy'] as num?)?.toInt() ?? xpGanado;
    return ResultadoLeccion(
      leccionTitulo: titulo,
      xpGanado: xpGanado,
      xpTotal: (p['xp'] as num?)?.toInt() ?? 0,
      racha: (p['racha'] as num?)?.toInt() ?? 1,
      xpHoy: xpHoy,
      meta: meta,
      metaCumplida: xpHoy >= meta,
      siguienteLeccionId: siguiente,
    );
  }

  /// La semana del ranking empieza el lunes en hora de Colombia (UTC-5, sin horario de verano),
  /// igual que la vista `v_xp_usuario`.
  static int _diasRestantesSemana() {
    final bogota = DateTime.now().toUtc().subtract(const Duration(hours: 5));
    return 8 - bogota.weekday; // lunes=7 días ... domingo=1 día
  }

  static Future<RankingSemanal> getRankingSemanal() async {
    final data = await ApiClient.get('/aprendizaje/ranking');
    final filas = _lista(data, 'ranking').whereType<Map<String, dynamic>>().map((f) {
      return FilaRanking(
        posicion: (f['posicion'] as num?)?.toInt() ?? 0,
        nombre: (f['nombre'] ?? '') as String,
        xp: (f['xpSemana'] as num?)?.toInt() ?? 0,
        esUsuario: f['esUsuarioActual'] == true,
      );
    }).toList();
    final propia = filas.where((f) => f.esUsuario);
    return RankingSemanal(
      diasRestantes: _diasRestantesSemana(),
      posicionUsuario: propia.isNotEmpty ? propia.first.posicion : 0,
      filas: filas,
    );
  }

  // --- Administración (`/situaciones`, `/usuarios`; requieren rol administrador) ---
  static String _sinTildes(String s) {
    const de = 'áéíóúüñÁÉÍÓÚÜÑ';
    const a = 'aeiouunAEIOUUN';
    var r = s;
    for (var i = 0; i < de.length; i++) {
      r = r.replaceAll(de[i], a[i]);
    }
    return r.toLowerCase();
  }

  static Future<List<SituacionAdmin>> getSituacionesAdmin({String? busqueda}) async {
    final data = await ApiClient.get('/situaciones', auth: false);
    final todas = _lista(data, 'situaciones')
        .map((e) => SituacionAdmin.fromJson(e as Map<String, dynamic>))
        .toList();
    final q = _sinTildes((busqueda ?? '').trim());
    if (q.isEmpty) return todas;
    return todas
        .where((s) => _sinTildes('${s.tipo} ${s.descripcion} ${s.sintomas.join(' ')}').contains(q))
        .toList();
  }

  static Future<void> crearSituacionAdmin(Map<String, dynamic> body) async {
    await ApiClient.post('/situaciones', body);
  }

  static Future<void> actualizarSituacionAdmin(String id, Map<String, dynamic> body) async {
    await ApiClient.put('/situaciones/$id', body);
  }

  static Future<void> eliminarSituacionAdmin(String id) async {
    await ApiClient.delete('/situaciones/$id');
  }

  static Future<List<UsuarioAdmin>> getUsuariosAdmin() async {
    final data = await ApiClient.get('/usuarios', query: {'limit': '50'});
    return _lista(data, 'usuarios')
        .map((e) => UsuarioAdmin.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> toggleUsuarioActivo(String id, bool activo) async {
    await ApiClient.patch('/usuarios/$id/estado', {'activo': activo});
  }
}
