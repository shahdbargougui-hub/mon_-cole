import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import 'kids_icon.dart';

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
/// Hauteur fixe : 100px — tous les enfants s'y inscrivent sans débordement.
class ChildAvatarSwitcher extends StatelessWidget {
  final List<ChildAvatarItem> children;
  final int selectedIndex;
  final ValueChanged<int> onChildSelected;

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
          final themeColor =
              index % 2 == 0 ? KidsIconTheme.purple : KidsIconTheme.pink;

          // Fixed outer width so the horizontal list never jitters.
          // The icon shrinks/grows inside but the column stays stable.
          return GestureDetector(
            onTap: () => onChildSelected(index),
            child: SizedBox(
              width: 72,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: isSelected ? 1.0 : 0.6,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Border ring drawn as a Container OUTSIDE the icon,
                    // using a fixed 66×66 box — no extra padding that grows.
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutBack,
                      width: 66,
                      height: 66,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(
                                color: const Color(0xFFFF8A50), width: 3)
                            : Border.all(
                                color: Colors.transparent, width: 3),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: const Color(0xFFFF8A50)
                                      .withOpacity(0.35),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      // Always same-size icon inside — no size jump
                      child: Center(
                        child: KidsIcon(
                          icon: Icons.face_rounded,
                          size: 54,
                          iconSize: 28,
                          colorTheme: themeColor,
                          isBubble: true,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Fixed-height text row — no star that shifts layout
                    SizedBox(
                      height: 20,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isSelected)
                            const Icon(Icons.star_rounded,
                                size: 12, color: Color(0xFFF1C40F)),
                          Flexible(
                            child: Text(
                              child.name,
                              style: AppTextStyles.caption.copyWith(
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: isSelected
                                    ? AppColors.brandPrimaryDark
                                    : AppColors.textSecondary,
                                fontSize: 13,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
