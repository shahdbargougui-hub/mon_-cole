import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/role_toggle_pill.dart';
import '../../shared/widgets/custom_text_field.dart';

/// Écran A2 : Connexion (Login) avec mascotte animée et transitions fluides.
/// Permet l'authentification des parents et enseignants avec bascule de rôle à capsule glissante et mascotte en lévitation continue.
class LoginScreen extends StatefulWidget {
  /// Callback exécuté en cas de connexion réussie (reçoit le rôle sélectionné : 0=Parent, 1=Professeur, 2=Directeur)
  final Function(int roleIndex) onLoginSuccess;

  /// Callback exécuté pour démarrer l'inscription
  final VoidCallback onGoToSignup;

  /// Callback exécuté pour mot de passe oublié
  final VoidCallback onForgotPassword;

  /// Crée une instance de [LoginScreen].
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

  /// Contrôleur d'animation pour la lévitation douce de la mascotte héroïque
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

  /// Soumet le formulaire de connexion.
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
                const SizedBox(height: 12),

                /// Mascotte Hero 3D en lévitation douce (idle float)
                AnimatedBuilder(
                  animation: _floatAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _floatAnimation.value),
                      child: child,
                    );
                  },
                  child: Center(
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [AppColors.cardShadow],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/mascot_girl.png',
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, err, stack) => Center(
                              child: Container(
                                width: 96,
                                height: 96,
                                decoration: BoxDecoration(
                                  color: AppColors.brandPrimary
                                      .withOpacity(0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.face_3_rounded,
                                  size: 64,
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
                const SizedBox(height: 20),

                /// Titre & Sous-titre
                Text(
                  'Mon École 🎓',
                  style: AppTextStyles.display.copyWith(
                    color: AppColors.brandPrimaryDark,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Connectez-vous à votre espace personnel',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                /// Pilule de sélection de rôle à capsule glissante (Parent / Enseignant)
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
                const SizedBox(height: 24),

                /// Carte du Formulaire avec champs animés
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.all(Radius.circular(24)),
                    boxShadow: [AppColors.cardShadow],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CustomTextField(
                        label: 'Adresse E-mail',
                        controller: _emailController,
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Mot de passe',
                        controller: _passwordController,
                        isPassword: true,
                        prefixIcon: Icons.lock_outline_rounded,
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
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      /// Bouton principal CTA avec retour tactile à ressort
                      PrimaryButton(
                        label: 'Continuer',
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

                      /// Bouton Continuer avec Google
                      OutlinedButton.icon(
                        onPressed: _handleLogin,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 52),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          side: const BorderSide(color: AppColors.borderLight),
                        ),
                        icon: const Icon(Icons.g_mobiledata_rounded,
                            size: 28, color: Colors.red),
                        label: Text(
                          'Continuer avec Google',
                          style: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.textPrimary),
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
                        'S\'inscrire',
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
