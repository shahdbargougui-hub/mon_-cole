import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';

/// Carte flottante blanche réutilisable avec coins arrondis à 24px.
/// Peut accueillir une barre d'accent verticale à gauche pour indiquer un statut.
class CustomCard extends StatelessWidget {
  /// Contenu enfant de la carte
  final Widget child;

  /// Marges internes de la carte (padding)
  final EdgeInsetsGeometry padding;

  /// Couleur d'accentuation pour la barre verticale gauche (optionnelle)
  final Color? accentColor;

  /// Action exécutée au clic sur la carte (optionnel)
  final VoidCallback? onTap;

  /// Ombre personnalisée ou ombre par défaut
  final List<BoxShadow>? boxShadow;

  /// Rayon de courbure des angles (par défaut 24px)
  final double borderRadius;

  /// Crée une instance de [CustomCard].
  const CustomCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.accentColor,
    this.onTap,
    this.boxShadow,
    this.borderRadius = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    Widget content = Container(
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(borderRadius),
        border: isDark ? Border.all(color: AppColors.getBorder(context)) : null,
        boxShadow: boxShadow ??
            (isDark
                ? [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))]
                : [AppColors.cardShadow]),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: accentColor != null
                ? const EdgeInsets.only(left: 4.0)
                : EdgeInsets.zero,
            child: Padding(
              padding: padding,
              child: child,
            ),
          ),
          if (accentColor != null)
            Positioned(
              top: 0,
              bottom: 0,
              left: 0,
              child: Container(
                width: 4,
                color: accentColor,
              ),
            ),
        ],
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: content,
      );
    }

    return content;
  }
}
