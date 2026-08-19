import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import '../../core/theme/colors.dart';
import 'kids_icon.dart';

/// Définition d'un élément de navigation de la barre inférieure avec support SVG.
class CustomNavItem {
  final IconData icon;
  final String label;
  final KidsIconTheme colorTheme;
  final String? svgAsset;

  const CustomNavItem({
    required this.icon,
    required this.label,
    this.colorTheme = KidsIconTheme.purple,
    this.svgAsset,
  });
}

/// Barre de navigation inférieure ergonomique et animée avec support SVG.
class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback? onFabTap;
  final String? fabLabel;
  final IconData? fabIcon;
  final Color? fabColor;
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
    final isDark = AppColors.isDark(context);
    final activeColor = isDark ? const Color(0xFF818CF8) : const Color(0xFF7C3AED);

    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: activeColor.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: CurvedNavigationBar(
        index: currentIndex,
        height: 62,
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE0F2FE),
        buttonBackgroundColor: activeColor,
        backgroundColor: Colors.transparent,
        animationCurve: Curves.easeOutBack,
        animationDuration: const Duration(milliseconds: 350),
        items: items.asMap().entries.map((entry) {
          final idx = entry.key;
          final item = entry.value;
          final isSelected = idx == validIndex;
          final color = isSelected
              ? (isDark ? const Color(0xFF0F172A) : Colors.white)
              : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF6C5CE7));

          return Container(
            padding: const EdgeInsets.all(4),
            child: item.svgAsset != null
                ? SvgPicture.asset(
                    item.svgAsset!,
                    width: isSelected ? 26 : 22,
                    height: isSelected ? 26 : 22,
                    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                  )
                : Icon(
                    item.icon,
                    size: isSelected ? 28 : 24,
                    color: color,
                  ),
          );
        }).toList(),
        onTap: onTap,
      ),
    );
  }
}
