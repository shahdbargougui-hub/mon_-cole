import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../core/theme/colors.dart';

/// Rôle : Widget universel d'affichage d'animations Lottie locales (ou réseau) avec squelette de chargement et icône de secours.
///
/// Paramètres : 
///   - [url] : Le chemin d'accès de l'asset Lottie (ex: `assets/lottie/school.json`) ou URL réseau.
///   - [width] : Largeur du composant en pixels.
///   - [height] : Hauteur du composant en pixels.
///   - [fit] : Mode d'ajustement ([BoxFit]).
///   - [repeat] : Animation en boucle si vrai.
///   - [fallbackIcon] : Icône de secours.
///   - [fallbackColor] : Couleur de secours.
///
/// Retour : Un widget [Widget] sans décalage de mise en page (no layout shift).
/// Cas d'erreur / Effets de bord : Affiche [_buildFallbackWidget] si le fichier n'est pas chargé.
class AppNetworkLottie extends StatelessWidget {
  final String url;
  final double width;
  final double height;
  final BoxFit fit;
  final bool repeat;
  final IconData fallbackIcon;
  final Color? fallbackColor;

  const AppNetworkLottie({
    super.key,
    required this.url,
    this.width = 80.0,
    this.height = 80.0,
    this.fit = BoxFit.contain,
    this.repeat = true,
    this.fallbackIcon = Icons.auto_awesome_rounded,
    this.fallbackColor,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = fallbackColor ?? AppColors.brandPrimary;
    final isLocalAsset = url.startsWith('assets/');

    return SizedBox(
      width: width,
      height: height,
      child: isLocalAsset
          ? Lottie.asset(
              url,
              width: width,
              height: height,
              fit: fit,
              repeat: repeat,
              frameBuilder: (context, child, composition) {
                if (composition == null) {
                  return _buildLoadingSkeleton(context, themeColor);
                }
                return child;
              },
              errorBuilder: (context, error, stackTrace) {
                return _buildFallbackWidget(context, themeColor);
              },
            )
          : Lottie.network(
              url,
              width: width,
              height: height,
              fit: fit,
              repeat: repeat,
              frameBuilder: (context, child, composition) {
                if (composition == null) {
                  return _buildLoadingSkeleton(context, themeColor);
                }
                return child;
              },
              errorBuilder: (context, error, stackTrace) {
                return _buildFallbackWidget(context, themeColor);
              },
            ),
    );
  }

  /// Rôle : Génère un squelette de chargement aux dimensions exactes.
  /// Paramètres : [context] Contexte Flutter, [color] Couleur de la marque.
  /// Retour : Un widget [Widget] d'attente.
  Widget _buildLoadingSkeleton(BuildContext context, Color color) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: SizedBox(
          width: (width * 0.35).clamp(16.0, 32.0),
          height: (height * 0.35).clamp(16.0, 32.0),
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: color,
          ),
        ),
      ),
    );
  }

  /// Rôle : Rendre une icône statique de secours stylisée en cas d'erreur.
  /// Paramètres : [context] Contexte Flutter, [color] Couleur du thème.
  /// Retour : Un widget [Widget] avec icône.
  Widget _buildFallbackWidget(BuildContext context, Color color) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(
        fallbackIcon,
        size: (height * 0.45).clamp(16.0, 48.0),
        color: color,
      ),
    );
  }
}
