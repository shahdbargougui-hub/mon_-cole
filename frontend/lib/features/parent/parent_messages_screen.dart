import 'package:flutter/material.dart';
import '../chat/responsive_chat_view.dart';
import '../chat/models/chat_models.dart';

/// Écran D8 : Messagerie Parent (ParentMessagesScreen).
/// Espace de discussion sécurisé entre le parent et les enseignants de l'enfant.
class ParentMessagesScreen extends StatelessWidget {
  final VoidCallback? onBack;
  final String? initialTeacher;

  /// Crée une instance de [ParentMessagesScreen].
  /// 
  /// @param onBack Callback de retour au menu principal.
  /// @param initialTeacher Nom de l'enseignant pré-sélectionné (optionnel).
  const ParentMessagesScreen({
    super.key,
    this.onBack,
    this.initialTeacher,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveChatView(
      role: ChatRole.parent,
      onBackToHome: onBack,
    );
  }
}
