import 'package:flutter/material.dart';
import '../../shared/models/user_model.dart';
import '../profile/unified_profile_screen.dart';

/// Écran C11 : Profil & Paramètres Enseignant (TeacherProfileScreen).
/// 
/// Affiche l'écran de profil pour les professeurs, respectant strictement la
/// maquette de référence avec la matière enseignée, les statistiques de classe et la déconnexion.
class TeacherProfileScreen extends StatelessWidget {
  /// Callback déclenché lors de la déconnexion
  final VoidCallback? onLogout;

  /// Callback de retour vers l'accueil professeur
  final VoidCallback? onBack;

  /// Callback vers le Chatbot IA
  final VoidCallback? onNavigateToChatbot;

  const TeacherProfileScreen({
    super.key,
    this.onLogout,
    this.onBack,
    this.onNavigateToChatbot,
  });

  @override
  Widget build(BuildContext context) {
    return UnifiedProfileScreen(
      role: UserRole.professeur,
      onBack: onBack,
      onLogout: onLogout,
      onNavigateToChatbot: onNavigateToChatbot,
    );
  }
}
