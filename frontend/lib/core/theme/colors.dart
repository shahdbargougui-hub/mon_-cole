import 'package:flutter/material.dart';

/// Define dynamic design system colors for the Mon École application.
/// Cette classe regroupe toutes les valeurs hexadécimales de la palette officielle.
abstract class AppColors {
  /// Couleurs du dégradé de fond d'écran principal (haut vers bas)
  static const Color bgGradientStart = Color(0xFFC9B8F5);
  static const Color bgGradientEnd = Color(0xFFAECBF2);

  /// Surfaces des cartes, formulaires et feuilles modales
  static const Color surfaceCard = Color(0xFFFFFFFF);

  /// Couleur de marque principale (Violet / Indigo pour niveaux, barres de progression, onglets)
  static const Color brandPrimary = Color(0xFF6C5CE7);

  /// Version sombre de la couleur de marque (Headings, rôle actif, accents admin)
  static const Color brandPrimaryDark = Color(0xFF3D2A85);

  /// Dégradé universel des boutons d'action principale (CTA Orange chaud)
  static const Color accentCtaStart = Color(0xFFFF8A50);
  static const Color accentCtaEnd = Color(0xFFFF6247);
  static const LinearGradient accentCtaGradient = LinearGradient(
    colors: [accentCtaStart, accentCtaEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Dégradé du fond principal de chaque écran
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [bgGradientStart, bgGradientEnd],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  /// Couleurs de statut (WCAG-conformes)
  static const Color statusSuccess = Color(0xFF3FC17A); // Présent, validé
  static const Color statusError = Color(0xFFFF5A6E);   // Absent, rejeté, alerte
  static const Color statusWarning = Color(0xFFFFB648); // Retard, en attente
  static const Color statusInfo = Color(0xFF4E9BF5);    // Professeur / Informations

  /// Accents spécifiques par rôle d'utilisateur
  static const Color roleAdmin = Color(0xFF2D2A4A);    // Indigo foncé (Directeur)
  static const Color roleTeacher = Color(0xFF4E9BF5);  // Bleu info (Enseignant)
  static const Color roleParent = Color(0xFF6C5CE7);   // Violet marque (Parent)

  /// Typographie et textes
  static const Color textPrimary = Color(0xFF221C3A);   // Titres et textes principaux
  static const Color textSecondary = Color(0xFF8A85A6); // Sous-titres et placeholders

  /// Fond des champs de saisie
  static const Color inputFill = Color(0xFFF4F2FC);

  /// Overlay de verrouillage (Bullettin / Cartes bloquées)
  static const Color surfaceOverlayLock = Color(0x8CFFFFFF);

  /// Bordures et séparateurs légers
  static const Color borderLight = Color(0xFFE7E3F7);

  /// Ombre portée standard pour les cartes flottantes
  static const BoxShadow cardShadow = BoxShadow(
    color: Color.fromRGBO(90, 70, 180, 0.10),
    blurRadius: 24,
    offset: Offset(0, 8),
  );
}
