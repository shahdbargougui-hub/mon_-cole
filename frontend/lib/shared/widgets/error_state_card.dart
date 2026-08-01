import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';

/// Composant E4 : État d'erreur (Error State Card avec bouton Réessayer).
/// Présente les échecs de connexion réseau ou de chargement de données avec un pattern de réessai clair.
class ErrorStateCard extends StatelessWidget {
  /// Message d'erreur affiché à l'utilisateur
  final String errorMessage;

  /// Callback exécuté pour réinstaller ou réessayer le chargement
  final VoidCallback onRetry;

  /// Crée une instance de [ErrorStateCard].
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
        boxShadow: [AppColors.cardShadow],
        border: Border.all(color: AppColors.statusError.withOpacity(0.3), width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.statusError.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.wifi_off_rounded, size: 44, color: AppColors.statusError),
          ),
          const SizedBox(height: 20),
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
