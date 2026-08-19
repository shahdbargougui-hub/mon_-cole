import 'package:flutter/material.dart';

/// Type de créneau dans l'emploi du temps.
enum ScheduleEntryType {
  /// Cours standard d'une matière
  classPeriod,

  /// Réunion pédagogique ou rencontre parents-profs
  meeting,

  /// Événement scolaire ou fête d'école
  event,
}

/// Rôle d'utilisateur pour la déclinaison des couleurs et des actions.
enum UserRole {
  /// Enseignant / Professeur
  teacher,

  /// Parent d'élève
  parent,
}

/// Modèle de données représentant un créneau individuel dans la timeline de l'emploi du temps.
class ScheduleEntry {
  /// Identifiant unique du créneau
  final String id;

  /// Heure de début au format "HH:mm" (ex: "08:30")
  final String startTime;

  /// Heure de fin au format "HH:mm" (ex: "09:15")
  final String endTime;

  /// Titre principal de l'entrée (ex: "Mathématiques – CM1" ou "Éveil Scientifique")
  final String title;

  /// Sous-titre ou précision de lieu/enseignant (ex: "Salle 12", "M. Hedi Kallel")
  final String subtitle;

  /// Clé de la matière pour la correspondance graphique (ex: "math", "ar", "fr", "sci", etc.)
  final String? subjectKey;

  /// Type d'entrée (cours, réunion, événement)
  final ScheduleEntryType type;

  /// Couleur d'accentuation spécifique du créneau
  final Color accentColor;

  /// Icône d'illustration du créneau
  final IconData icon;

  /// Indique si le cours/événement est actuellement en cours
  final bool isInProgress;

  /// Libellé du temps restant si la séance est en cours (ex: "19 min restantes")
  final String? timeRemainingText;

  /// Indique si la séance ou la tâche a été cochée/validée
  final bool isCompleted;

  /// Crée une instance de créneau d'emploi du temps.
  const ScheduleEntry({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.title,
    required this.subtitle,
    this.subjectKey,
    required this.type,
    required this.accentColor,
    required this.icon,
    this.isInProgress = false,
    this.timeRemainingText,
    this.isCompleted = false,
  });

  /// Crée une copie de l'entrée avec des propriétés modifiées.
  /// 
  /// @param isCompleted Nouvel état de validation du créneau.
  /// @return ScheduleEntry Nouvelle instance mise à jour.
  ScheduleEntry copyWith({
    bool? isCompleted,
  }) {
    return ScheduleEntry(
      id: id,
      startTime: startTime,
      endTime: endTime,
      title: title,
      subtitle: subtitle,
      subjectKey: subjectKey,
      type: type,
      accentColor: accentColor,
      icon: icon,
      isInProgress: isInProgress,
      timeRemainingText: timeRemainingText,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

/// Classe utilitaire pour récupérer les thèmes graphiques officiels des 9 matières et activités.
abstract class SubjectThemeHelper {
  /// Retourne la couleur principale associée à une matière ou un type d'événement.
  /// 
  /// @param subjectKey La clé textuelle de la matière (ex: 'math', 'ar', 'fr').
  /// @return Color La couleur d'accentuation officielle.
  static Color getColor(String? subjectKey, {ScheduleEntryType type = ScheduleEntryType.classPeriod}) {
    if (type == ScheduleEntryType.meeting) {
      return const Color(0xFF8E44AD); // Violet réunion
    }
    if (type == ScheduleEntryType.event) {
      return const Color(0xFFF39C12); // Orange événement
    }

    switch (subjectKey?.toLowerCase()) {
      case 'ar':
        return const Color(0xFF6C5CE7); // Arabe
      case 'fr':
        return const Color(0xFF4E9BF5); // Français
      case 'en':
        return const Color(0xFFFF5252); // Anglais
      case 'math':
        return const Color(0xFFFF7A59); // Maths
      case 'sci':
        return const Color(0xFF00B894); // Sciences
      case 'geo':
        return const Color(0xFFE67E22); // Géo / Hist
      case 'civ':
        return const Color(0xFF9B59B6); // Civique
      case 'isl':
        return const Color(0xFF1ABC9C); // Islamique
      case 'art':
        return const Color(0xFFE84393); // Sport & Art
      default:
        return const Color(0xFF6C5CE7);
    }
  }

  /// Retourne l'icône Material associée à une matière ou un type d'événement.
  /// 
  /// @param subjectKey La clé textuelle de la matière.
  /// @return IconData L'icône représentative.
  static IconData getIcon(String? subjectKey, {ScheduleEntryType type = ScheduleEntryType.classPeriod}) {
    if (type == ScheduleEntryType.meeting) {
      return Icons.groups_rounded;
    }
    if (type == ScheduleEntryType.event) {
      return Icons.event_available_rounded;
    }

    switch (subjectKey?.toLowerCase()) {
      case 'ar':
        return Icons.menu_book_rounded;
      case 'fr':
        return Icons.translate_rounded;
      case 'en':
        return Icons.language_rounded;
      case 'math':
        return Icons.calculate_rounded;
      case 'sci':
        return Icons.science_rounded;
      case 'geo':
        return Icons.public_rounded;
      case 'civ':
        return Icons.gavel_rounded;
      case 'isl':
        return Icons.mosque_rounded;
      case 'art':
        return Icons.palette_rounded;
      default:
        return Icons.school_rounded;
    }
  }
}
