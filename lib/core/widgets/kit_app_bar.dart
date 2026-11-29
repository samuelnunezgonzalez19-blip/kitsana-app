import 'package:flutter/material.dart';

/// Barra superior estándar de KitSana.
AppBar kitAppBar(
  String titulo, {
  List<Widget>? actions,
  PreferredSizeWidget? bottom,
  bool atras = true,
}) {
  return AppBar(
    automaticallyImplyLeading: atras,
    title: Text(titulo),
    actions: actions,
    bottom: bottom,
  );
}
