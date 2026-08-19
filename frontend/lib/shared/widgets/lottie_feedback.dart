import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../core/theme/colors.dart';

/// Enumération des états d'animation 2D pour les retours d'expérience utilisateur (UI Feedback).
enum FeedbackState {
  /// Indicateur de chargement / attente
  loading,

  /// Confirmation de succès / validation
  success,

  /// Alerte d'erreur / échec de connexion
  error,

  /// État vide (Empty State / aucune donnée)
  empty,

  /// Écran d'accueil / bienvenue / onboarding
  welcome,
}

/// Rôle : Widget réutilisable gérant les animations 2D Lottie.network() pour les retours UI (Loading, Success, Error, Empty, Welcome).
/// Paramètres :
///   - [state] : L'état visuel désiré ([FeedbackState]).
///   - [height] : Hauteur d'affichage (par défaut 120.0).
///   - [width] : Largeur d'affichage (par défaut 120.0).
///   - [fit] : Mode d'ajustement ([BoxFit]).
/// Retour : Un widget [Widget] réactif gérant l'affichage Lottie 2D, le chargement et le repli.
/// Cas d'erreur / Effets de bord : Bascule automatiquement sur des icônes thématiques statiques en cas d'erreur réseau ou hors-ligne.
class LottieFeedback extends StatelessWidget {
  final FeedbackState state;
  final double height;
  final double width;
  final BoxFit fit;

  const LottieFeedback({
    super.key,
    required this.state,
    this.height = 120.0,
    this.width = 120.0,
    this.fit = BoxFit.contain,
  });

  /// Map des URLs Lottie 2D hébergées pour chaque état d'interface
  static const Map<FeedbackState, String> _feedbackUrls = {
    FeedbackState.loading:
        'https://assets9.lottiefiles.com/packages/lf20_p8bfn5to.json',
    FeedbackState.success:
        'https://assets10.lottiefiles.com/packages/lf20_7W2g9m.json',
    FeedbackState.error:
        'https://assets10.lottiefiles.com/packages/lf20_TkwY97.json',
    FeedbackState.empty:
        'https://assets7.lottiefiles.com/packages/lf20_dmw3w0vg.json',
    FeedbackState.welcome:
        'https://assets5.lottiefiles.com/packages/lf20_1pxqjqps.json',
  };

  /// Fallback CDN secondaire pour la résilience
  static const Map<FeedbackState, String> _fallbackUrls = {
    FeedbackState.loading: 'https://assets2.lottiefiles.com/packages/lf20_a2chheef.json',
    FeedbackState.success: 'https://assets9.lottiefiles.com/packages/lf20_pqn4625x.json',
    FeedbackState.error: 'https://assets1.lottiefiles.com/packages/lf20_kks4p5wg.json',
    FeedbackState.empty: 'https://assets10.lottiefiles.com/packages/lf20_qqpyplpt.json',
    FeedbackState.welcome: 'https://assets5.lottiefiles.com/packages/lf20_1pxqjqps.json',
  };

  /// Obtenir l'icône statique de secours selon l'état
  IconData get _fallbackIcon {
    switch (state) {
      case FeedbackState.loading:
        return Icons.sync_rounded;
      case FeedbackState.success:
        return Icons.check_circle_rounded;
      case FeedbackState.error:
        return Icons.error_outline_rounded;
      case FeedbackState.empty:
        return Icons.folder_open_rounded;
      case FeedbackState.welcome:
        return Icons.auto_awesome_rounded;
    }
  }

  /// Obtenir la couleur thématique associée à l'état
  Color get _feedbackColor {
    switch (state) {
      case FeedbackState.loading:
        return AppColors.brandPrimary;
      case FeedbackState.success:
        return AppColors.statusSuccess;
      case FeedbackState.error:
        return AppColors.statusError;
      case FeedbackState.empty:
        return AppColors.textSecondary;
      case FeedbackState.welcome:
        return const Color(0xFF6C5CE7);
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = _feedbackUrls[state] ?? _feedbackUrls[FeedbackState.loading]!;

    return SizedBox(
      height: height,
      width: width,
      child: Lottie.network(
        url,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          final fallbackUrl = _fallbackUrls[state]!;
          return Lottie.network(
            fallbackUrl,
            fit: fit,
            errorBuilder: (context, error2, stackTrace2) {
              return _buildStaticFallback(context);
            },
          );
        },
        frameBuilder: (context, child, composition) {
          if (composition == null) {
            return _buildLoadingPlaceholder(context);
          }
          return child;
        },
      ),
    );
  }

  /// Rôle : Rendre un squelette de chargement doux pendant la récupération du fichier Lottie.
  /// Paramètres : [context] Contexte d'affichage Flutter.
  /// Retour : Un widget [Widget] sous forme de cercle pulsant.
  /// Cas d'erreur / Effets de bord : Aucun.
  Widget _buildLoadingPlaceholder(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: _feedbackColor.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: _feedbackColor,
          ),
        ),
      ),
    );
  }

  /// Rôle : Afficher une icône statique colorée lorsque l'accès réseau au fichier Lottie est bloqué.
  /// Paramètres : [context] Contexte d'affichage Flutter.
  /// Retour : Un widget [Widget] contenant l'icône de secours.
  /// Cas d'erreur / Effets de bord : Aucun.
  Widget _buildStaticFallback(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: _feedbackColor.withOpacity(0.12),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(
          _fallbackIcon,
          size: height * 0.45,
          color: _feedbackColor,
        ),
      ),
    );
  }
}
