import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/custom_text_field.dart';

/// Écran A7 : Mot de Passe Oublié & Réinitialisation.
/// Gère la saisie de l'email puis la définition du nouveau mot de passe avec confirmation.
class ForgotPasswordScreen extends StatefulWidget {
  /// Callback appelé une fois le mot de passe réinitialisé pour retourner au Login
  final VoidCallback onResetSuccess;

  /// Callback retour
  final VoidCallback onBack;

  /// Crée une instance de [ForgotPasswordScreen].
  const ForgotPasswordScreen({
    super.key,
    required this.onResetSuccess,
    required this.onBack,
  });

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  int _currentStep = 1; // 1 = Saisie email, 2 = Nouveau mot de passe, 3 = Succès
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  /// Envoie la demande de réinitialisation.
  void _sendResetLink() {
    if (_emailController.text.trim().isEmpty) return;
    setState(() => _currentStep = 2);
  }

  /// Valide le nouveau mot de passe.
  void _submitNewPassword() {
    if (_newPasswordController.text.isEmpty ||
        _newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Les mots de passe doivent être identiques.')),
      );
      return;
    }
    setState(() => _currentStep = 3);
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
        title: Text('Récupération', style: AppTextStyles.h2),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.getBackgroundGradient(context),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _currentStep == 3
                ? _buildSuccessView()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 20),
                      Center(
                        child: Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [AppColors.cardShadow],
                          ),
                          child: Icon(
                            _currentStep == 1
                                ? Icons.lock_reset_rounded
                                : Icons.password_rounded,
                            size: 48,
                            color: AppColors.brandPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      Text(
                        _currentStep == 1
                            ? 'Mot de passe oublié ? 🔑'
                            : 'Nouveau Mot de Passe 🔒',
                        style: AppTextStyles.h1.copyWith(color: AppColors.brandPrimaryDark),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _currentStep == 1
                            ? 'Entrez votre adresse email pour recevoir les instructions de réinitialisation.'
                            : 'Saisissez votre nouveau mot de passe sécurisé.',
                        style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),

                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [AppColors.cardShadow],
                        ),
                        child: Column(
                          children: [
                            if (_currentStep == 1) ...[
                              CustomTextField(
                                label: 'Adresse E-mail',
                                controller: _emailController,
                                prefixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                              ),
                              const SizedBox(height: 24),
                              PrimaryButton(
                                label: 'Envoyer les instructions',
                                onPressed: _sendResetLink,
                              ),
                            ] else ...[
                              CustomTextField(
                                label: 'Nouveau mot de passe',
                                controller: _newPasswordController,
                                isPassword: true,
                                prefixIcon: Icons.lock_outline_rounded,
                              ),
                              const SizedBox(height: 16),
                              CustomTextField(
                                label: 'Confirmer le mot de passe',
                                controller: _confirmPasswordController,
                                isPassword: true,
                                prefixIcon: Icons.lock_clock_outlined,
                              ),
                              const SizedBox(height: 24),
                              PrimaryButton(
                                label: 'Réinitialiser le mot de passe',
                                onPressed: _submitNewPassword,
                              ),
                            ],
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

  /// Vue de succès après réinitialisation
  Widget _buildSuccessView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 110,
          height: 110,
          decoration: const BoxDecoration(
            color: AppColors.statusSuccess,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 64),
        ),
        const SizedBox(height: 24),
        Text(
          'Mot de passe mis à jour ! 🎉',
          style: AppTextStyles.h1.copyWith(color: AppColors.brandPrimaryDark),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          'Votre mot de passe a été réinitialisé avec succès. Vous pouvez maintenant vous connecter.',
          style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        PrimaryButton(
          label: 'Se connecter',
          onPressed: widget.onResetSuccess,
        ),
      ],
    );
  }
}
