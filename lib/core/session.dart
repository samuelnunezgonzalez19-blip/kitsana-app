import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sesión activa del usuario con persistencia local y notificación reactiva.
class Session extends ChangeNotifier {
  static final Session instance = Session._();
  Session._();

  static String? token;
  static String? userId;
  static String? nombre;
  static String? correo;
  static String? tipo;

  static bool get activa => token != null && token!.isNotEmpty;
  static bool get esAdmin => activa && tipo == 'administrador';

  static Future<void> save({
    required String nuevoToken,
    required String nuevoNombre,
    required String nuevoTipo,
    String? nuevoId,
    String? nuevoCorreo,
  }) async {
    token = nuevoToken;
    userId = nuevoId;
    nombre = nuevoNombre;
    correo = nuevoCorreo;
    tipo = nuevoTipo;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', nuevoToken);
    await prefs.setString('nombre', nuevoNombre);
    await prefs.setString('tipo', nuevoTipo);
    if (nuevoId != null) await prefs.setString('userId', nuevoId);
    if (nuevoCorreo != null) await prefs.setString('correo', nuevoCorreo);

    instance.notifyListeners();
  }

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('token');
    userId = prefs.getString('userId');
    nombre = prefs.getString('nombre');
    correo = prefs.getString('correo');
    tipo = prefs.getString('tipo');
  }

  static Future<void> clear() async {
    token = null;
    userId = null;
    nombre = null;
    correo = null;
    tipo = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('userId');
    await prefs.remove('nombre');
    await prefs.remove('correo');
    await prefs.remove('tipo');

    instance.notifyListeners();
  }
}
