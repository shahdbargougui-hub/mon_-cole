import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/kids_icon.dart';
import '../../shared/widgets/theme_toggle_button.dart';
import '../../core/theme/lottie_registry.dart';
import '../../shared/widgets/network_lottie.dart';

/// Données d'un slide d'onboarding.
class OnboardingSlide {
  final String title;
  final String description;
  final IconData icon;
  final KidsIconTheme theme;

  const OnboardingSlide({
    required this.title,
    required this.description,
    required this.icon,
    required this.theme,
  });
}

/// Écran A1 : Splash & Onboarding révisé avec Lottie astronaut animation et Kids design.
class SplashScreen extends StatefulWidget {
  final VoidCallback onFinish;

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

  late final AnimationController _floatController;
  late final Animation<double> _floatAnimation;

  late final AnimationController _entryController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  final List<OnboardingSlide> _slides = const [
    OnboardingSlide(
      title: 'Bienvenue sur Mon École 🎓✨',
      description:
          'La plateforme magique et ludique qui simplifie l\'école pour les enfants, parents et professeurs !',
      icon: Icons.school_rounded,
      theme: KidsIconTheme.purple,
    ),
    OnboardingSlide(
      title: 'Suivi & Communication 📊🎈',
      description:
          'Consultez les notes, l\'emploi du temps et échangez facilement avec les professeurs en un clic !',
      icon: Icons.auto_graph_rounded,
      theme: KidsIconTheme.blue,
    ),
  ];

  @override
  void initState() {
    super.initState();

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

  /// Modifie la page d'onboarding courante ou finalise la présentation.
  ///
  /// Avance vers la seconde page d'accueil ou déclenche la fonction
  /// [onFinish] si le parcours est terminé pour passer à la connexion.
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
    final isDark = AppColors.isDark(context);
    final bgColor = AppColors.getBackground(context);
    final cardBgColor = AppColors.getSurface(context);
    final textColor = AppColors.getTextPrimary(context);
    final textSubColor = AppColors.getTextSecondary(context);
    final borderColor = AppColors.getBorder(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: bgColor,
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
                : [const Color(0xFFF8FAFC), const Color(0xFFEEF2FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              /// En-tête avec bouton Thème et bouton Ignorer
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const ThemeToggleButton(),
                    TextButton(
                      onPressed: widget.onFinish,
                      child: Text(
                        'Passer',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: isDark ? AppColors.brandPrimary : AppColors.brandPrimaryDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              /// PageView principal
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
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          /// Animation Lottie Astronaut & Mascot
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
                                child: AppNetworkLottie(
                                  url: index == 0
                                      ? AppLottieRegistry.splashScreen1
                                      : AppLottieRegistry.splashScreenTwo,
                                  height: 320,
                                  width: 320,
                                  fallbackIcon: Icons.school_rounded,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),

                          /// Carte slide Kids Style adaptative
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: ScaleTransition(
                              scale: _scaleAnimation,
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: cardBgColor,
                                  borderRadius: BorderRadius.circular(28),
                                  boxShadow: [
                                    BoxShadow(
                                      color: isDark
                                          ? Colors.black.withOpacity(0.3)
                                          : const Color.fromRGBO(90, 70, 180, 0.10),
                                      blurRadius: 24,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                  border: Border.all(color: borderColor, width: 1.5),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      slide.title,
                                      style: AppTextStyles.h1.copyWith(
                                        color: textColor,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      slide.description,
                                      style: AppTextStyles.body.copyWith(
                                        color: textSubColor,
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

              /// Pager & Bouton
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
                        dotHeight: 12,
                        dotWidth: 12,
                        expansionFactor: 3.2,
                        spacing: 8,
                      ),
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: _currentPage == _slides.length - 1
                          ? 'C\'est parti ! 🚀'
                          : 'Continuer ➜',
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
