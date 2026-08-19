import 'package:flutter/foundation.dart';

/// Statut de présence d'un élève pour une séance donnée.
enum AttendanceStatus {
  /// L'élève est présent au cours.
  present,

  /// L'élève est arrivé en retard au cours.
  retard,

  /// L'élève est absent du cours.
  absent,
}

/// Modèle de données représentant un élève et son état de présence pour l'appel numérique.
/// 
/// Utilisé dans l'écran de saisie des absences du professeur pour stocker l'identifiant,
/// le nom complet, l'initiale pour l'avatar et l'état de pointage actuel.
@immutable
class StudentAttendanceModel {
  /// Identifiant unique de l'élève en base de données (MongoDB ObjectId ou UUID).
  final String id;

  /// Nom de famille de l'élève.
  final String nom;

  /// Prénom de l'élève.
  final String prenom;

  /// Statut de présence sélectionné pour la séance courante.
  final AttendanceStatus status;

  /// URL optionnelle de la photo ou de l'avatar de l'élève.
  final String? avatarUrl;

  /// Matricule scolaire ou identifiant interne de l'élève.
  final String? matricule;

  /// Remarque ou motif éventuel saisi par l'enseignant.
  final String? remarque;

  /// Constructeur principal pour initialiser une instance de [StudentAttendanceModel].
  /// 
  /// @param id L'identifiant unique de l'élève.
  /// @param nom Le nom de famille.
  /// @param prenom Le prénom de l'élève.
  /// @param status Le statut de présence (par défaut [AttendanceStatus.present]).
  /// @param avatarUrl L'URL optionnelle de la photo.
  /// @param matricule Le numéro de matricule optionnel.
  /// @param remarque Remarque textuelle sur la présence.
  const StudentAttendanceModel({
    required this.id,
    required this.nom,
    required this.prenom,
    this.status = AttendanceStatus.present,
    this.avatarUrl,
    this.matricule,
    this.remarque,
  });

  /// Retourne le nom complet formaté de l'élève (Prénom Nom).
  /// 
  /// @return String Le nom complet concaténé.
  String get fullName => '$prenom $nom'.trim();

  /// Retourne l'initiale majuscule du prénom pour l'avatar circulaire gris.
  /// 
  /// Si le prénom est vide, utilise la première lettre du nom ou 'E' par défaut.
  /// @return String La première lettre en majuscule.
  String get initial {
    if (prenom.trim().isNotEmpty) {
      return prenom.trim()[0].toUpperCase();
    }
    if (nom.trim().isNotEmpty) {
      return nom.trim()[0].toUpperCase();
    }
    return 'E';
  }

  /// Crée une copie de l'objet avec des valeurs modifiées.
  /// 
  /// @param id Nouvel identifiant éventuel.
  /// @param nom Nouveau nom éventuel.
  /// @param prenom Nouveau prénom éventuel.
  /// @param status Nouveau statut de présence.
  /// @param avatarUrl Nouvelle URL d'avatar.
  /// @param matricule Nouveau matricule.
  /// @param remarque Nouvelle remarque.
  /// @return StudentAttendanceModel Nouvelle instance mise à jour.
  StudentAttendanceModel copyWith({
    String? id,
    String? nom,
    String? prenom,
    AttendanceStatus? status,
    String? avatarUrl,
    String? matricule,
    String? remarque,
  }) {
    return StudentAttendanceModel(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      status: status ?? this.status,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      matricule: matricule ?? this.matricule,
      remarque: remarque ?? this.remarque,
    );
  }

  /// Convertit un objet JSON issu de l'API backend en instance de [StudentAttendanceModel].
  /// 
  /// @param json Le dictionnaire de données JSON de l'élève.
  /// @return StudentAttendanceModel L'instance instanciée depuis le JSON.
  factory StudentAttendanceModel.fromJson(Map<String, dynamic> json) {
    AttendanceStatus parsedStatus = AttendanceStatus.present;
    final statusStr = json['status']?.toString().toLowerCase() ?? '';
    if (statusStr == 'retard' || statusStr == 'late') {
      parsedStatus = AttendanceStatus.retard;
    } else if (statusStr == 'absent' || statusStr == 'absence') {
      parsedStatus = AttendanceStatus.absent;
    }

    return StudentAttendanceModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      nom: (json['nom'] ?? '').toString(),
      prenom: (json['prenom'] ?? '').toString(),
      status: parsedStatus,
      avatarUrl: json['photo']?.toString() ?? json['avatarUrl']?.toString(),
      matricule: json['matricule']?.toString(),
      remarque: json['remarque']?.toString(),
    );
  }

  /// Convertit l'instance en objet JSON pour la transmission réseau.
  /// 
  /// @return Map<String, dynamic> Dictionnaire de données sérialisé.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'status': status.name,
      'avatarUrl': avatarUrl,
      'matricule': matricule,
      'remarque': remarque,
    };
  }

  /// Fournit une liste d'élèves de démonstration pour une classe spécifique.
  /// 
  /// Permet d'alimenter la vue de manière fluide lorsque le serveur est hors-ligne
  /// ou lors de tests unitaires locaux.
  /// @param className Le nom de la classe ciblée.
  /// @return List<StudentAttendanceModel> Liste d'élèves pré-remplie.
  static List<StudentAttendanceModel> getMockStudentsForClass(String className) {
    return const [
      StudentAttendanceModel(
        id: 'eleve_01',
        prenom: 'Youssef',
        nom: 'Ben Ammar',
        status: AttendanceStatus.present,
      ),
      StudentAttendanceModel(
        id: 'eleve_02',
        prenom: 'Amina',
        nom: 'Triki',
        status: AttendanceStatus.present,
      ),
      StudentAttendanceModel(
        id: 'eleve_03',
        prenom: 'Mohamed',
        nom: 'Karray',
        status: AttendanceStatus.retard,
      ),
      StudentAttendanceModel(
        id: 'eleve_04',
        prenom: 'Sarra',
        nom: 'Dridi',
        status: AttendanceStatus.absent,
      ),
      StudentAttendanceModel(
        id: 'eleve_05',
        prenom: 'Omar',
        nom: 'Gharbi',
        status: AttendanceStatus.present,
      ),
      StudentAttendanceModel(
        id: 'eleve_06',
        prenom: 'Nour',
        nom: 'Trabelsi',
        status: AttendanceStatus.present,
      ),
      StudentAttendanceModel(
        id: 'eleve_07',
        prenom: 'Rayen',
        nom: 'Bouazizi',
        status: AttendanceStatus.present,
      ),
      StudentAttendanceModel(
        id: 'eleve_08',
        prenom: 'Mariem',
        nom: 'Chakroun',
        status: AttendanceStatus.present,
      ),
    ];
  }
}
