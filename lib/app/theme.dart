import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colores de Gastito, sacados del diseño.
class AppColores {
  AppColores._();

  // Base
  static const fondo = Color(0xFFF6F6F3);
  static const tarjeta = Color(0xFFFFFFFF);
  static const texto = Color(0xFF15171A);
  static const textoSuave = Color(0xFF5E646C);
  static const borde = Color(0xFFE6E6E1);
  static const pista = Color(0xFFECECE7); // fondo de las barras de progreso

  // Estados
  static const verde = Color(0xFF1D7A4F); // todo va bien / color principal
  static const verdeOscuro = Color(0xFF145C3B);
  static const verdeClaro = Color(0xFFE3F1E9);
  static const naranja = Color(0xFFE08A1E); // cerca del límite
  static const naranjaTexto = Color(0xFFA04A09);
  static const rojo = Color(0xFFB42318); // te has pasado
}

/// Tema general de la app.
class AppTema {
  AppTema._();

  /// Estilo para títulos y cifras grandes (Space Grotesk).
  static TextStyle titulo({
    double tamano = 24,
    FontWeight peso = FontWeight.w700,
    Color color = AppColores.texto,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: tamano,
      fontWeight: peso,
      color: color,
    );
  }

  static ThemeData claro() {
    // Inter como letra por defecto de toda la app.
    // Ojo: no usamos GoogleFonts.interTextTheme() porque en las versiones
    // nuevas de Flutter devuelve un TextTheme de otro paquete (material_ui)
    // y no encaja con el nuestro. Con fontFamily evitamos el problema.
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: GoogleFonts.inter().fontFamily,
    );
    final bordeCampo = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColores.borde),
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColores.fondo,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColores.verde,
        primary: AppColores.verde,
        surface: AppColores.tarjeta,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: AppColores.texto,
        displayColor: AppColores.texto,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColores.fondo,
        foregroundColor: AppColores.texto,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: titulo(tamano: 18),
      ),
      cardTheme: CardThemeData(
        color: AppColores.tarjeta,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColores.borde),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColores.verde,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColores.tarjeta,
        border: bordeCampo,
        enabledBorder: bordeCampo,
        focusedBorder: bordeCampo.copyWith(
          borderSide: const BorderSide(color: AppColores.verde, width: 2),
        ),
      ),
    );
  }
}
