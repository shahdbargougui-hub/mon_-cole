import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/lottie_registry.dart';
import '../../core/theme/colors.dart';

/// URL Lottie CDN publiques pour les animations de messagerie (référencées dans AppLottieRegistry)
class LottieUrls {
  static const String typingDots = AppLottieRegistry.chatTypingDots;
  static const String sendPlane = AppLottieRegistry.chatMessageDelivered;
  static const String emptyBox = AppLottieRegistry.parentChatEmptyState;
  static const String loaderSpinner = AppLottieRegistry.parentScheduleSkeleton;
  static const String checkMark = AppLottieRegistry.otpSuccessCheckmark;
}

/// Widget réutilisable affichant l'indicateur de saisie animé "..." avec Lottie.
/// En cas d'absence de réseau, un fallback statique élégant à trois points animés est utilisé.
class LottieTypingIndicator extends StatelessWidget {
  final Color accentColor;

  /// Constructeur de [LottieTypingIndicator].
  /// 
  /// @param key Clé d'identification du widget.
  /// @param accentColor Couleur d'accentuation appliquée aux points si fallback statique.
  const LottieTypingIndicator({
    super.key,
    this.accentColor = const Color(0xFF7C4DFF),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.getSurfaceSecondary(context),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 36,
            height: 20,
            child: Lottie.network(
              LottieUrls.typingDots,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return _buildStaticFallback();
              },
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'En train d\'écrire...',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: AppColors.getTextSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  /// Génère le composant visuel de fallback statique si Lottie n'est pas accessible.
  /// 
  /// @return Widget Les trois points animés statiques.
  Widget _buildStaticFallback() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(
        3,
        (index) => Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: accentColor.withOpacity(0.6 + (index * 0.15)),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

/// Bouton d'envoi micro-interactif avec animation Lottie (avion de papier) au clic.
/// Bouton d'envoi micro-interactif ultra-professionnel (style Figma / Engineering UI).
/// Offre une animation fluide au survol/clic, une gestion propre des états actif/inactif
/// et un rendu visuel garantissant la visibilité permanente de l'icône d'envoi.
class LottieSendButton extends StatefulWidget {
  final VoidCallback onTap;
  final Color color;
  final bool enabled;

  /// Constructeur de [LottieSendButton].
  /// 
  /// @param onTap Fonction de rappel déclenchée lors de la validation d'envoi.
  /// @param color Couleur d'arrière-plan du bouton en accent rôle.
  /// @param enabled Indique si le bouton est actif (champ texte non vide).
  const LottieSendButton({
    super.key,
    required this.onTap,
    this.color = const Color(0xFF7C4DFF),
    this.enabled = true,
  });

  @override
  State<LottieSendButton> createState() => _LottieSendButtonState();
}

class _LottieSendButtonState extends State<LottieSendButton> with SingleTickerProviderStateMixin {
  late final AnimationController _scaleController;
  late final Animation<double> _sendTranslateAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    _sendTranslateAnimation = Tween<double>(begin: 0.0, end: -3.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  /// Gère l'action de clic et déclenche l'animation de propulsion de l'icône d'envoi.
  /// 
  /// @return void
  void _handleTap() {
    if (!widget.enabled) return;
    _scaleController.forward(from: 0).then((_) {
      if (mounted) {
        _scaleController.reverse();
      }
    });
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveColor = widget.enabled ? widget.color : const Color(0xFFE2E8F0);
    final iconColor = widget.enabled ? Colors.white : const Color(0xFF94A3B8);

    return GestureDetector(
      onTapDown: (_) => widget.enabled ? setState(() => _isPressed = true) : null,
      onTapUp: (_) => widget.enabled ? setState(() => _isPressed = false) : null,
      onTapCancel: () => widget.enabled ? setState(() => _isPressed = false) : null,
      onTap: _handleTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: widget.enabled
                ? LinearGradient(
                    colors: [
                      widget.color,
                      HSLColor.fromColor(widget.color).withLightness(
                        (HSLColor.fromColor(widget.color).lightness - 0.08).clamp(0.0, 1.0),
                      ).toColor(),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: widget.enabled ? null : effectiveColor,
            shape: BoxShape.circle,
            boxShadow: widget.enabled
                ? [
                    BoxShadow(
                      color: widget.color.withOpacity(0.38),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                      spreadRadius: 0,
                    ),
                  ]
                : [],
          ),
          child: Center(
            child: AnimatedBuilder(
              animation: _scaleController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(_sendTranslateAnimation.value, _sendTranslateAnimation.value),
                  child: Icon(
                    Icons.send_rounded,
                    color: iconColor,
                    size: 20,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Affiche une illustration Lottie centrée en cas d'état vide (aucune conversation ou fil vide).
class LottieEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final String? buttonLabel;
  final VoidCallback? onAction;

  /// Constructeur de [LottieEmptyState].
  /// 
  /// @param title Titre explicatif de l'état vide.
  /// @param message Sous-titre ou consigne pour l'utilisateur.
  /// @param buttonLabel Libellé du bouton d'action optionnel.
  /// @param onAction Action à exécuter au clic sur le bouton.
  const LottieEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.buttonLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 180,
              height: 180,
              child: Lottie.network(
                LottieUrls.emptyBox,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.getSurfaceSecondary(context),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.mark_unread_chat_alt_rounded,
                      size: 54,
                      color: AppColors.getTextSecondary(context),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.getTextPrimary(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.getTextSecondary(context),
                height: 1.4,
              ),
            ),
            if (buttonLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add_comment_rounded, size: 18),
                label: Text(buttonLabel!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.getRolePrimary(context),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  textStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Indicator Lottie affiché pendant le chargement des conversations ou des messages.
class LottieLoadingState extends StatelessWidget {
  final String label;

  /// Constructeur de [LottieLoadingState].
  /// 
  /// @param label Message indicatif de chargement.
  const LottieLoadingState({
    super.key,
    this.label = 'Chargement des messages...',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 100,
            height: 100,
            child: Lottie.network(
              LottieUrls.loaderSpinner,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return CircularProgressIndicator(
                  color: AppColors.getRolePrimary(context),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.getTextSecondary(context),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Icône de statut de message envoyé (en cours / distribué) avec transition Lottie.
class LottieSendingStatus extends StatelessWidget {
  final bool isSending;

  /// Constructeur de [LottieSendingStatus].
  /// 
  /// @param isSending Indique si le message est en cours de transmission.
  const LottieSendingStatus({
    super.key,
    required this.isSending,
  });

  @override
  Widget build(BuildContext context) {
    if (isSending) {
      return SizedBox(
        width: 14,
        height: 14,
        child: CircularProgressIndicator(
          strokeWidth: 1.8,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white.withOpacity(0.85)),
        ),
      );
    }

    return const Icon(
      Icons.done_all_rounded,
      size: 15,
      color: Colors.white70,
    );
  }
}
