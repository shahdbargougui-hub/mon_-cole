import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';

/// Sélecteur de rôle à capsule glissante animée.
/// Permet de basculer dynamiquement entre les espaces (ex: Parent / Enseignant) avec un glissement fluide du fond actif.
class RoleTogglePill extends StatelessWidget {
  /// Liste des options affichables dans la pilule
  final List<String> options;

  /// Index de l'option actuellement sélectionnée
  final int selectedIndex;

  /// Callback exécuté lorsqu'une nouvelle option est sélectionnée
  final ValueChanged<int> onChanged;

  /// Couleur d'accentuation optionnelle pour la sélection (par défaut couleur brandPrimaryDark)
  final Color? activeColor;

  /// Crée une instance de [RoleTogglePill].
  const RoleTogglePill({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveActiveColor = activeColor ?? AppColors.brandPrimaryDark;
    final int itemCount = options.length;

    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.borderLight, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(90, 70, 180, 0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = constraints.maxWidth / itemCount;

          return Stack(
            children: [
              /// Capsule de fond qui glisse d'une option à l'autre avec ressort
              AnimatedPositioned(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeInOutCubic,
                left: selectedIndex * itemWidth,
                width: itemWidth,
                top: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: effectiveActiveColor,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: effectiveActiveColor.withOpacity(0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),

              /// Rangée des textes d'options
              Row(
                children: List.generate(itemCount, (index) {
                  final isSelected = index == selectedIndex;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(index),
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: AppTextStyles.bodyMediumOf(context).copyWith(
                            color: isSelected
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                            fontSize: 14,
                          ),
                          child: Text(options[index]),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}
