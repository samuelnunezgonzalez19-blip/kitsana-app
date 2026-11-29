import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sistema de diseño de KitSana, basado en la paleta del mockup de Figma.
///
/// Colores del mockup (se conservan tal cual):
///   fondo #DCE7F0 · azul marino #002B4D · celeste #8ACAFF · azul medio #176AA6 · tinte #EAF5FF
///
/// Ajustes para cumplir WCAG 2.2 AA (contraste de texto >= 4.5:1, componentes >= 3:1):
///   - Los grises azulados del mockup (#6E899E / #8AA1B3) daban 2.9:1 y 2.1:1 sobre el fondo,
///     por eso el texto secundario usa #4A6579 (4.9:1 sobre el fondo, 6.1:1 sobre blanco).
///   - Rojo, naranja y verde se oscurecieron lo mínimo para llegar a >= 4.5:1 sobre el fondo.
///   - Los botones principales llevan texto marino sobre celeste (8.2:1), igual que el mockup.
///
/// Tipografía: **Outfit** (títulos, métricas, botones) + **Plus Jakarta Sans** (lectura).
class Palette {
  // --- Base del mockup ---
  static const Color fondo = Color(0xFFDCE7F0);
  static const Color fondoSecundario = Color(0xFFEAF5FF); // tinte claro: chips y tarjetas suaves
  static const Color marino = Color(0xFF002B4D);
  static const Color marinoClaro = Color(0xFF0B4373); // segundo tono de los degradados marino
  static const Color celeste = Color(0xFF8ACAFF);
  static const Color celesteIntenso = Color(0xFF4DAAF5);
  static const Color azul = Color(0xFF176AA6);
  static const Color azulOscuro = Color(0xFF0F5489); // enlaces/estados presionados (6.3:1 sobre el fondo)
  static const Color blanco = Colors.white;

  // --- Bordes y texto secundario ---
  static const Color borde = Color(0xFFBCCBD8); // separadores y tarjetas (decorativo)
  static const Color bordeInput = Color(0xFF5F7B91); // límite de campos: 4.4:1 sobre blanco, 3.5:1 sobre el fondo
  static const Color gris = Color(0xFF4A6579); // texto secundario
  static const Color grisClaro = Color(0xFFBFCAD2); // deshabilitado

  // --- Estados semánticos (siempre acompañados de icono o texto, nunca solo color) ---
  static const Color rojo = Color(0xFFC42B1C);
  static const Color rojoSuave = Color(0xFFFEE4E2);
  static const Color naranja = Color(0xFFA5470A);
  static const Color naranjaSuave = Color(0xFFFEF3C7);
  static const Color verde = Color(0xFF0B6B33);
  static const Color verdeSuave = Color(0xFFDCFCE7);

  // --- Acentos para usar SOLO sobre fondo marino (contraste >= 5:1) ---
  static const Color dorado = Color(0xFFFFC857);
  static const Color coral = Color(0xFFF87171);
}

/// Escala de espaciado (múltiplos de 4) y radios, para mantener la coherencia visual.
class Espacio {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class Radios {
  static const double s = 10;
  static const double m = 14;
  static const double l = 18;
  static const double xl = 24;
}

/// Preferencias visuales y de accesibilidad persistentes.
class AppSettings extends ChangeNotifier {
  static final AppSettings instance = AppSettings._();
  AppSettings._();

  bool _altoContraste = false;
  double _escalaTexto = 1.0;

  bool get altoContraste => _altoContraste;
  double get escalaTexto => _escalaTexto;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _altoContraste = prefs.getBool('pref_alto_contraste') ?? false;
    _escalaTexto = prefs.getDouble('pref_escala_texto') ?? 1.0;
  }

  Future<void> setAltoContraste(bool value) async {
    if (_altoContraste == value) return;
    _altoContraste = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pref_alto_contraste', value);
  }

  Future<void> setEscalaTexto(double value) async {
    if (_escalaTexto == value) return;
    _escalaTexto = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('pref_escala_texto', value);
  }
}

class KitTheme {
  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    final body = GoogleFonts.plusJakartaSansTextTheme();
    final display = GoogleFonts.outfitTextTheme();

    return body.copyWith(
      displayLarge: display.displayLarge?.copyWith(color: primary, fontWeight: FontWeight.w800, letterSpacing: -0.9),
      displayMedium: display.displayMedium?.copyWith(color: primary, fontWeight: FontWeight.w800, letterSpacing: -0.7),
      displaySmall: display.displaySmall?.copyWith(color: primary, fontWeight: FontWeight.w700, letterSpacing: -0.5),
      headlineLarge: display.headlineLarge?.copyWith(color: primary, fontWeight: FontWeight.w800, letterSpacing: -0.5),
      headlineMedium: display.headlineMedium?.copyWith(color: primary, fontWeight: FontWeight.w700, letterSpacing: -0.4),
      headlineSmall: display.headlineSmall?.copyWith(color: primary, fontWeight: FontWeight.w700, letterSpacing: -0.25),
      titleLarge: display.titleLarge?.copyWith(color: primary, fontWeight: FontWeight.w700, fontSize: 19),
      titleMedium: display.titleMedium?.copyWith(color: primary, fontWeight: FontWeight.w600, fontSize: 16),
      titleSmall: display.titleSmall?.copyWith(color: primary, fontWeight: FontWeight.w600, fontSize: 14),
      bodyLarge: body.bodyLarge?.copyWith(color: primary, fontSize: 16, height: 1.48),
      bodyMedium: body.bodyMedium?.copyWith(color: primary, fontSize: 14.5, height: 1.42),
      bodySmall: body.bodySmall?.copyWith(color: secondary, fontSize: 12.5, height: 1.38),
      labelLarge: display.labelLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.15),
    );
  }

  static ThemeData build({bool altoContraste = false}) {
    final bg = altoContraste ? Colors.white : Palette.fondo;
    final primary = altoContraste ? Colors.black : Palette.marino;
    final accent = altoContraste ? const Color(0xFF0047AB) : Palette.azul;
    final secondaryText = altoContraste ? Colors.black87 : Palette.gris;
    final borde = altoContraste ? Colors.black : Palette.borde;
    final bordeCampo = altoContraste ? Colors.black : Palette.bordeInput;
    final textTheme = _buildTextTheme(primary, secondaryText);

    final scheme = ColorScheme.fromSeed(seedColor: Palette.azul).copyWith(
      primary: primary,
      onPrimary: Colors.white,
      primaryContainer: Palette.celeste,
      onPrimaryContainer: Palette.marino,
      secondary: accent,
      onSecondary: Colors.white,
      secondaryContainer: Palette.celeste,
      onSecondaryContainer: Palette.marino,
      tertiary: Palette.azulOscuro,
      surface: Colors.white,
      onSurface: primary,
      onSurfaceVariant: secondaryText,
      outline: bordeCampo,
      outlineVariant: borde,
      error: Palette.rojo,
      onError: Colors.white,
      errorContainer: Palette.rojoSuave,
      onErrorContainer: Palette.rojo,
      surfaceTint: Colors.transparent,
    );

    OutlinedBorder forma([double r = Radios.m]) =>
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));

    OutlineInputBorder campo(Color color, [double ancho = 1.2]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radios.m),
          borderSide: BorderSide(color: color, width: ancho),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      textTheme: textTheme,
      // Zonas táctiles de al menos 48x48 dp (Material / WCAG 2.5.8).
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      focusColor: accent.withValues(alpha: 0.22),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: primary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 21,
          fontWeight: FontWeight.w800,
          color: primary,
          letterSpacing: -0.35,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radios.l),
          side: BorderSide(color: borde, width: altoContraste ? 1.5 : 1.0),
        ),
      ),
      // Botón principal del mockup: celeste con texto marino.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: altoContraste ? Colors.black : Palette.celeste,
          foregroundColor: altoContraste ? Colors.white : Palette.marino,
          disabledBackgroundColor: Palette.grisClaro,
          disabledForegroundColor: Palette.gris,
          minimumSize: const Size(64, 52),
          elevation: 0,
          shape: forma(),
          textStyle: GoogleFonts.outfit(fontSize: 15.5, fontWeight: FontWeight.w700),
        ),
      ),
      // Botón secundario del mockup: blanco con borde marino.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: primary,
          minimumSize: const Size(64, 52),
          side: BorderSide(color: primary, width: 1.4),
          shape: forma(),
          textStyle: GoogleFonts.outfit(fontSize: 15.5, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: altoContraste ? accent : Palette.azulOscuro,
          minimumSize: const Size(48, 48),
          shape: forma(Radios.s),
          textStyle: GoogleFonts.outfit(fontSize: 14.5, fontWeight: FontWeight.w700),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(48, 48),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        labelStyle: TextStyle(color: secondaryText, fontWeight: FontWeight.w500),
        floatingLabelStyle: TextStyle(color: altoContraste ? accent : Palette.azulOscuro, fontWeight: FontWeight.w600),
        hintStyle: TextStyle(color: secondaryText),
        helperStyle: TextStyle(color: secondaryText, fontSize: 12.5),
        errorStyle: const TextStyle(color: Palette.rojo, fontWeight: FontWeight.w600, fontSize: 12.5),
        border: campo(bordeCampo),
        enabledBorder: campo(bordeCampo),
        focusedBorder: campo(accent, 2.2),
        errorBorder: campo(Palette.rojo, 1.6),
        focusedErrorBorder: campo(Palette.rojo, 2.2),
        disabledBorder: campo(Palette.grisClaro),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Palette.fondoSecundario,
        selectedColor: Palette.celeste,
        labelStyle: TextStyle(color: primary, fontWeight: FontWeight.w600),
        shape: forma(Radios.m - 2),
        side: BorderSide(color: borde),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        height: 68,
        indicatorColor: Palette.celeste,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.outfit(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? primary : secondaryText,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? primary : secondaryText, size: 23);
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: forma(Radios.xl),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Radios.xl)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Palette.marino,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14.5),
        actionTextColor: Palette.celeste,
        shape: forma(Radios.m),
      ),
      dividerTheme: DividerThemeData(color: borde, thickness: 1, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: Palette.fondoSecundario,
        circularTrackColor: Palette.fondoSecundario,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Colors.white : Palette.bordeInput),
        trackColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Palette.azul : Palette.fondoSecundario),
        trackOutlineColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Palette.azul : Palette.bordeInput),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Palette.azul : Colors.white),
        checkColor: const WidgetStatePropertyAll(Colors.white),
        side: const BorderSide(color: Palette.bordeInput, width: 1.6),
        shape: forma(5),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: Palette.azul,
        inactiveTrackColor: Palette.borde,
        thumbColor: Palette.azul,
        overlayColor: Palette.azul.withValues(alpha: 0.16),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: accent,
        selectionColor: Palette.celeste.withValues(alpha: 0.6),
        selectionHandleColor: accent,
      ),
    );
  }
}
