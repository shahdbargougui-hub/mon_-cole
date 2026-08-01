import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';

/// Composant E4 : État vide (Empty State Card avec mascotte).
/// Affiche une illustration ludique et un message amical lorsqu'une liste ou vue est vide (ex: aucun cours aujourd'hui).
class EmptyStateCard extends StatelessWidget {
  /// Titre de l'état vide
  final String title;

  /// Description / Message explicatif
  final String message;

  /// Icône ou illustration représentative
  final IconData icon;

  /// Libellé du bouton d'action optionnel (ex: "Actualiser" ou "Ajouter")
  final String? actionLabel;

  /// Action exécutée au clic sur le bouton
  final VoidCallback? onAction;

  /// Crée une instance de [EmptyStateCard].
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
        boxShadow: [AppColors.cardShadow],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: AppColors.brandPrimary.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 48, color: AppColors.brandPrimary),
          ),
          const SizedBox(height: 20),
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
