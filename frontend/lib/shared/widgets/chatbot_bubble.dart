import 'package:flutter/material.dart';
import '../../features/chatbot/chatbot_screen.dart';
import 'lottie_mascot.dart';

/// Enumération des modes du chatbot
enum ChatbotMode { assistant, conseiller, antifraude }

/// Rôle : Bulle flottante interactive du Chatbot 3D style "Messenger Chat Head" avec mascotte LottieMascot 3D.
/// Paramètres : 
///   - [initialMode] : Mode initial ([ChatbotMode]).
///   - [onTap] : Callback optionnel lors du tap.
/// Retour : Un widget [Widget] sous forme de bulle flottante overlay.
/// Cas d'erreur / Effets de bord : Gère le déplacement libre sur l'écran et l'effet d'aimant latéral.
class ChatbotBubble extends StatefulWidget {
  final ChatbotMode initialMode;
  final VoidCallback? onTap;

  const ChatbotBubble({
    super.key,
    this.initialMode = ChatbotMode.assistant,
    this.onTap,
  });

  @override
  State<ChatbotBubble> createState() => _ChatbotBubbleState();
}

class _ChatbotBubbleState extends State<ChatbotBubble>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;

  // Coordonnées absolues pour le déplacement libre style Messenger Chat Head
  double? _x;
  double? _y;
  bool _isDragging = false;
  double _totalDelta = 0.0;

  @override
  void initState() {
    super.initState();

    /// Micro-animation de respiration et flottement perpétuel (±4px)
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

  /// Ouvre l'interface du Chatbot IA en modale complète.
  void _openChatbot(BuildContext context) {
    if (widget.onTap != null) {
      widget.onTap!();
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.9,
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: const ChatbotScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    const bubbleSize = 66.0;

    // Initialisation de la position par défaut en bas à droite
    _x ??= screenSize.width - bubbleSize - 20;
    _y ??= screenSize.height - bubbleSize - 120;

    return Positioned(
      left: _x,
      top: _y,
      child: GestureDetector(
        onPanStart: (details) {
          setState(() {
            _isDragging = true;
            _totalDelta = 0.0;
          });
        },
        onPanUpdate: (details) {
          setState(() {
            _x = (_x! + details.delta.dx).clamp(12.0, screenSize.width - bubbleSize - 12.0);
            _y = (_y! + details.delta.dy).clamp(40.0, screenSize.height - bubbleSize - 80.0);
            _totalDelta += details.delta.distance;
          });
        },
        onPanEnd: (details) {
          setState(() {
            _isDragging = false;
            final middleX = screenSize.width / 2;
            if (_x! + (bubbleSize / 2) < middleX) {
              _x = 16.0; // Bord gauche
            } else {
              _x = screenSize.width - bubbleSize - 16.0; // Bord droit
            }
          });

          if (_totalDelta < 8.0) {
            _openChatbot(context);
          }
        },
        child: AnimatedBuilder(
          animation: _floatController,
          builder: (context, child) {
            final floatY = _isDragging ? 0.0 : _floatAnimation.value;
            final scale = _isDragging ? 1.18 : 1.0;

            return Transform.translate(
              offset: Offset(0, floatY),
              child: Transform.scale(
                scale: scale,
                child: child,
              ),
            );
          },
          child: Material(
            elevation: 12,
            shape: const CircleBorder(),
            shadowColor: const Color(0xFF8A2BE2).withOpacity(0.5),
            child: Container(
              width: bubbleSize,
              height: bubbleSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF8A2BE2), Color(0xFFA55AEA)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: _isDragging ? const Color(0xFFFFD700) : Colors.white,
                  width: _isDragging ? 3 : 2.5,
                ),
              ),
              child: const Padding(
                padding: EdgeInsets.all(2),
                // Mascotte Lottie 3D dans la bulle Messenger Chat Head
                child: LottieMascot(
                  state: MascotState.idle,
                  height: 52,
                  width: 52,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
