import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';

/// Données d'un slide d'onboarding.
class OnboardingSlide {
  final String title;
  final String description;
  final IconData icon;

  const OnboardingSlide({
    required this.title,
    required this.description,
    required this.icon,
  });
}

/// Écran A1 : Splash & Onboarding révisé avec animations dynamiques.
/// Présente les fonctionnalités phares de l'application Mon École avec une mascotte 3D animée en lévitation continue (idle float) et transitions d'entrée.
class SplashScreen extends StatefulWidget {
  /// Callback exécuté pour passer à l'écran de connexion
  final VoidCallback onFinish;

  /// Crée une instance de [SplashScreen].
  const SplashScreen({
    super.key,
    required this.onFinish,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  /// Contrôleur d'animation pour le mouvement de lévitation de la mascotte
  late final AnimationController _floatController;
  late final Animation<double> _floatAnimation;

  /// Contrôleur d'animation pour le fondu/zoom à chaque changement de slide
  late final AnimationController _entryController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  final List<OnboardingSlide> _slides = const [
    OnboardingSlide(
      title: 'Bienvenue sur Mon École 🎓',
      description:
          'La plateforme intelligente qui simplifie la gestion scolaire pour parents, enseignants et direction.',
      icon: Icons.school_rounded,
    ),
    OnboardingSlide(
      title: 'Suivi en Temps Réel 📊',
      description:
          'Consultez les notes, l\'emploi du temps, la présence et le trajet de votre enfant instantanément.',
      icon: Icons.auto_graph_rounded,
    ),
    OnboardingSlide(
      title: 'Communication Fluide 💬',
      description:
          'Échangez directement avec les professeurs et recevez des alertes instantanées en cas d\'urgence.',
      icon: Icons.chat_bubble_outline_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();

    // Configuration de l'animation de lévitation continue (float up/down)
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -8.0, end: 8.0).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOutSine,
      ),
    );

    // Configuration de l'animation d'entrée de slide (zoom & fondu)
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: Curves.easeOutBack,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: Curves.easeIn,
      ),
    );

    _entryController.forward();
  }

  @override
  void dispose() {
    _floatController.dispose();
    _entryController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  /// Passe au slide suivant ou termine l'onboarding si on est sur le dernier slide.
  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      widget.onFinish();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              /// Bouton Ignorer (Skip)
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TextButton(
                    onPressed: widget.onFinish,
                    child: Text(
                      'Passer',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.brandPrimaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

              /// PageView principal avec animations d'entrée et de lévitation
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                    _entryController.reset();
                    _entryController.forward();
                  },
                  itemCount: _slides.length,
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          /// Mascotte héroïque 3D avec lévitation (float) et fondu d'entrée
                          AnimatedBuilder(
                            animation: _floatAnimation,
                            builder: (context, child) {
                              return Transform.translate(
                                offset: Offset(0, _floatAnimation.value),
                                child: child,
                              );
                            },
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: ScaleTransition(
                                scale: _scaleAnimation,
                                child: Container(
                                  width: 200,
                                  height: 200,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [AppColors.cardShadow],
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: ClipOval(
                                      child: Image.asset(
                                        'assets/images/mascot_girl.png',
                                        fit: BoxFit.cover,
                                        errorBuilder: (ctx, err, stack) =>
                                            Center(
                                          child: Icon(
                                            slide.icon,
                                            size: 84,
                                            color: AppColors.brandPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 36),

                          /// Carte de présentation du slide avec animation d'entrée
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: ScaleTransition(
                              scale: _scaleAnimation,
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: const BoxDecoration(
                                  color: AppColors.surfaceCard,
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(24)),
                                  boxShadow: [AppColors.cardShadow],
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      slide.title,
                                      style: AppTextStyles.h1.copyWith(
                                        color: AppColors.brandPrimaryDark,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      slide.description,
                                      style: AppTextStyles.body.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              /// Pager indicateur à ellipses glissantes et Bouton CTA à ressort
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    SmoothPageIndicator(
                      controller: _pageController,
                      count: _slides.length,
                      effect: const ExpandingDotsEffect(
                        activeDotColor: AppColors.brandPrimary,
                        dotColor: Color(0xFFDCD8F6),
                        dotHeight: 10,
                        dotWidth: 10,
                        expansionFactor: 3.2,
                        spacing: 8,
                      ),
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: _currentPage == _slides.length - 1
                          ? 'Commencer'
                          : 'Continuer',
                      onPressed: _nextPage,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
