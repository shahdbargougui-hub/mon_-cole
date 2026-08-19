import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/custom_text_field.dart';
import '../../shared/widgets/role_toggle_pill.dart';
import '../../core/theme/lottie_registry.dart';
import '../../shared/widgets/network_lottie.dart';
import '../../shared/widgets/theme_toggle_button.dart';

/// Écran C2 : Connexion Unifiée (LoginScreen).
/// Authentification sécurisée par email/mot de passe avec sélection de rôle (Parent / Enseignant), masquage de mot de passe et réinitialisation.
class LoginScreen extends StatefulWidget {
  /// Callback déclenché après succès de l'authentification avec l'index de rôle sélectionné (0: Parent, 1: Enseignant).
  final Function(int roleIndex)? onLoginSuccess;

  /// Callback pour naviguer vers le flux d'inscription.
  final VoidCallback? onGoToSignup;

  /// Callback pour naviguer vers le flux d'oubli de mot de passe.
  final VoidCallback? onForgotPassword;

  const LoginScreen({
    super.key,
    this.onLoginSuccess,
    this.onGoToSignup,
    this.onForgotPassword,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  /// Index du rôle sélectionné (0: Parent, 1: Enseignant / Professeur).
  int _selectedRoleIndex = 1; // Défaut : Enseignant / Professeur pour accès rapide

  final _emailController = TextEditingController(text: 'professeur@ecole.tn');
  final _passwordController = TextEditingController(text: '123456');
  String? _emailError;
  String? _passwordError;
  bool _isLoading = false;

  late AnimationController _animationController;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -6, end: 6).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Active la mise à jour des identifiants par défaut selon le rôle sélectionné.
  /// 
  /// [roleIndex] L'index du nouveau rôle choisi (0: Parent, 1: Professeur).
  void _changerRole(int roleIndex) {
    setState(() {
      _selectedRoleIndex = roleIndex;
      if (roleIndex == 1) {
        _emailController.text = 'professeur@ecole.tn';
      } else {
        _emailController.text = 'parent@ecole.tn';
      }
    });
  }

  /// Valide les champs de saisie et déclenche la connexion dans l'espace approprié.
  /// 
  /// @return void
  /// @sideEffects Met à jour les messages d'erreur et simule l'authentification réseau.
  void _handleLogin() {
    setState(() {
      _emailError = _emailController.text.trim().isEmpty
          ? 'Veuillez saisir votre email'
          : null;
      _passwordError = _passwordController.text.isEmpty
          ? 'Veuillez saisir votre mot de passe'
          : null;
    });

    if (_emailError != null || _passwordError != null) return;

    setState(() => _isLoading = true);

    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      setState(() => _isLoading = false);
      widget.onLoginSuccess?.call(_selectedRoleIndex);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.getBackgroundGradient(context),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(
                  alignment: Alignment.topRight,
                  child: ThemeToggleButton(),
                ),
                const SizedBox(height: 8),

                // Animation Lottie Hero Écran Connexion
                AnimatedBuilder(
                  animation: _floatAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _floatAnimation.value),
                      child: child,
                    );
                  },
                  child: const Center(
                    child: SizedBox(
                      height: 200,
                      child: AppNetworkLottie(
                        url: AppLottieRegistry.loginSchool,
                        height: 200,
                        width: 200,
                        fallbackIcon: Icons.school_rounded,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Titre & Sous-titre
                Text(
                  'Mon École 🎓✨',
                  style: AppTextStyles.displayOf(context).copyWith(
                    color: AppColors.brandPrimaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  _selectedRoleIndex == 1
                      ? 'Espace Enseignant / Professeur 👨‍🏫'
                      : 'Espace Parent 👨‍👩‍👧',
                  style: AppTextStyles.bodyOf(context).copyWith(
                    color: AppColors.brandPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),

                // Sélecteur de rôle à pilule glissante (Parent / Enseignant)
                RoleTogglePill(
                  options: const ['👨‍👩‍👧 Parent', '👨‍🏫 Enseignant / Prof'],
                  selectedIndex: _selectedRoleIndex,
                  onChanged: _changerRole,
                  activeColor: AppColors.brandPrimaryDark,
                ),
                const SizedBox(height: 16),

                // Carte du Formulaire de Connexion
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

                      // Lien Mot de passe oublié
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: widget.onForgotPassword,
                          child: Text(
                            'Mot de passe oublié ?',
                            style: AppTextStyles.captionOf(context).copyWith(
                              color: AppColors.brandPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Bouton principal Se connecter
                      PrimaryButton(
                        label: _selectedRoleIndex == 1
                            ? 'Connexion Professeur 👨‍🏫 🚀'
                            : 'Connexion Parent 👨‍👩‍👧 🚀',
                        isLoading: _isLoading,
                        onPressed: _handleLogin,
                      ),
                      const SizedBox(height: 16),

                      // Bouton d'accès direct 1-clic pour le rôle Professeur
                      if (_selectedRoleIndex != 1)
                        OutlinedButton.icon(
                          onPressed: () {
                            _changerRole(1);
                            _handleLogin();
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            side: const BorderSide(
                                color: AppColors.brandPrimary, width: 1.5),
                          ),
                          icon: const Icon(Icons.school_rounded,
                              color: AppColors.brandPrimary),
                          label: Text(
                            'Accès direct Professeur 👨‍🏫',
                            style: AppTextStyles.bodyMediumOf(context).copyWith(
                              color: AppColors.brandPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                      if (_selectedRoleIndex != 1) const SizedBox(height: 12),

                      // Divider SSO
                      Row(
                        children: [
                          Expanded(
                              child: Divider(color: Colors.grey.shade300)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'ou',
                              style: AppTextStyles.captionOf(context)
                                  .copyWith(color: AppColors.textSecondary),
                            ),
                          ),
                          Expanded(
                              child: Divider(color: Colors.grey.shade300)),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Connexion Google OAuth SSO
                      OutlinedButton(
                        onPressed: () {
                          setState(() => _isLoading = true);
                          Future.delayed(const Duration(milliseconds: 800), () {
                            if (mounted) _handleLogin();
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 52),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          side: const BorderSide(
                              color: AppColors.borderLight, width: 1.5),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.brandPrimary,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    AppLottieRegistry.googleIcon,
                                    width: 24,
                                    height: 24,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Continuer avec Google',
                                    style: AppTextStyles.bodyMediumOf(context)
                                        .copyWith(
                                            color: AppColors.textPrimary,
                                            fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Lien vers la création de compte
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Pas encore de compte ? ',
                        style: AppTextStyles.bodyOf(context)),
                    GestureDetector(
                      onTap: widget.onGoToSignup,
                      child: Text(
                        'S\'inscrire ✨',
                        style: AppTextStyles.bodyMediumOf(context).copyWith(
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
