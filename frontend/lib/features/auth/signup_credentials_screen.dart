import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/custom_text_field.dart';
import '../../core/theme/lottie_registry.dart';

/// Écran A5 : Inscription — Étape 3/3 (Identifiants & Sécurité).
/// Recueille l'adresse e-mail, le mot de passe avec jauge de force et les conditions d'utilisation.
class SignupCredentialsScreen extends StatefulWidget {
  /// Callback de finalisation de l'inscription pour rediriger vers la vérification OTP
  final Function(String email, String password) onFinishSignup;

  /// Callback retour à l'étape 2
  final VoidCallback onBack;

  /// Crée une instance de [SignupCredentialsScreen].
  const SignupCredentialsScreen({
    super.key,
    required this.onFinishSignup,
    required this.onBack,
  });

  @override
  State<SignupCredentialsScreen> createState() => _SignupCredentialsScreenState();
}

class _SignupCredentialsScreenState extends State<SignupCredentialsScreen> {
  bool _isLoading = false;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _acceptTerms = false;
  double _passwordStrength = 0.0; // 0.0 à 1.0
  String _strengthLabel = '';
  Color _strengthColor = AppColors.statusError;

  /// Calcule la force du mot de passe en direct.
  void _updatePasswordStrength(String value) {
    double strength = 0.0;
    if (value.length >= 6) strength += 0.33;
    if (value.contains(RegExp(r'[A-Z]')) && value.contains(RegExp(r'[0-9]'))) strength += 0.33;
    if (value.length >= 10 && value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength += 0.34;

    setState(() {
      _passwordStrength = strength;
      if (strength <= 0.33) {
        _strengthLabel = 'Faible';
        _strengthColor = AppColors.statusError;
      } else if (strength <= 0.66) {
        _strengthLabel = 'Moyen';
        _strengthColor = AppColors.statusWarning;
      } else {
        _strengthLabel = 'Fort';
        _strengthColor = AppColors.statusSuccess;
      }
    });
  }

  /// Soumet le formulaire d'identifiants.
  void _submit() {
    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez accepter les conditions d\'utilisation')),
      );
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Les mots de passe ne correspondent pas')),
      );
      return;
    }

    setState(() => _isLoading = true);
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() => _isLoading = false);
        widget.onFinishSignup(
          _emailController.text.trim(),
          _passwordController.text,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.brandPrimaryDark),
          onPressed: widget.onBack,
        ),
        title: Text('Créer un compte', style: AppTextStyles.h2),
        centerTitle: true,
      ),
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
                /// Stepper dots (Étape 3 sur 3)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildStepDot(1, isDone: true),
                    _buildStepLine(isDone: true),
                    _buildStepDot(2, isDone: true),
                    _buildStepLine(isDone: true),
                    _buildStepDot(3, isDone: false, isActive: true),
                  ],
                ),
                const SizedBox(height: 24),

                Text(
                  'Étape 3 : Sécurité & Accès 🔒',
                  style: AppTextStyles.h2.copyWith(color: AppColors.brandPrimaryDark),
                ),
                const SizedBox(height: 6),
                Text(
                  'Définissez votre adresse e-mail et mot de passe',
                  style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),

                /// Carte Formulaire
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [AppColors.cardShadow],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                        onChanged: _updatePasswordStrength,
                      ),
                      if (_passwordController.text.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: LinearProgressIndicator(
                                value: _passwordStrength,
                                backgroundColor: AppColors.inputFill,
                                color: _strengthColor,
                                minHeight: 6,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _strengthLabel,
                              style: AppTextStyles.caption.copyWith(
                                color: _strengthColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Confirmer le mot de passe',
                        controller: _confirmPasswordController,
                        isPassword: true,
                        prefixIcon: Icons.lock_clock_outlined,
                      ),
                      const SizedBox(height: 16),

                      /// Case à cocher Conditions Générales
                      Row(
                        children: [
                          Checkbox(
                            value: _acceptTerms,
                            activeColor: AppColors.brandPrimary,
                            onChanged: (val) {
                              setState(() => _acceptTerms = val ?? false);
                            },
                          ),
                          Expanded(
                            child: Text(
                              'J\'accepte les conditions d\'utilisation et la politique de confidentialité.',
                              style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: 'Créer mon compte 🚀',
                        isLoading: _isLoading,
                        loadingLottieUrl: AppLottieRegistry.signupSubmitLoading,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepDot(int step, {bool isActive = false, bool isDone = false}) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDone || isActive ? AppColors.brandPrimary : Colors.white,
        border: Border.all(color: AppColors.brandPrimary, width: 2),
      ),
      child: Center(
        child: isDone
            ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
            : Text(
                '$step',
                style: AppTextStyles.caption.copyWith(
                  color: isActive ? Colors.white : AppColors.brandPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Widget _buildStepLine({required bool isDone}) {
    return Container(
      width: 40,
      height: 2,
      color: isDone ? AppColors.brandPrimary : AppColors.borderLight,
    );
  }
}
