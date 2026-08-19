import 'package:flutter/material.dart';

/// Modèle représentant un professeur et sa matière assignée au sein d'une classe.
///
/// Utilisé pour afficher l'équipe pédagogique dans la section horizontale
/// "Autres matières de la classe" du carnet de notes avec l'image d'illustration associée.
class SubjectTeacher {
  /// Identifiant unique de l'assignation ou de la matière.
  final String id;

  /// Nom officiel de la matière (ex: "Mathématiques", "Français", "Langue Arabe").
  final String subjectName;

  /// Nom complet de l'enseignant (ex: "M. Youssef Belhadj", "Mme. Amel Triki").
  final String teacherName;

  /// Chemin vers l'image d'illustration de la matière dans les assets (ex: 'assets/images/mathematique.jpeg').
  final String imageAsset;

  /// Icône Material de repli représentative de la discipline.
  final IconData icon;

  /// Couleur de départ du dégradé d'accent.
  final Color gradientStart;

  /// Couleur de fin du dégradé d'accent.
  final Color gradientEnd;

  /// Indique si cette carte correspond au professeur actuellement connecté.
  final bool isCurrentTeacher;

  /// Crée une nouvelle instance de [SubjectTeacher].
  ///
  /// - [id] : Identifiant unique.
  /// - [subjectName] : Nom de la matière.
  /// - [teacherName] : Nom de l'enseignant.
  /// - [imageAsset] : Chemin de l'image de la matière.
  /// - [icon] : Icône de secours.
  /// - [gradientStart] : Teinte initiale du dégradé.
  /// - [gradientEnd] : Teinte finale du dégradé.
  /// - [isCurrentTeacher] : Vrai si l'enseignant est l'utilisateur connecté.
  const SubjectTeacher({
    required this.id,
    required this.subjectName,
    required this.teacherName,
    required this.imageAsset,
    required this.icon,
    this.gradientStart = const Color(0xFF6366F1),
    this.gradientEnd = const Color(0xFF8B5CF6),
    this.isCurrentTeacher = false,
  });

  /// Calcule les initiales de l'enseignant pour l'avatar (ex: "AT" pour Amel Triki).
  String get teacherInitials {
    final clean = teacherName.replaceAll(RegExp(r'^(M\.|Mme\.|Dr\.)\s*'), '');
    final parts = clean.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'P';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  /// Construit une instance [SubjectTeacher] depuis un objet JSON.
  ///
  /// - [json] : Dictionnaire provenant de l'API Node.js.
  /// - [currentProfId] : Identifiant du professeur connecté pour marquer [isCurrentTeacher].
  factory SubjectTeacher.fromJson(Map<String, dynamic> json, {String? currentProfId}) {
    final String nomMatiere = json['nom']?.toString() ?? json['matiere']?.toString() ?? 'Matière';
    final profData = json['professeur'] is Map<String, dynamic> ? json['professeur'] : null;
    final String profId = profData?['_id']?.toString() ?? json['professeurId']?.toString() ?? '';
    final String profName = profData != null
        ? '${profData['prenom'] ?? ''} ${profData['nom'] ?? ''}'.trim()
        : (json['professeurNom']?.toString() ?? 'Professeur');

    // Résolution d'images, d'icônes et de couleurs adaptées selon le nom de la matière
    final config = resolveSubjectVisuals(nomMatiere);

    return SubjectTeacher(
      id: json['_id']?.toString() ?? UniqueKey().toString(),
      subjectName: nomMatiere,
      teacherName: profName.isNotEmpty ? profName : 'Enseignant',
      imageAsset: json['imageAsset']?.toString() ?? config.imageAsset,
      icon: config.icon,
      gradientStart: config.startColor,
      gradientEnd: config.endColor,
      isCurrentTeacher: currentProfId != null && currentProfId == profId,
    );
  }

  /// Convertit l'instance en JSON pour stockage ou transmission.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subjectName': subjectName,
      'teacherName': teacherName,
      'imageAsset': imageAsset,
      'isCurrentTeacher': isCurrentTeacher,
    };
  }

  /// Mappe le nom de la matière à son image d'illustration locale dans `assets/images/`.
  ///
  /// @param subjectName Le nom de la discipline scolaire.
  /// @return SubjectVisualConfig Configuration visuelle incluant le chemin de l'image, l'icône et les couleurs.
  static SubjectVisualConfig resolveSubjectVisuals(String subjectName) {
    final lower = subjectName.toLowerCase();
    if (lower.contains('math')) {
      return const SubjectVisualConfig(
        imageAsset: 'assets/images/mathematique.jpeg',
        icon: Icons.calculate_rounded,
        startColor: Color(0xFF6366F1),
        endColor: Color(0xFF8B5CF6),
      );
    } else if (lower.contains('français') || lower.contains('francais')) {
      return const SubjectVisualConfig(
        imageAsset: 'assets/images/french.jpeg',
        icon: Icons.auto_stories_rounded,
        startColor: Color(0xFFEC4899),
        endColor: Color(0xFFF43F5E),
      );
    } else if (lower.contains('arabe')) {
      return const SubjectVisualConfig(
        imageAsset: 'assets/images/arabe.jpeg',
        icon: Icons.menu_book_rounded,
        startColor: Color(0xFF0EA5E9),
        endColor: Color(0xFF3B82F6),
      );
    } else if (lower.contains('islam') || lower.contains('coran')) {
      return const SubjectVisualConfig(
        imageAsset: 'assets/images/islamique.jpeg',
        icon: Icons.mosque_rounded,
        startColor: Color(0xFF10B981),
        endColor: Color(0xFF059669),
      );
    } else if (lower.contains('science') || lower.contains('svt') || lower.contains('physique')) {
      return const SubjectVisualConfig(
        imageAsset: 'assets/images/scientifique.jpeg',
        icon: Icons.science_rounded,
        startColor: Color(0xFF14B8A6),
        endColor: Color(0xFF06B6D4),
      );
    } else if (lower.contains('hist') || lower.contains('géo') || lower.contains('geo')) {
      return const SubjectVisualConfig(
        imageAsset: 'assets/images/geographique.jpeg',
        icon: Icons.public_rounded,
        startColor: Color(0xFFF59E0B),
        endColor: Color(0xFFD97706),
      );
    } else if (lower.contains('anglais') || lower.contains('english')) {
      return const SubjectVisualConfig(
        imageAsset: 'assets/images/english.jpeg',
        icon: Icons.translate_rounded,
        startColor: Color(0xFF8B5CF6),
        endColor: Color(0xFFA855F7),
      );
    } else if (lower.contains('civique')) {
      return const SubjectVisualConfig(
        imageAsset: 'assets/images/civique.jpeg',
        icon: Icons.account_balance_rounded,
        startColor: Color(0xFF3B82F6),
        endColor: Color(0xFF1D4ED8),
      );
    } else if (lower.contains('sport') || lower.contains('eps') || lower.contains('art') || lower.contains('dessin')) {
      return const SubjectVisualConfig(
        imageAsset: 'assets/images/sport_and_art.jpeg',
        icon: Icons.sports_soccer_rounded,
        startColor: Color(0xFF10B981),
        endColor: Color(0xFF34D399),
      );
    }
    return const SubjectVisualConfig(
      imageAsset: 'assets/images/mathematique.jpeg',
      icon: Icons.school_rounded,
      startColor: Color(0xFF7C3AED),
      endColor: Color(0xFF9333EA),
    );
  }
}

/// Configuration visuelle pour les matières scolaires.
class SubjectVisualConfig {
  final String imageAsset;
  final IconData icon;
  final Color startColor;
  final Color endColor;

  const SubjectVisualConfig({
    required this.imageAsset,
    required this.icon,
    required this.startColor,
    required this.endColor,
  });
}
