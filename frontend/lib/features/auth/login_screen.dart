import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/role_toggle_pill.dart';
import '../../shared/widgets/custom_text_field.dart';
import '../../shared/widgets/kids_icon.dart';

/// Écran A2 : Connexion (Login) avec Lottie animation education.json et Kids design.
class LoginScreen extends StatefulWidget {
  final Function(int roleIndex) onLoginSuccess;
  final VoidCallback onGoToSignup;
  final VoidCallback onForgotPassword;

  const LoginScreen({
    super.key,
    required this.onLoginSuccess,
    required this.onGoToSignup,
    required this.onForgotPassword,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  int _selectedRoleIndex = 0; // 0 = Parent, 1 = Enseignant
  final TextEditingController _emailController =
      TextEditingController(text: "parent@ecole.tn");
  final TextEditingController _passwordController =
      TextEditingController(text: "123456");
  bool _isLoading = false;

  late final AnimationController _floatController;
  late final Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -6.0, end: 6.0).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOutSine,
      ),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    setState(() => _isLoading = true);
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() => _isLoading = false);
      widget.onLoginSuccess(_selectedRoleIndex);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),

                /// Lottie Animation Hero Education.json
                AnimatedBuilder(
                  animation: _floatAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _floatAnimation.value),
                      child: child,
                    );
                  },
                  child: Center(
                    child: SizedBox(
                      height: 160,
                      child: Lottie.asset(
                        'assets/lottie/education.json',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                /// Titre & Sous-titre
                Text(
                  'Mon École 🎓✨',
                  style: AppTextStyles.display.copyWith(
                    color: AppColors.brandPrimaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Connecte-toi à ton espace magique',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),

                /// Pilule de sélection de rôle
                RoleTogglePill(
                  options: const ['Parent', 'Enseignant', 'Directeur'],
                  selectedIndex: _selectedRoleIndex,
                  onChanged: (index) {
                    setState(() {
                      _selectedRoleIndex = index;
                      if (index == 0) {
                        _emailController.text = "parent@ecole.tn";
                      } else if (index == 1) {
                        _emailController.text = "professeur@ecole.tn";
                      } else {
                        _emailController.text = "directeur@ecole.tn";
                      }
                    });
                  },
                ),
                const SizedBox(height: 20),

                /// Carte du Formulaire
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: const [AppColors.cardShadow],
                    border: Border.all(
                      color: const Color(0xFFE7E3F7),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CustomTextField(
                        label: 'Adresse E-mail',
                        controller: _emailController,
                        prefixIcon: Icons.email_rounded,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Mot de passe',
                        controller: _passwordController,
                        isPassword: true,
                        prefixIcon: Icons.lock_rounded,
                      ),
                      const SizedBox(height: 8),

                      /// Lien Mot de passe oublié
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: widget.onForgotPassword,
                          child: Text(
                            'Mot de passe oublié ?',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.brandPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      /// Bouton principal CTA
                      PrimaryButton(
                        label: 'Se connecter 🚀',
                        isLoading: _isLoading,
                        onPressed: _handleLogin,
                      ),
                      const SizedBox(height: 16),

                      /// Divider SSO
                      Row(
                        children: [
                          Expanded(
                              child: Divider(color: Colors.grey.shade300)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'ou',
                              style: AppTextStyles.caption
                                  .copyWith(color: AppColors.textSecondary),
                            ),
                          ),
                          Expanded(
                              child: Divider(color: Colors.grey.shade300)),
                        ],
                      ),
                      const SizedBox(height: 16),

                      /// Google SSO Button with Kids Styling
                      OutlinedButton(
                        onPressed: _handleLogin,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 52),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          side: const BorderSide(color: AppColors.borderLight, width: 1.5),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const KidsIcon(
                              icon: Icons.g_mobiledata_rounded,
                              size: 32,
                              iconSize: 20,
                              colorTheme: KidsIconTheme.red,
                              isBubble: true,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Continuer avec Google',
                              style: AppTextStyles.bodyMedium
                                  .copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                /// Lien Inscription
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Pas encore de compte ? ', style: AppTextStyles.body),
                    GestureDetector(
                      onTap: widget.onGoToSignup,
                      child: Text(
                        'S\'inscrire ✨',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.brandPrimaryDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
