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
    Widget content = Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: boxShadow ?? [AppColors.cardShadow],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (accentColor != null)
              Container(
                width: 4,
                color: accentColor,
              ),
            Expanded(
              child: Padding(
                padding: padding,
                child: child,
              ),
            ),
          ],
        ),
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
