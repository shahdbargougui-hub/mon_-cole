import 'package:flutter/material.dart';
import '../chat/responsive_chat_view.dart';
import '../chat/models/chat_models.dart';

/// Écran C9 : Messagerie Enseignant (ProfMessagesScreen / Chat parents).
/// Intègre la messagerie à deux volets / vue mobile responsive avec modération IA et Lottie.
class TeacherMessagesScreen extends StatelessWidget {
  final VoidCallback? onBack;

  /// Crée une instance de [TeacherMessagesScreen].
  /// 
  /// @param onBack Callback de retour au menu principal.
  const TeacherMessagesScreen({super.key, this.onBack});

  @override
  Widget build(BuildContext context) {
    return ResponsiveChatView(
      role: ChatRole.professeur,
      onBackToHome: onBack,
    );
  }
}
