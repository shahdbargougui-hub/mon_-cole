import 'package:flutter/material.dart';

/// Définition centralisée de la palette de couleurs à deux modes (Light / Dark)
/// pour l'ensemble des modules de l'application Mon École.
abstract class AppColors {
  // ── Constantes Statiques de Compatibilité ──────────────────────────────────
  // ── Constantes Statiques de Compatibilité ──────────────────────────────────
  // Palette PAOLUMU pour le mode clair
  static const Color bgGradientStart = Color(0xFFF6F4FB);
  static const Color bgGradientEnd = Color(0xFFEBE5F9);
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [bgGradientStart, bgGradientEnd],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color surfaceOverlayLock = Color(0x8CFFFFFF);
  static const Color brandPrimary = Color(0xFF3C21B7); // Deep Indigo PAOLUMU
  static const Color brandPrimaryDark = Color(0xFF7B337E); // Magenta MOON

  static const Color accentCtaStart = Color(0xFF3C21B7);
  static const Color accentCtaEnd = Color(0xFF8B63DA);
  static const LinearGradient accentCtaGradient = LinearGradient(
    colors: [accentCtaStart, accentCtaEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Color statusSuccess = Color(0xFF10B981);
  static const Color statusError = Color(0xFFEF4444);
  static const Color statusWarning = Color(0xFFF59E0B);
  static const Color statusInfo = Color(0xFF8B63DA);

  static const Color roleAdmin = Color(0xFF3C21B7);
  static const Color roleTeacher = Color(0xFF8B63DA);
  static const Color roleParent = Color(0xFFCB98ED);

  static const Color textPrimary = Color(0xFF1E1035);
  static const Color textSecondary = Color(0xFF65587A);
  static const Color inputFill = Color(0xFFF1EDF8);
  static const Color borderLight = Color(0xFFCFCBD2);

  static const BoxShadow cardShadow = BoxShadow(
    color: Color.fromRGBO(60, 33, 183, 0.08),
    blurRadius: 24,
    offset: Offset(0, 8),
  );

  // ── Couleurs Primaires par Rôle (Spécifications Officiel Light / Dark) ─────
  /// Admin : Light #3C21B7 (PAOLUMU) / Dark #6667AB (MOON)
  static const Color adminPrimaryLight = Color(0xFF3C21B7);
  static const Color adminPrimaryDark = Color(0xFF6667AB);

  /// Professeur : Light #8B63DA (PAOLUMU) / Dark #7B337E (MOON)
  static const Color teacherPrimaryLight = Color(0xFF8B63DA);
  static const Color teacherPrimaryDark = Color(0xFF7B337E);

  /// Parent : Light #CB98ED (PAOLUMU) / Dark #9B519E (MOON)
  static const Color parentPrimaryLight = Color(0xFFCB98ED);
  static const Color parentPrimaryDark = Color(0xFF9B519E);

  // ── Fonds & Surfaces ──────────────────────────────────────────────────────
  /// Fond principal d'écran : Light #F6F4FB (PAOLUMU) / Dark #210635 (MOON)
  static const Color backgroundLight = Color(0xFFF6F4FB);
  static const Color backgroundDark = Color(0xFF210635);

  /// Surfaces des cartes : Light #FFFFFF / Dark #420D4B (MOON)
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF420D4B);

  /// Surfaces secondaires
  static const Color surfaceSecondaryLight = Color(0xFFEFEBF8);
  static const Color surfaceSecondaryDark = Color(0xFF330A3B);

  // ── Typographie & Textes ──────────────────────────────────────────────────
  /// Textes principaux : Light #1E1035 / Dark #F5D5E0 (MOON)
  static const Color textPrimaryLight = Color(0xFF1E1035);
  static const Color textPrimaryDark = Color(0xFFF5D5E0);

  /// Textes secondaires : Light #65587A / Dark #B89EB5 (MOON)
  static const Color textSecondaryLight = Color(0xFF65587A);
  static const Color textSecondaryDark = Color(0xFFB89EB5);

  // ── Bordures & Séparateurs ────────────────────────────────────────────────
  /// Bordures : Light #CFCBD2 / Dark #571661
  static const Color borderDark = Color(0xFF571661);

  // ── Sémantiques & Alertes (WCAG AA Compliants) ───────────────────────────
  /// Statut Succès
  static const Color successLight = Color(0xFF10B981);
  static const Color successDark = Color(0xFF34D399);
  static const Color successBgLight = Color(0xFFECFDF5);
  static const Color successBgDark = Color(0xFF064E3B);

  /// Statut Erreur & Modération Anti-Fraude
  static const Color errorLight = Color(0xFFEF4444);
  static const Color errorDark = Color(0xFFF87171);
  static const Color errorBgLight = Color(0xFFFEF2F2);
  static const Color errorBgDark = Color(0xFF451A1A);

  /// Statut Avertissement & Retard
  static const Color warningLight = Color(0xFFF59E0B);
  static const Color warningDark = Color(0xFFFBBF24);
  static const Color warningBgLight = Color(0xFFFFFBEB);
  static const Color warningBgDark = Color(0xFF451A03);

  /// Statut Info & Suivi GPS Bus
  static const Color infoLight = Color(0xFF8B63DA);
  static const Color infoDark = Color(0xFF6667AB);
  static const Color infoBgLight = Color(0xFFF1EDF8);
  static const Color infoBgDark = Color(0xFF330A3B);

  // ── Méthodes réactives dépendantes du contexte Flutter ─────────────────────

  /// Indique si le mode sombre est actuellement actif.
  /// 
  /// @param context Le contexte Flutter actif.
  /// @return bool True si le thème sombre est appliqué.
  static bool isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  /// Retourne le dégradé de fond réactif selon le thème (Clair / Sombre).
  /// 
  /// @param context Le contexte Flutter actif.
  /// @return LinearGradient Le dégradé adapté au mode d'affichage courant.
  static LinearGradient getBackgroundGradient(BuildContext context) {
    if (isDark(context)) {
      return const LinearGradient(
        colors: [backgroundDark, surfaceDark],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    }
    return backgroundGradient;
  }

  /// Retourne la couleur primaire selon le rôle utilisateur et le mode actif.
  /// 
  /// @param context Le contexte Flutter.
  /// @param role Le rôle utilisateur ('admin', 'professeur', 'parent').
  /// @return Color La couleur primaire du rôle.
  static Color getRolePrimary(BuildContext context, {String role = 'parent'}) {
    final dark = isDark(context);
    switch (role.toLowerCase()) {
      case 'admin':
        return dark ? adminPrimaryDark : adminPrimaryLight;
      case 'professeur':
      case 'teacher':
        return dark ? teacherPrimaryDark : teacherPrimaryLight;
      case 'parent':
      default:
        return dark ? parentPrimaryDark : parentPrimaryLight;
    }
  }

  /// Retourne la couleur de fond réactive.
  /// 
  /// @param context Le contexte Flutter actif.
  /// @return Color La couleur de fond adaptée.
  static Color getBackground(BuildContext context) => isDark(context) ? backgroundDark : backgroundLight;

  /// Retourne la couleur de surface des cartes réactive.
  /// 
  /// @param context Le contexte Flutter actif.
  /// @return Color La couleur de surface adaptée au thème.
  static Color getSurface(BuildContext context) => isDark(context) ? surfaceDark : surfaceLight;

  /// Retourne la couleur de surface des cartes réactive pour compatibilité.
  /// 
  /// @param context Le contexte Flutter actif.
  /// @return Color La couleur de surface de carte adaptée.
  static Color getSurfaceCard(BuildContext context) => isDark(context) ? surfaceDark : surfaceCard;

  /// Retourne la couleur de surface secondaire réactive.
  /// 
  /// @param context Le contexte Flutter actif.
  /// @return Color La couleur secondaire adaptée.
  static Color getSurfaceSecondary(BuildContext context) => isDark(context) ? surfaceSecondaryDark : surfaceSecondaryLight;

  /// Retourne la couleur de texte primaire réactive.
  /// 
  /// @param context Le contexte Flutter actif.
  /// @return Color La couleur du texte principal.
  static Color getTextPrimary(BuildContext context) => isDark(context) ? textPrimaryDark : textPrimaryLight;

  /// Retourne la couleur de texte secondaire réactive.
  /// 
  /// @param context Le contexte Flutter actif.
  /// @return Color La couleur du texte secondaire.
  static Color getTextSecondary(BuildContext context) => isDark(context) ? textSecondaryDark : textSecondaryLight;

  /// Retourne la couleur de bordure réactive.
  /// 
  /// @param context Le contexte Flutter actif.
  /// @return Color La couleur des bordures adaptée.
  static Color getBorder(BuildContext context) => isDark(context) ? borderDark : borderLight;

  /// Retourne le fond de carte d'erreur réactif (anti-fraude).
  /// 
  /// @param context Le contexte Flutter actif.
  /// @return Color Le fond de carte d'erreur.
  static Color getErrorBg(BuildContext context) => isDark(context) ? errorBgDark : errorBgLight;

  /// Retourne la couleur du texte d'erreur réactif.
  /// 
  /// @param context Le contexte Flutter actif.
  /// @return Color La couleur du texte d'erreur.
  static Color getErrorText(BuildContext context) => isDark(context) ? errorDark : errorLight;

  /// Retourne le fond de carte d'information / GPS réactif.
  /// 
  /// @param context Le contexte Flutter actif.
  /// @return Color Le fond de carte d'information.
  static Color getInfoBg(BuildContext context) => isDark(context) ? infoBgDark : infoBgLight;

  /// Retourne la couleur du texte d'information réactif.
  /// 
  /// @param context Le contexte Flutter actif.
  /// @return Color La couleur du texte d'information.
  static Color getInfoText(BuildContext context) => isDark(context) ? infoDark : infoLight;
}
