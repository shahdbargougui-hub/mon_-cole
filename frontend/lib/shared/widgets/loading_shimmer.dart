import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/colors.dart';

/// Composant squelette d'attente (Shimmer loading skeleton) pour les listes et cartes.
class LoadingShimmer extends StatelessWidget {
  /// Hauteur de la zone animée
  final double height;

  /// Largeur de la zone animée (par défaut 100%)
  final double width;

  /// Rayon de courbure des angles
  final double borderRadius;

  /// Crée une instance de [LoadingShimmer].
  const LoadingShimmer({
    super.key,
    required this.height,
    this.width = double.infinity,
    this.borderRadius = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.inputFill,
      highlightColor: Colors.white,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}
