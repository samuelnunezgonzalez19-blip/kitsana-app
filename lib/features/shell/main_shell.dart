import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/palette.dart';
import '../../core/session.dart';
import '../admin/admin_screen.dart';
import '../aprendizaje/aprendizaje_screen.dart';
import '../buscar/buscar_screen.dart';
import '../home/home_screen.dart';
import '../perfil/perfil_screen.dart';
import '../tecnicas/tecnicas_screen.dart';

/// Contenedor principal con navegación inferior de 5 pestañas (+ Admin si aplica)
/// y acceso SOS 123 permanentemente accesible.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _indice = 0;
  String? _categoriaInicialGuias;
  int _refreshTokenHome = 0;

  void _irAPestana(int index, {String? categoriaGuias}) {
    HapticFeedback.selectionClick();
    setState(() {
      _indice = index;
      if (index == 0) _refreshTokenHome++;
      if (categoriaGuias != null) {
        _categoriaInicialGuias = categoriaGuias;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final esAdmin = Session.esAdmin;

    final vistas = <Widget>[
      HomeScreen(
        refreshSignal: _refreshTokenHome,
        onIrAGuias: ({String? categoria}) => _irAPestana(1, categoriaGuias: categoria),
        onIrADiagnostico: () => _irAPestana(2),
        onIrAAprender: () => _irAPestana(3),
      ),
      TecnicasScreen(
        categoriaInicial: _categoriaInicialGuias,
        embebida: true,
      ),
      const BuscarScreen(embebida: true),
      const AprendizajeScreen(embebida: true),
      const PerfilScreen(embebida: true),
      if (esAdmin) const AdminScreen(embebida: true),
    ];

    final destinos = <NavigationDestination>[
      const NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded),
        label: 'Inicio',
      ),
      const NavigationDestination(
        icon: Icon(Icons.medical_services_outlined),
        selectedIcon: Icon(Icons.medical_services_rounded),
        label: 'Guías',
      ),
      const NavigationDestination(
        icon: Icon(Icons.troubleshoot_outlined),
        selectedIcon: Icon(Icons.troubleshoot_rounded),
        label: 'Síntomas',
      ),
      const NavigationDestination(
        icon: Icon(Icons.school_outlined),
        selectedIcon: Icon(Icons.school_rounded),
        label: 'Aprender',
      ),
      const NavigationDestination(
        icon: Icon(Icons.person_outline_rounded),
        selectedIcon: Icon(Icons.person_rounded),
        label: 'Perfil',
      ),
      if (esAdmin)
        const NavigationDestination(
          icon: Icon(Icons.admin_panel_settings_outlined),
          selectedIcon: Icon(Icons.admin_panel_settings_rounded),
          label: 'Admin',
        ),
    ];

    final indiceSeguro = _indice >= vistas.length ? 0 : _indice;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 18,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Palette.marino,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.health_and_safety_rounded, color: Palette.celeste, size: 20),
            ),
            const SizedBox(width: 10),
            const Text('KitSana'),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: FilledButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/emergencia'),
              style: FilledButton.styleFrom(
                backgroundColor: Palette.rojo,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                minimumSize: const Size(0, 38),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
              icon: const Icon(Icons.call_rounded, size: 16),
              label: const Text('SOS 123', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: indiceSeguro,
        children: vistas,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Palette.borde, width: 1)),
        ),
        child: NavigationBar(
          selectedIndex: indiceSeguro,
          onDestinationSelected: (i) => _irAPestana(i),
          destinations: destinos,
        ),
      ),
    );
  }
}
