import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';

/// Item de la barre de navigation flottante
class CustomNavItem {
  final IconData icon;
  final String label;

  const CustomNavItem({required this.icon, required this.label});
}

/// Barre de navigation inférieure flottante en forme de pilule (Floating Bottom Nav).
/// Propose 4 items principaux et un bouton d'action central surélevé (FAB).
class CustomBottomNav extends StatelessWidget {
  /// Index de l'onglet actuellement actif
  final int currentIndex;

  /// Callback lors du changement d'onglet (0 à 3)
  final ValueChanged<int> onTap;

  /// Action sur le FAB central surélevé
  final VoidCallback onFabTap;

  /// Libellé du FAB central (ex: "Alerte", "Nouveau", "Chat")
  final String fabLabel;

  /// Icône du FAB central
  final IconData fabIcon;

  /// Couleur d'accent du FAB central (par défaut Orange CTA)
  final Color? fabColor;

  /// Items de navigation (exactement 4)
  final List<CustomNavItem> items;

  /// Crée une instance de [CustomBottomNav].
  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onFabTap,
    required this.fabLabel,
    required this.fabIcon,
    this.fabColor,
    required this.items,
  }) : assert(items.length == 4, "La barre de navigation requiert exactement 4 items.");

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none,
      children: [
        /// Barre flottante de fond (Pill container)
        Container(
          height: 64,
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(999),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(90, 70, 180, 0.12),
                blurRadius: 24,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0),
              _buildNavItem(1),
              const SizedBox(width: 48), // Espace réservé pour le FAB central
              _buildNavItem(2),
              _buildNavItem(3),
            ],
          ),
        ),

        /// Bouton central surélevé (FAB)
        Positioned(
          top: -12,
          child: GestureDetector(
            onTap: onFabTap,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: fabColor != null
                    ? null
                    : AppColors.accentCtaGradient,
                color: fabColor,
                boxShadow: [
                  BoxShadow(
                    color: (fabColor ?? AppColors.accentCtaEnd).withOpacity(0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(fabIcon, color: Colors.white, size: 28),
            ),
          ),
        ),
      ],
    );
  }

  /// Construit un élément individuel de la barre de navigation
  Widget _buildNavItem(int index) {
    final item = items[index];
    final isSelected = index == currentIndex;

    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandPrimary.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              item.icon,
              size: 22,
              color: isSelected ? AppColors.brandPrimary : AppColors.textSecondary,
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Text(
                item.label,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.brandPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
