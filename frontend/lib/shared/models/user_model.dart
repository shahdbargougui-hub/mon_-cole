import 'package:flutter/material.dart';
import '../widgets/child_avatar_switcher.dart';

/// Énumération des rôles possibles pour un utilisateur dans l'application Mon École.
enum UserRole {
  /// Compte Parent d'élèves
  parent,

  /// Compte Enseignant / Professeur
  professeur,

  /// Compte Administrateur / Direction
  admin,
}

/// Modèle de données représentant le profil complet d'un utilisateur connecté.
/// 
/// Contient l'ensemble des informations d'identité, de contact, de scolarité
/// ou d'affectation pour les enseignants et les parents.
class UserModel {
  /// Identifiant unique de l'utilisateur (MongoDB ObjectId ou UUID)
  final String id;

  /// Nom de famille principal de l'utilisateur
  final String nom;

  /// Prénom principal de l'utilisateur
  final String prenom;

  /// Adresse e-mail officielle du compte
  final String email;

  /// Rôle officiel au sein de l'établissement
  final UserRole role;

  /// Numéro de téléphone de contact
  final String telephone;

  /// URL ou chemin local de la photo de profil
  final String photoProfil;

  // ── Champs spécifiques pour l'Enseignant ──────────────────────────────────
  /// Matière ou spécialité enseignée (ex. "Mathématiques", "Français")
  final String matiere;

  /// Liste textuelle des classes attribuées (ex. "5ème A, 6ème B, 4ème C")
  final String classes;

  // ── Champs spécifiques pour le Parent (Père & Mère) ────────────────────────
  /// Nom de famille du père
  final String nomPere;

  /// Prénom du père
  final String prenomPere;

  /// Téléphone direct du père
  final String telephonePere;

  /// Nom de famille de la mère
  final String nomMere;

  /// Prénom de la mère
  final String prenomMere;

  /// Téléphone direct de la mère
  final String telephoneMere;

  /// Ville de résidence
  final String ville;

  /// Adresse postale du domicile
  final String adresseDomicile;

  /// Coordonnées GPS du domicile (Latitude, Longitude)
  final String coordGPS;

  /// Chemin ou identifiant du dossier d'inscription de l'élève
  final String? dossierEleve;

  /// Liste des enfants rattachés au compte parent
  final List<ChildAvatarItem> children;

  /// Index de l'enfant actuellement sélectionné dans le sélecteur
  final int selectedChildIndex;

  /// Constructeur principal initialisant tous les champs du profil utilisateur.
  const UserModel({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.role,
    this.telephone = '',
    this.photoProfil = '',
    this.matiere = '',
    this.classes = '',
    this.nomPere = '',
    this.prenomPere = '',
    this.telephonePere = '',
    this.nomMere = '',
    this.prenomMere = '',
    this.telephoneMere = '',
    this.ville = 'Tunis',
    this.adresseDomicile = '',
    this.coordGPS = '',
    this.dossierEleve,
    this.children = const [],
    this.selectedChildIndex = 0,
  });

  /// Retourne le nom complet formaté et prêt à l'affichage.
  /// 
  /// @return String Le nom complet (ex. "Mme. Salma Ben Ali" ou "Nadia Ben Ammar").
  String get fullName {
    if (role == UserRole.professeur) {
      final titre = prenom.endsWith('a') || prenom.endsWith('e') ? 'Mme.' : 'M.';
      return '$titre $prenom $nom'.trim();
    }
    if (prenom.isNotEmpty || nom.isNotEmpty) {
      return '$prenom $nom'.trim();
    }
    if (prenomPere.isNotEmpty || nomPere.isNotEmpty) {
      return '$prenomPere $nomPere'.trim();
    }
    return email.split('@').first;
  }

  /// Retourne le libellé officiel du badge de rôle.
  /// 
  /// @return String Le texte du badge ("Professeur", "Parent" ou "Administrateur").
  String get roleBadgeLabel {
    switch (role) {
      case UserRole.professeur:
        return 'Professeur';
      case UserRole.parent:
        return 'Parent';
      case UserRole.admin:
        return 'Administrateur';
    }
  }

  /// Retourne la couleur de badge officielle selon le cahier des charges.
  /// 
  /// - Professeur : Violet (#8B63DA)
  /// - Parent : Indigo (#3C21B7)
  /// @return Color La couleur du badge.
  Color get roleBadgeColor {
    switch (role) {
      case UserRole.professeur:
        return const Color(0xFF8B63DA); // Violet officiel professeur
      case UserRole.parent:
        return const Color(0xFF3C21B7); // Indigo officiel parent
      case UserRole.admin:
        return const Color(0xFF2A1035);
    }
  }

  /// Retourne l'enfant actuellement actif dans l'espace parent.
  /// 
  /// @return ChildAvatarItem? L'enfant sélectionné ou null si la liste est vide.
  ChildAvatarItem? get activeChild {
    if (children.isEmpty) return null;
    if (selectedChildIndex >= 0 && selectedChildIndex < children.length) {
      return children[selectedChildIndex];
    }
    return children.first;
  }

  /// Crée une copie du profil en mettant à jour uniquement les champs spécifiés.
  /// 
  /// @param id Nouveau identifiant optionnel.
  /// @param nom Nouveau nom de famille.
  /// @param prenom Nouveau prénom.
  /// @param email Nouvelle adresse e-mail.
  /// @param role Nouveau rôle utilisateur.
  /// @param telephone Nouveau numéro de téléphone.
  /// @param photoProfil Nouvelle photo de profil.
  /// @param matiere Nouvelle spécialité d'enseignement.
  /// @param classes Nouvelles classes assignées.
  /// @param nomPere Nouveau nom du père.
  /// @param prenomPere Nouveau prénom du père.
  /// @param telephonePere Nouveau téléphone du père.
  /// @param nomMere Nouveau nom de la mère.
  /// @param prenomMere Nouveau prénom de la mère.
  /// @param telephoneMere Nouveau téléphone de la mère.
  /// @param ville Nouvelle ville de résidence.
  /// @param adresseDomicile Nouvelle adresse complète.
  /// @param coordGPS Nouvelles coordonnées GPS.
  /// @param dossierEleve Nouveau dossier élève.
  /// @param children Nouvelle liste d'enfants.
  /// @param selectedChildIndex Nouvel index d'enfant sélectionné.
  /// @return UserModel Une nouvelle instance mise à jour.
  UserModel copyWith({
    String? id,
    String? nom,
    String? prenom,
    String? email,
    UserRole? role,
    String? telephone,
    String? photoProfil,
    String? matiere,
    String? classes,
    String? nomPere,
    String? prenomPere,
    String? telephonePere,
    String? nomMere,
    String? prenomMere,
    String? telephoneMere,
    String? ville,
    String? adresseDomicile,
    String? coordGPS,
    String? dossierEleve,
    List<ChildAvatarItem>? children,
    int? selectedChildIndex,
  }) {
    return UserModel(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      email: email ?? this.email,
      role: role ?? this.role,
      telephone: telephone ?? this.telephone,
      photoProfil: photoProfil ?? this.photoProfil,
      matiere: matiere ?? this.matiere,
      classes: classes ?? this.classes,
      nomPere: nomPere ?? this.nomPere,
      prenomPere: prenomPere ?? this.prenomPere,
      telephonePere: telephonePere ?? this.telephonePere,
      nomMere: nomMere ?? this.nomMere,
      prenomMere: prenomMere ?? this.prenomMere,
      telephoneMere: telephoneMere ?? this.telephoneMere,
      ville: ville ?? this.ville,
      adresseDomicile: adresseDomicile ?? this.adresseDomicile,
      coordGPS: coordGPS ?? this.coordGPS,
      dossierEleve: dossierEleve ?? this.dossierEleve,
      children: children ?? this.children,
      selectedChildIndex: selectedChildIndex ?? this.selectedChildIndex,
    );
  }

  /// Convertit l'objet utilisateur en Map JSON pour la sauvegarde locale.
  /// 
  /// @return Map<String, dynamic> Les données sérialisées.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'role': role.name,
      'telephone': telephone,
      'photoProfil': photoProfil,
      'matiere': matiere,
      'classes': classes,
      'nomPere': nomPere,
      'prenomPere': prenomPere,
      'telephonePere': telephonePere,
      'nomMere': nomMere,
      'prenomMere': prenomMere,
      'telephoneMere': telephoneMere,
      'ville': ville,
      'adresseDomicile': adresseDomicile,
      'coordGPS': coordGPS,
      'dossierEleve': dossierEleve,
      'selectedChildIndex': selectedChildIndex,
    };
  }

  /// Instancie un [UserModel] à partir d'une Map de données JSON.
  /// 
  /// @param json La structure de données reçue de l'API ou du cache local.
  /// @return UserModel L'utilisateur instancié.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    UserRole roleEnum = UserRole.parent;
    if (json['role'] == 'professeur' || json['role'] == 'teacher') {
      roleEnum = UserRole.professeur;
    } else if (json['role'] == 'admin') {
      roleEnum = UserRole.admin;
    }

    return UserModel(
      id: json['id'] ?? json['_id'] ?? '',
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      email: json['email'] ?? '',
      role: roleEnum,
      telephone: json['telephone'] ?? '',
      photoProfil: json['photoProfil'] ?? '',
      matiere: json['matiere'] ?? '',
      classes: json['classes'] ?? '',
      nomPere: json['nomPere'] ?? '',
      prenomPere: json['prenomPere'] ?? '',
      telephonePere: json['telephonePere'] ?? '',
      nomMere: json['nomMere'] ?? '',
      prenomMere: json['prenomMere'] ?? '',
      telephoneMere: json['telephoneMere'] ?? '',
      ville: json['ville'] ?? 'Tunis',
      adresseDomicile: json['adresseDomicile'] ?? '',
      coordGPS: json['coordGPS'] ?? '',
      dossierEleve: json['dossierEleve'],
      selectedChildIndex: json['selectedChildIndex'] ?? 0,
    );
  }

  /// Données par défaut réalistes pour un profil Enseignant.
  static UserModel get mockTeacher => const UserModel(
        id: 'prof-01',
        nom: 'Ben Ali',
        prenom: 'Salma',
        email: 'salma.benali@ecole.tn',
        role: UserRole.professeur,
        telephone: '+216 98 765 432',
        photoProfil: 'assets/images/teacher.png',
        matiere: 'Mathématiques & Sciences',
        classes: '5ème A, 6ème B, 4ème C',
        ville: 'Tunis',
        adresseDomicile: 'Centre Urbain Nord, Tunis',
      );

  /// Données par défaut réalistes pour un profil Parent avec plusieurs enfants.
  static UserModel get mockParent => const UserModel(
        id: 'parent-01',
        nom: 'Ben Ammar',
        prenom: 'Nadia',
        email: 'nadia.ammar@gmail.com',
        role: UserRole.parent,
        telephone: '+216 22 345 678',
        photoProfil: 'assets/images/family.png',
        nomPere: 'Ben Ammar',
        prenomPere: 'Karim',
        telephonePere: '+216 98 123 456',
        nomMere: 'Ben Ammar',
        prenomMere: 'Nadia',
        telephoneMere: '+216 22 345 678',
        ville: 'Tunis',
        adresseDomicile: '12, Rue des Jasmins, Menzah 6, Tunis',
        coordGPS: '36.8378, 10.1554',
        selectedChildIndex: 0,
        children: [
          ChildAvatarItem(
            id: 'eleve-01',
            name: 'Youssef',
            classe: '5ème A',
            avatarUrl: 'assets/images/kid1.png',
          ),
          ChildAvatarItem(
            id: 'eleve-02',
            name: 'Amina',
            classe: '3ème B',
            avatarUrl: 'assets/images/mascot_girl.png',
          ),
        ],
      );
}
