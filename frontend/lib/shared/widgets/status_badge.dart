import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';

/// Type de statut prédéfini pour le badge.
enum StatusBadgeType { success, error, warning, info }

/// Badge de statut élégant avec fond pastel (15% opacité) et texte/icône (100% opacité).
class StatusBadge extends StatelessWidget {
  /// Texte libellé affiché dans le badge
  final String label;

  /// Type de statut (Succès, Erreur, Avertissement, Information)
  final StatusBadgeType? type;

  /// Couleur personnalisée si aucun type prédéfini n'est fourni
  final Color? customColor;

  /// Icône optionnelle affichée avant le texte
  final IconData? icon;

  /// Marges internes (padding)
  final EdgeInsetsGeometry padding;

  /// Crée une instance de [StatusBadge].
  const StatusBadge({
    super.key,
    required this.label,
    this.type,
    this.customColor,
    this.icon,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  });

  /// Calcule la couleur principale selon le type ou la couleur sur-mesure.
  Color _resolveColor() {
    if (customColor != null) return customColor!;
    switch (type) {
      case StatusBadgeType.success:
        return AppColors.statusSuccess;
      case StatusBadgeType.error:
        return AppColors.statusError;
      case StatusBadgeType.warning:
        return AppColors.statusWarning;
      case StatusBadgeType.info:
      default:
        return AppColors.statusInfo;
    }
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = _resolveColor();

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: baseColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: baseColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: baseColor,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
