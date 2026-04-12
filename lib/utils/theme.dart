// ============================================================
// utils/theme.dart - Thème et couleurs de l'application
// ============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palette de couleurs SmartBus
class AppColors {
  // Couleurs principales
  static const Color primaire = Color(0xFF0A2463); // Bleu nuit
  static const Color secondaire = Color(0xFF3E92CC); // Bleu ciel
  static const Color accent = Color(0xFF00D9C0); // Turquoise vif
  static const Color fond = Color(0xFFF0F4F8); // Gris très clair
  static const Color surface = Colors.white;

  // Couleurs sémantiques
  static const Color succes = Color(0xFF2ECC71);
  static const Color attention = Color(0xFFF39C12);
  static const Color danger = Color(0xFFE74C3C);
  static const Color info = Color(0xFF3498DB);

  // Niveaux de remplissage (vert → rouge)
  static Color remplissageColor(double taux) {
    if (taux < 0.4) return succes;
    if (taux < 0.6) return const Color(0xFF27AE60);
    if (taux < 0.75) return attention;
    if (taux < 0.9) return const Color(0xFFE67E22);
    return danger;
  }
}

/// Thème global de l'application
class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaire,
        primary: AppColors.primaire,
        secondary: AppColors.secondaire,
        surface: AppColors.surface,
      ),
      textTheme: GoogleFonts.nunitoTextTheme().copyWith(
        headlineLarge: GoogleFonts.montserrat(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: AppColors.primaire,
        ),
        headlineMedium: GoogleFonts.montserrat(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.primaire,
        ),
        titleLarge: GoogleFonts.nunito(
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: GoogleFonts.nunito(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: GoogleFonts.nunito(fontSize: 15),
        bodyMedium: GoogleFonts.nunito(fontSize: 14),
        bodySmall: GoogleFonts.nunito(fontSize: 12),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primaire,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.montserrat(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 3,
        shadowColor: AppColors.primaire.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaire,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.nunito(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.secondaire, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      scaffoldBackgroundColor: AppColors.fond,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.primaire.withOpacity(0.1),
        labelTextStyle: WidgetStateProperty.all(
          GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
