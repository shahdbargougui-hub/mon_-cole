import 'package:flutter/material.dart';

/// Modèle de données représentant la note d'un élève pour une matière et un trimestre donnés.
///
/// Ce modèle permet de manipuler les informations de l'élève, sa note sur 20, son coefficient,
/// ainsi que les calculs de progression et les indicateurs colorimétriques de performance.
class StudentGrade {
  /// Identifiant unique de la note en base de données.
  final String? id;

  /// Identifiant de l'élève (référence backend MongoDB).
  final String eleveId;

  /// Nom de famille de l'élève.
  final String nom;

  /// Prénom de l'élève.
  final String prenom;

  /// Valeur de la note actuelle (sur [noteMax]), nullable si pas encore noté.
  final double? grade;

  /// Barème maximal de la note (par défaut 20.0).
  final double noteMax;

  /// Coefficient de la note dans la moyenne.
  final double coefficient;

  /// Remarque ou appréciation pédagogique pour l'élève.
  final String? remarque;

  /// URL de la photo de profil de l'élève (optionnel).
  final String? avatarUrl;

  /// Genre de l'élève ('M' ou 'F') pour l'avatar personnalisé.
  final String? genre;

  /// Liste des deux couleurs du dégradé de l'avatar.
  final List<Color> gradientColors;

  /// Crée une nouvelle instance de [StudentGrade].
  ///
  /// - [id] : Identifiant unique de la note.
  /// - [eleveId] : Identifiant unique de l'élève.
  /// - [nom] : Nom de famille de l'élève.
  /// - [prenom] : Prénom de l'élève.
  /// - [grade] : Note attribuée (ex: 16.5).
  /// - [noteMax] : Note maximale possible (défaut: 20.0).
  /// - [coefficient] : Poids de l'évaluation (défaut: 1.0).
  /// - [remarque] : Appréciation du professeur.
  /// - [avatarUrl] : URL de la photo de profil.
  /// - [genre] : Genre de l'élève.
  /// - [gradientColors] : Couleurs d'arrière-plan pour l'avatar.
  const StudentGrade({
    this.id,
    required this.eleveId,
    required this.nom,
    required this.prenom,
    this.grade,
    this.noteMax = 20.0,
    this.coefficient = 1.0,
    this.remarque,
    this.avatarUrl,
    this.genre,
    this.gradientColors = const [Color(0xFF8B5CF6), Color(0xFF6366F1)],
  });

  /// Retourne le nom complet formaté de l'élève (Prénom Nom).
  String get nomComplet => '$prenom $nom';

  /// Calcule les initiales de l'élève (ex: "YA" pour Youssef Ammar).
  String get initiales {
    final String p = prenom.isNotEmpty ? prenom[0].toUpperCase() : '';
    final String n = nom.isNotEmpty ? nom[0].toUpperCase() : '';
    return '$p$n';
  }

  /// Calcule le ratio de la note ramené entre 0.0 et 1.0 pour la barre de progression.
  ///
  /// Retourne 0.0 si la note n'est pas renseignée ou négative.
  double get progressRatio {
    if (grade == null || noteMax <= 0) return 0.0;
    final double ratio = grade! / noteMax;
    return ratio.clamp(0.0, 1.0);
  }

  /// Retourne la couleur sémantique officielle selon le barème :
  /// - Vert (#10B981) pour une note >= 16
  /// - Orange (#F59E0B) pour une note entre 10 et 15.99
  /// - Rouge (#EF4444) pour une note < 10
  /// - Gris (#94A3B8) si aucune note n'est saisie
  Color get scoreColor {
    if (grade == null) return const Color(0xFF94A3B8);
    if (grade! >= 16.0) return const Color(0xFF10B981);
    if (grade! >= 10.0) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  /// Retourne le texte lisible de la note (ex: "16.5" ou vide si non noté).
  String get gradeString {
    if (grade == null) return '';
    // Supprimer les zéros inutiles (ex: 16.0 -> 16 ou 16.5)
    return grade! % 1 == 0 ? grade!.toInt().toString() : grade!.toStringAsFixed(1);
  }

  /// Crée une copie de l'objet avec des valeurs potentiellement modifiées.
  ///
  /// Permet de mettre à jour la note ou la remarque sans muter l'état directement.
  StudentGrade copyWith({
    String? id,
    String? eleveId,
    String? nom,
    String? prenom,
    double? grade,
    bool clearGrade = false,
    double? noteMax,
    double? coefficient,
    String? remarque,
    String? avatarUrl,
    String? genre,
    List<Color>? gradientColors,
  }) {
    return StudentGrade(
      id: id ?? this.id,
      eleveId: eleveId ?? this.eleveId,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      grade: clearGrade ? null : (grade ?? this.grade),
      noteMax: noteMax ?? this.noteMax,
      coefficient: coefficient ?? this.coefficient,
      remarque: remarque ?? this.remarque,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      genre: genre ?? this.genre,
      gradientColors: gradientColors ?? this.gradientColors,
    );
  }

  /// Construit une instance [StudentGrade] à partir d'un format JSON reçu de l'API Node.js.
  ///
  /// - [json] : Dictionnaire contenant les champs de l'API backend.
  factory StudentGrade.fromJson(Map<String, dynamic> json) {
    // Extraction de l'élève (populé ou sous forme d'objet)
    final eleveData = json['eleve'] is Map<String, dynamic> ? json['eleve'] : json;

    final String nom = eleveData['nom']?.toString() ?? '';
    final String prenom = eleveData['prenom']?.toString() ?? '';
    final String eleveId = eleveData['_id']?.toString() ?? json['eleveId']?.toString() ?? '';

    // Détermination dynamique des dégradés selon le nom pour variété visuelle
    final List<List<Color>> palettes = [
      [const Color(0xFF8B5CF6), const Color(0xFF6366F1)], // Violet / Indigo
      [const Color(0xFFEC4899), const Color(0xFFF43F5E)], // Rose / Corail
      [const Color(0xFF06B6D4), const Color(0xFF3B82F6)], // Cyan / Bleu
      [const Color(0xFF10B981), const Color(0xFF059669)], // Vert Émeraude
      [const Color(0xFFF59E0B), const Color(0xFFD97706)], // Ambre / Orange
      [const Color(0xFF6366F1), const Color(0xFF8B5CF6)], // Indigo
      [const Color(0xFF14B8A6), const Color(0xFF0D9488)], // Sarcelle
    ];
    final int hash = (nom + prenom).codeUnits.fold(0, (prev, elem) => prev + elem);
    final List<Color> chosenGradient = palettes[hash % palettes.length];

    double? parsedGrade;
    if (json['valeur'] != null) {
      parsedGrade = double.tryParse(json['valeur'].toString());
    } else if (json['grade'] != null) {
      parsedGrade = double.tryParse(json['grade'].toString());
    }

    return StudentGrade(
      id: json['_id']?.toString(),
      eleveId: eleveId,
      nom: nom,
      prenom: prenom,
      grade: parsedGrade,
      noteMax: double.tryParse(json['noteMax']?.toString() ?? '') ?? 20.0,
      coefficient: double.tryParse(json['coefficient']?.toString() ?? '') ?? 1.0,
      remarque: json['remarque']?.toString(),
      avatarUrl: eleveData['photo']?.toString() ?? eleveData['avatarUrl']?.toString(),
      genre: eleveData['genre']?.toString(),
      gradientColors: chosenGradient,
    );
  }

  /// Convertit l'instance en objet JSON sérialisable pour transmission à l'API Node.js.
  ///
  /// Retourne une `Map<String, dynamic>` avec les clés attendues par le backend.
  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'eleveId': eleveId,
      'valeur': grade,
      'noteMax': noteMax,
      'coefficient': coefficient,
      if (remarque != null) 'remarque': remarque,
    };
  }
}
