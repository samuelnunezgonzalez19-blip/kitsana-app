import 'dart:async';

import 'package:flutter/material.dart';

import 'api/kitsana_api.dart';
import 'app.dart';
import 'core/palette.dart';
import 'core/session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    Session.load(),
    AppSettings.instance.load(),
  ]);
  // Sin esperar: despierta el backend mientras la app carga.
  unawaited(KitSanaApi.despertarServidor());
  runApp(const KitSanaApp());
}
