import 'package:flutter/material.dart';
import 'carnet_de_notes_screen.dart';

/// Point d'entrée pour l'écran Carnet de Notes de l'espace Enseignant [TeacherGradebookScreen].
/// Redirige vers la nouvelle implémentation redesignée [CarnetDeNotesScreen].
class TeacherGradebookScreen extends StatelessWidget {
  /// Callback exécuté lors du clic sur le bouton de retour.
  final VoidCallback? onBack;

  /// Identifiant optionnel de la classe.
  final String? classeId;

  /// Nom de la classe (ex: "5ème Année A").
  final String className;

  /// Matière assignée (ex: "Mathématiques").
  final String subjectName;

  /// Crée une instance de [TeacherGradebookScreen].
  const TeacherGradebookScreen({
    super.key,
    this.onBack,
    this.classeId,
    this.className = '5ème Année A',
    this.subjectName = 'Mathématiques',
  });

  @override
  Widget build(BuildContext context) {
    return CarnetDeNotesScreen(
      onBack: onBack,
      classeId: classeId,
      className: className,
      subjectName: subjectName,
    );
  }
}
