import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';
import 'lottie_feedback.dart';

/// Rôle : Composant d'état d'erreur (Error State Card) intégrant l'animation 2D LottieFeedback(state: FeedbackState.error).
/// Paramètres :
///   - [errorMessage] : Le message d'erreur détaillé.
///   - [onRetry] : Callback de réessai.
/// Retour : Un widget [Widget] sous forme de carte d'erreur animée.
/// Cas d'erreur / Effets de bord : Déclenche le callback [onRetry] au clic sur le bouton.
class ErrorStateCard extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;

  const ErrorStateCard({
    super.key,
    this.errorMessage = "Oups ! Impossible de charger les données. Vérifiez votre connexion Internet.",
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [AppColors.cardShadow],
        border: Border.all(color: AppColors.statusError.withOpacity(0.3), width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Animation Lottie 2D d'état d'erreur
          const LottieFeedback(
            state: FeedbackState.error,
            height: 100,
            width: 100,
          ),
          const SizedBox(height: 16),
          Text(
            'Erreur de Connexion ⚠️',
            style: AppTextStyles.h2.copyWith(color: AppColors.statusError),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            errorMessage,
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Réessayer',
            icon: Icons.refresh_rounded,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
