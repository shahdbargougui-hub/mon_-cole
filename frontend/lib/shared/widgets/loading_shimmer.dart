import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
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

/// Écran / Widget d'attente ludique avec animation Lottie (Loading.json)
class KidsLottieLoading extends StatelessWidget {
  final String? message;

  const KidsLottieLoading({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            'assets/lottie/Loading.json',
            width: 140,
            height: 140,
            fit: BoxFit.contain,
          ),
          if (message != null) ...[
            const SizedBox(height: 12),
            Text(
              message!,
              style: const TextStyle(
                fontFamily: 'Baloo2',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.brandPrimaryDark,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
