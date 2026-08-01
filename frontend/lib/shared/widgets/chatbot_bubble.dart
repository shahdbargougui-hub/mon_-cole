import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';

/// Statut / mode actuel de l'Assistant IA
enum ChatbotMode { assistant, conseiller, antifraude }

/// Bulle de Chatbot 3D flottante et panneau de discussion interactif.
/// Présente en permanence en bas à droite de l'écran principal pour aider les utilisateurs.
class ChatbotBubble extends StatefulWidget {
  /// Mode initial de l'assistant (par défaut Assistant)
  final ChatbotMode initialMode;

  /// Crée une instance de [ChatbotBubble].
  const ChatbotBubble({
    super.key,
    this.initialMode = ChatbotMode.assistant,
  });

  @override
  State<ChatbotBubble> createState() => _ChatbotBubbleState();
}

class _ChatbotBubbleState extends State<ChatbotBubble> with SingleTickerProviderStateMixin {
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    // Micro-animation de flottement vertical perpétuel (±4px sine loop)
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -4.0, end: 4.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  /// Ouvre la feuille modale de discussion interactive avec le robot.
  void _openChatPanel(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ChatPanelSheet(initialMode: widget.initialMode),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _floatAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatAnimation.value),
          child: child,
        );
      },
      child: GestureDetector(
        onTap: () => _openChatPanel(context),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.brandPrimary,
            boxShadow: [
              BoxShadow(
                color: AppColors.brandPrimary.withOpacity(0.4),
                blurRadius: 16,
                offset: const Offset(0, 6),
              )
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(Icons.smart_toy_rounded, color: Colors.white, size: 30),
              Positioned(
                right: 2,
                top: 2,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.statusSuccess,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Feuille modale représentant le panneau de discussion complet avec le Chatbot.
class _ChatPanelSheet extends StatefulWidget {
  final ChatbotMode initialMode;
  const _ChatPanelSheet({required this.initialMode});

  @override
  State<_ChatPanelSheet> createState() => _ChatPanelSheetState();
}

class _ChatPanelSheetState extends State<_ChatPanelSheet> {
  final TextEditingController _inputController = TextEditingController();
  final List<Map<String, String>> _messages = [
    {
      'sender': 'bot',
      'text': 'Salut ! Je suis là pour t\'aider. Pose-moi une question sur l\'école ! 🤖'
    }
  ];

  /// Envoie le message saisi par l'utilisateur et simule la réponse automatique.
  void _sendMessage() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({'sender': 'user', 'text': text});
      _inputController.clear();
    });

    // Simulation de réponse automatique
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() {
        _messages.add({
          'sender': 'bot',
          'text': 'Bien reçu ! Voici la réponse automatique à votre demande concernant : "$text".'
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          /// Poignée supérieure et en-tête
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.brandPrimary.withOpacity(0.15),
                  child: const Icon(Icons.smart_toy_rounded, color: AppColors.brandPrimary),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Assistant IA — Mon École', style: AppTextStyles.h3),
                    Text('Toujours disponible', style: AppTextStyles.caption),
                  ],
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                )
              ],
            ),
          ),
          const Divider(height: 1),

          /// Zone de messages
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isBot = msg['sender'] == 'bot';
                return Align(
                  alignment: isBot ? Alignment.centerLeft : Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isBot ? AppColors.inputFill : AppColors.brandPrimary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      msg['text']!,
                      style: AppTextStyles.body.copyWith(
                        color: isBot ? AppColors.textPrimary : Colors.white,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          /// Champ de saisie
          Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              top: 8,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    decoration: const InputDecoration(
                      hintText: 'Posez votre question...',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send_rounded, color: AppColors.brandPrimary),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
