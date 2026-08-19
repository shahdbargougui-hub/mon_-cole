import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';

/// Overlay de verrouillage (Flou + Cadenas) pour masquer du contenu non disponible.
/// Notamment utilisé dans la vue des bulletins d'notes avant la validation complète par tous les enseignants.
class LockedOverlayCard extends StatelessWidget {
  /// Widget de contenu flouté en arrière-plan
  final Widget child;

  /// Indique si le contenu doit être actuellement verrouillé
  final bool isLocked;

  /// Titre ou message explicatif du verrouillage
  final String lockMessage;

  /// Crée une instance de [LockedOverlayCard].
  const LockedOverlayCard({
    super.key,
    required this.child,
    this.isLocked = true,
    this.lockMessage = "Encore un peu de patience ! Les notes s'affichent dès que tous les professeurs ont terminé.",
  });

  @override
  Widget build(BuildContext context) {
    if (!isLocked) {
      return child;
    }

    return Stack(
      children: [
        /// Contenu d'origine
        child,

        /// Superposition de flou et de masque blanc à 55%
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                color: AppColors.surfaceOverlayLock,
                alignment: Alignment.center,
                padding: const EdgeInsets.all(24),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [AppColors.cardShadow],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.brandPrimary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lock_rounded,
                          size: 40,
                          color: AppColors.brandPrimaryDark,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Bulletin Verrouillé 🔒',
                        style: AppTextStyles.h2.copyWith(
                          color: AppColors.brandPrimaryDark,
                          fontSize: 18,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        lockMessage,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
