import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';

/// Structure représentant un enfant pour le sélecteur d'avatar.
class ChildAvatarItem {
  final String id;
  final String name;
  final String classe;
  final String avatarUrl;

  const ChildAvatarItem({
    required this.id,
    required this.name,
    required this.classe,
    required this.avatarUrl,
  });
}

/// Carrousel horizontal de sélection d'enfant (Child Switcher).
/// Utilisé dans l'Espace Parent pour basculer facilement d'un enfant à l'autre.
class ChildAvatarSwitcher extends StatelessWidget {
  /// Liste des enfants à afficher
  final List<ChildAvatarItem> children;

  /// Index de l'enfant actuellement sélectionné
  final int selectedIndex;

  /// Callback exécuté lors du changement de sélection d'enfant
  final ValueChanged<int> onChildSelected;

  /// Crée une instance de [ChildAvatarSwitcher].
  const ChildAvatarSwitcher({
    super.key,
    required this.children,
    required this.selectedIndex,
    required this.onChildSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: children.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final child = children[index];
          final isSelected = index == selectedIndex;

          return GestureDetector(
            onTap: () => onChildSelected(index),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: isSelected ? 1.0 : 0.6,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutBack,
                    padding: EdgeInsets.all(isSelected ? 3 : 0),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(color: AppColors.brandPrimary, width: 3)
                          : null,
                    ),
                    child: CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.brandPrimary.withOpacity(0.15),
                      child: Text(
                        child.name.substring(0, 1).toUpperCase(),
                        style: AppTextStyles.h2.copyWith(
                          color: AppColors.brandPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    child.name,
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
