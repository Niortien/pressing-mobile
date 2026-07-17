import 'package:flutter/material.dart';

/// Palette de marque du pressing : bleu-sarcelle "propre" en primaire,
/// corail chaleureux en accent pour les CTA et l'état "Prêt".
abstract final class AppColors {
  // Marque
  static const Color tealPrimary = Color(0xFF0E7C6B);
  static const Color tealPrimaryDark = Color(0xFF35B79D);
  static const Color coralAccent = Color(0xFFFF6B4A);
  static const Color coralAccentDark = Color(0xFFFF8A6E);

  // Statuts de la timeline
  static const Color statusReceived = Color(0xFF5B8DEF);
  static const Color statusWashing = Color(0xFF3AA0D8);
  static const Color statusDrying = Color(0xFFF2B23D);
  static const Color statusIroning = Color(0xFFB07BE0);
  static const Color statusQuality = Color(0xFF6C63FF);
  static const Color statusReady = Color(0xFFFF6B4A);
  static const Color statusDelivered = Color(0xFF2FAE66);

  // Sémantique
  static const Color success = Color(0xFF2FAE66);
  static const Color warning = Color(0xFFF2B23D);
  static const Color error = Color(0xFFE05353);
  static const Color info = Color(0xFF5B8DEF);

  // Neutres — clair
  static const Color lightBackground = Color(0xFFF7F8F6);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEFF2EF);
  static const Color lightOutline = Color(0xFFDDE3DE);
  static const Color lightOnBackground = Color(0xFF1B1F1D);
  static const Color lightOnSurfaceMuted = Color(0xFF667066);

  // Neutres — sombre
  static const Color darkBackground = Color(0xFF101513);
  static const Color darkSurface = Color(0xFF1A211E);
  static const Color darkSurfaceVariant = Color(0xFF232B27);
  static const Color darkOutline = Color(0xFF34403A);
  static const Color darkOnBackground = Color(0xFFEAEFEB);
  static const Color darkOnSurfaceMuted = Color(0xFF9AA69F);
}
