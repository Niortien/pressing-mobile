import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typographie de l'app : Poppins pour les titres (chaleureux, arrondi),
/// Inter pour le texte courant (très lisible en petite taille).
abstract final class AppTypography {
  static TextTheme textTheme(Color onBackground) {
    final base = GoogleFonts.interTextTheme();
    return base
        .copyWith(
          displaySmall: GoogleFonts.poppins(
            fontSize: 32,
            fontWeight: FontWeight.w600,
            color: onBackground,
            height: 1.2,
          ),
          headlineMedium: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: onBackground,
            height: 1.25,
          ),
          headlineSmall: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: onBackground,
            height: 1.3,
          ),
          titleLarge: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: onBackground,
          ),
          titleMedium: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: onBackground,
          ),
          titleSmall: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: onBackground,
          ),
          bodyLarge: GoogleFonts.inter(fontSize: 16, color: onBackground, height: 1.4),
          bodyMedium: GoogleFonts.inter(fontSize: 14, color: onBackground, height: 1.4),
          bodySmall: GoogleFonts.inter(fontSize: 12, color: onBackground, height: 1.35),
          labelLarge: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: onBackground),
          labelMedium: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: onBackground),
          labelSmall: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, color: onBackground),
        )
        .apply(bodyColor: onBackground, displayColor: onBackground);
  }
}
