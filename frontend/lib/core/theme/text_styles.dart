import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

/// Définition du système typographique officiel pour Mon École.
/// Associe Baloo 2 pour les titres ludiques et chaleureux et Poppins pour le corps et les chiffres.
abstract class AppTextStyles {
  /// Titre d'affichage principal (Display 32px)
  /// Utilise Baloo 2 pour donner un ton éducatif et amical.
  static TextStyle get display => GoogleFonts.baloo2(
        fontSize: 32,
        height: 40 / 32,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      );

  /// Titre de niveau 1 (H1 24px)
  static TextStyle get h1 => GoogleFonts.baloo2(
        fontSize: 24,
        height: 32 / 24,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      );

  /// Titre de niveau 2 (H2 20px)
  static TextStyle get h2 => GoogleFonts.baloo2(
        fontSize: 20,
        height: 28 / 20,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  /// Titre de niveau 3 (H3 18px)
  static TextStyle get h3 => GoogleFonts.baloo2(
        fontSize: 18,
        height: 26 / 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  /// Texte de corps principal (Body 15px, régulier)
  static TextStyle get body => GoogleFonts.poppins(
        fontSize: 15,
        height: 22 / 15,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
      );

  /// Texte de corps semi-gras (Body Medium 15px)
  static TextStyle get bodyMedium => GoogleFonts.poppins(
        fontSize: 15,
        height: 22 / 15,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      );

  /// Légendes et étiquettes secondaires (Caption 13px)
  static TextStyle get caption => GoogleFonts.poppins(
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
      );

  /// Texte court ou indicateur en majuscules (Overline 11px)
  static TextStyle get overline => GoogleFonts.poppins(
        fontSize: 11,
        height: 16 / 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: AppColors.textSecondary,
      );

  /// Style numérique pour les cartes de notes, minuteurs et cases OTP.
  /// Active les figures tabulaires pour aligner parfaitement les nombres.
  static TextStyle get numeric => GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: AppColors.textPrimary,
      );

  /// Titre de section secondaire (14px, semi-gras, couleur primaire).
  /// Utilisé pour séparer les blocs de contenu dans les écrans.
  static TextStyle get sectionTitle => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
        color: AppColors.brandPrimaryDark,
      );

  /// Style du texte des boutons d'action principaux (15px, blanc, gras).
  static TextStyle get button => GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      );
}
