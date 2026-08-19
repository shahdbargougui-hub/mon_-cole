import 'package:flutter/material.dart';
import '../../shared/models/user_model.dart';
import '../profile/unified_profile_screen.dart';

/// Écran D10 : Profil Parent (ParentProfileScreen).
/// 
/// Affiche l'écran de profil complet pour les parents d'élèves, respectant
/// strictement la maquette de référence avec le sélecteur d'enfants et les pièces d'inscription.
class ParentProfileScreen extends StatelessWidget {
  /// Callback de retour vers l'accueil parent
  final VoidCallback? onBack;

  /// Callback déclenché lors de la déconnexion
  final VoidCallback? onLogout;

  /// Callback vers le Chatbot IA
  final VoidCallback? onNavigateToChatbot;

  /// Callback vers le dossier d'inscription des pièces
  final VoidCallback? onNavigateToInscription;

  const ParentProfileScreen({
    super.key,
    this.onBack,
    this.onLogout,
    this.onNavigateToChatbot,
    this.onNavigateToInscription,
  });

  @override
  Widget build(BuildContext context) {
    return UnifiedProfileScreen(
      role: UserRole.parent,
      onBack: onBack,
      onLogout: onLogout,
      onNavigateToChatbot: onNavigateToChatbot,
      onNavigateToInscription: onNavigateToInscription,
    );
  }
}
