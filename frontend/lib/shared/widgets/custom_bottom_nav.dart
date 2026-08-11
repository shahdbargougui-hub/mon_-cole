import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'kids_icon.dart';

/// Item de la barre de navigation ludique pour enfants
class CustomNavItem {
  final IconData icon;
  final String label;
  final KidsIconTheme colorTheme;

  const CustomNavItem({
    required this.icon,
    required this.label,
    this.colorTheme = KidsIconTheme.purple,
  });
}

/// Barre de navigation inférieure préconstruite (CurvedNavigationBar) style Kids.
/// Intègre une animation fluide de vague, des couleurs vives et un style ludique.
class CustomBottomNav extends StatelessWidget {
  /// Index de l'onglet actuellement actif
  final int currentIndex;

  /// Callback lors du changement d'onglet
  final ValueChanged<int> onTap;

  /// Action optionnelle sur le bouton central
  final VoidCallback? onFabTap;

  /// Libellé optionnel du bouton central
  final String? fabLabel;

  /// Icône optionnelle du bouton central
  final IconData? fabIcon;

  /// Couleur optionnelle
  final Color? fabColor;

  /// Items de navigation
  final List<CustomNavItem> items;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.onFabTap,
    this.fabLabel,
    this.fabIcon,
    this.fabColor,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final validIndex = currentIndex.clamp(0, items.isNotEmpty ? items.length - 1 : 0);
    final activeItem = items.isNotEmpty ? items[validIndex] : null;
    final activeColor = activeItem != null ? _getThemeColor(activeItem.colorTheme) : const Color(0xFF8E44AD);

    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C5CE7).withOpacity(0.16),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: CurvedNavigationBar(
        index: currentIndex,
        height: 62,
        color: const Color.fromARGB(255, 90, 144, 175),
        buttonBackgroundColor: activeColor,
        backgroundColor: Colors.transparent,
        animationCurve: Curves.easeOutBack,
        animationDuration: const Duration(milliseconds: 350),
        items: items.asMap().entries.map((entry) {
          final idx = entry.key;
          final item = entry.value;
          final isSelected = idx == validIndex;

          return Container(
            padding: const EdgeInsets.all(4),
            child: Icon(
              item.icon,
              size: isSelected ? 28 : 24,
              color: isSelected ? Colors.white : _getThemeColor(item.colorTheme),
            ),
          );
        }).toList(),
        onTap: onTap,
      ),
    );
  }



  Color _getThemeColor(KidsIconTheme theme) {
    switch (theme) {
      case KidsIconTheme.purple:
        return const Color(0xFF8E44AD);
      case KidsIconTheme.pink:
        return const Color(0xFFFF5252);
      case KidsIconTheme.blue:
        return const Color(0xFF2980B9);
      case KidsIconTheme.orange:
        return const Color(0xFFE67E22);
      case KidsIconTheme.green:
        return const Color(0xFF2ECC71);
      case KidsIconTheme.yellow:
        return const Color(0xFFF1C40F);
      case KidsIconTheme.teal:
        return const Color(0xFF1ABC9C);
      case KidsIconTheme.red:
        return const Color(0xFFE74C3C);
    }
  }
}
