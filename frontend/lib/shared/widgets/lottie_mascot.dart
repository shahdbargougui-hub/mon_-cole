import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/lottie_registry.dart';
import 'network_lottie.dart';

/// Enumération des états d'animation du Robot Mascotte 3D pour le Chatbot IA.
enum MascotState {
  idle,
  listening,
  thinking,
  speaking,
  happy,
}

/// Rôle : Widget réutilisable affichant la mascotte Robot 3D animée via le fichier local robot.json.
class LottieMascot extends StatelessWidget {
  final MascotState state;
  final double height;
  final double width;
  final BoxFit fit;

  const LottieMascot({
    super.key,
    required this.state,
    this.height = 160.0,
    this.width = 160.0,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    return AppNetworkLottie(
      url: AppLottieRegistry.robot,
      width: width,
      height: height,
      fit: fit,
      fallbackIcon: Icons.smart_toy_rounded,
      fallbackColor: AppColors.brandPrimary,
    );
  }
}
