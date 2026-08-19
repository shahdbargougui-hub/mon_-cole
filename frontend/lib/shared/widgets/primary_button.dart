import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import 'network_lottie.dart';

/// Bouton d'action principale (CTA) universel réutilisable dans toute l'application.
/// Arborant un dégradé orange chaud et une hauteur fixe de 52px.
class PrimaryButton extends StatefulWidget {
  /// Libellé affiché sur le bouton
  final String label;

  /// Fonction appelée lors du clic sur le bouton
  final VoidCallback? onPressed;

  /// Indique si une opération est en cours d'exécution (affiche un indicateur de chargement)
  final bool isLoading;

  /// Icône optionnelle affichée à gauche du texte
  final IconData? icon;

  /// Largeur personnalisée optionnelle (par défaut occupe toute la largeur)
  final double? width;

  /// Couleur de fond personnalisée (remplace le dégradé orange par défaut).
  final Color? backgroundColor;

  /// URL d'animation Lottie hébergée optionnelle affichée en état de chargement
  final String? loadingLottieUrl;

  /// Crée une instance de [PrimaryButton].
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.width,
    this.backgroundColor,
    this.loadingLottieUrl,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _isPressed = false;

  /// Gère l'événement d'enfoncement pour l'effet visuel d'échelle.
  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      setState(() => _isPressed = true);
    }
  }

  /// Réinitialise l'état d'enfoncement après le relâchement.
  void _handleTapUp(TapUpDetails details) {
    if (_isPressed) {
      setState(() => _isPressed = false);
    }
  }

  /// Annule l'effet d'enfoncement si le geste est interrompu.
  void _handleTapCancel() {
    if (_isPressed) {
      setState(() => _isPressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = widget.onPressed == null || widget.isLoading;

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: widget.isLoading ? null : widget.onPressed,
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: Container(
          width: widget.width ?? double.infinity,
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            gradient: isDisabled || widget.backgroundColor != null
                ? null
                : AppColors.accentCtaGradient,
            color: isDisabled
                ? const Color(0xFFE4E1F5)
                : widget.backgroundColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: isDisabled
                ? null
                : [
                    BoxShadow(
                      color: (widget.backgroundColor ?? AppColors.accentCtaEnd)
                          .withOpacity(0.35),
                      blurRadius: _isPressed ? 16 : 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Center(
            child: widget.isLoading
                ? (widget.loadingLottieUrl != null
                    ? AppNetworkLottie(
                        url: widget.loadingLottieUrl!,
                        width: 40,
                        height: 40,
                        fallbackIcon: Icons.sync_rounded,
                        fallbackColor: Colors.white,
                      )
                    : const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      ))
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.label,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: isDisabled ? const Color(0xFFB4AFCB) : Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
