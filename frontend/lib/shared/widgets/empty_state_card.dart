import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';
import 'lottie_feedback.dart';

/// Rôle : Composant d'état vide (Empty State Card) intégrant l'animation 2D LottieFeedback(state: FeedbackState.empty).
/// Paramètres : 
///   - [title] : Titre de l'état vide.
///   - [message] : Message explicatif.
///   - [icon] : Icône de secours optionnelle.
///   - [actionLabel] : Libellé du bouton d'action.
///   - [onAction] : Callback du bouton d'action.
/// Retour : Un widget [Widget] sous forme de carte d'état vide animée.
/// Cas d'erreur / Effets de bord : Aucun.
class EmptyStateCard extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateCard({
    super.key,
    this.title = "Aucun cours aujourd'hui ! ☀️",
    this.message = "Profitez-en pour réviser ou consulter le calendrier scolaire.",
    this.icon = Icons.event_available_rounded,
    this.actionLabel,
    this.onAction,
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
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Animation Lottie 2D d'état vide
          const LottieFeedback(
            state: FeedbackState.empty,
            height: 110,
            width: 110,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: AppTextStyles.h2.copyWith(color: AppColors.brandPrimaryDark),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 24),
            PrimaryButton(
              label: actionLabel!,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}
