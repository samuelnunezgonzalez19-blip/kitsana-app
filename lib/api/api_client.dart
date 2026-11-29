import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../core/session.dart';
import 'api_config.dart';

/// Excepción estructurada alineada con `{ error: { code, message, details? } }`.
class ApiException implements Exception {
  final int statusCode;
  final String code;
  final String message;
  final List<String> details;

  ApiException(
    this.statusCode,
    this.message, {
    this.code = 'ERROR',
    this.details = const [],
  });

  String get textoCompleto =>
      details.isEmpty ? message : '$message\n• ${details.join('\n• ')}';

  @override
  String toString() => textoCompleto;
}

/// Cliente HTTP con autenticación JWT automática, manejo de timeouts y envoltura `{ data }`.
class ApiClient {
  // Margen amplio: en hostings gratuitos el servidor tarda en despertar tras estar inactivo.
  static const Duration _timeout = Duration(seconds: 40);
  static VoidCallback? onUnauthorized;

  static Map<String, String> _headers({bool auth = true}) {
    final map = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth && Session.activa) {
      map['Authorization'] = 'Bearer ${Session.token}';
    }
    return map;
  }

  static Uri _uri(String path, [Map<String, String?>? query]) {
    final clean = <String, String>{};
    query?.forEach((k, v) {
      if (v != null && v.isNotEmpty) clean[k] = v;
    });
    return Uri.parse('${ApiConfig.baseUrl}$path').replace(
      queryParameters: clean.isEmpty ? null : clean,
    );
  }

  static Future<dynamic> get(String path, {Map<String, String?>? query, bool auth = true}) async {
    final raw = await getRaw(path, query: query, auth: auth);
    return raw is Map<String, dynamic> && raw.containsKey('data') ? raw['data'] : raw;
  }

  static Future<dynamic> getRaw(String path, {Map<String, String?>? query, bool auth = true}) =>
      _send(() => http.get(_uri(path, query), headers: _headers(auth: auth)), auth: auth);

  static Future<dynamic> post(String path, [Map<String, dynamic>? body, bool auth = true]) async {
    final raw = await _send(
      () => http.post(
        _uri(path),
        headers: _headers(auth: auth),
        body: body == null ? null : jsonEncode(body),
      ),
      auth: auth,
    );
    return raw is Map<String, dynamic> && raw.containsKey('data') ? raw['data'] : raw;
  }

  static Future<dynamic> put(String path, [Map<String, dynamic>? body]) async {
    final raw = await _send(
      () => http.put(
        _uri(path),
        headers: _headers(),
        body: body == null ? null : jsonEncode(body),
      ),
    );
    return raw is Map<String, dynamic> && raw.containsKey('data') ? raw['data'] : raw;
  }

  static Future<dynamic> patch(String path, [Map<String, dynamic>? body]) async {
    final raw = await _send(
      () => http.patch(
        _uri(path),
        headers: _headers(),
        body: body == null ? null : jsonEncode(body),
      ),
    );
    return raw is Map<String, dynamic> && raw.containsKey('data') ? raw['data'] : raw;
  }

  static Future<void> delete(String path) async {
    await _send(() => http.delete(_uri(path), headers: _headers()));
  }

  static Future<dynamic> _send(Future<http.Response> Function() request, {bool auth = true}) async {
    try {
      final response = await request().timeout(_timeout);
      dynamic parsed;
      if (response.bodyBytes.isNotEmpty) {
        try {
          parsed = jsonDecode(utf8.decode(response.bodyBytes));
        } catch (_) {
          parsed = null;
        }
      }

      if (response.statusCode == 401 && auth && Session.activa) {
        await Session.clear();
        onUnauthorized?.call();
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return parsed;
      }

      var msg = 'Error del servidor (${response.statusCode})';
      var code = 'ERROR';
      var details = <String>[];

      if (parsed is Map && parsed['error'] is Map) {
        final err = parsed['error'] as Map;
        msg = (err['message'] ?? msg).toString();
        code = (err['code'] ?? code).toString();
        if (err['details'] is List) {
          details = (err['details'] as List).map((e) => e.toString()).toList();
        }
      } else if (parsed is Map && parsed['error'] is String) {
        msg = parsed['error'] as String;
      }

      throw ApiException(response.statusCode, msg, code: code, details: details);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(408, 'La conexión tardó demasiado. Intenta nuevamente.');
    } catch (_) {
      // Sin red, servidor apagado, DNS, etc. (SocketException en móvil / ClientException en web)
      throw ApiException(
        0,
        'Sin conexión con el servidor (${ApiConfig.baseUrl}). Verifica que el backend esté encendido.',
      );
    }
  }
}
