import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/custom_text_field.dart';

/// Écran A3 : Inscription — Étape 1/3 (Identité).
/// Recueille le nom, prénom et numéro de téléphone de l'utilisateur.
class SignupIdentityScreen extends StatefulWidget {
  /// Callback vers l'étape suivante (Étape 2)
  final Function(String firstName, String lastName, String phone) onNextStep;

  /// Callback pour revenir en arrière
  final VoidCallback onBack;

  /// Crée une instance de [SignupIdentityScreen].
  const SignupIdentityScreen({
    super.key,
    required this.onNextStep,
    required this.onBack,
  });

  @override
  State<SignupIdentityScreen> createState() => _SignupIdentityScreenState();
}

class _SignupIdentityScreenState extends State<SignupIdentityScreen> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String? _firstNameError;
  String? _lastNameError;
  String? _phoneError;

  /// Valide les champs et passe à l'étape suivante.
  void _submit() {
    setState(() {
      _firstNameError = _firstNameController.text.trim().isEmpty ? 'Prénom requis' : null;
      _lastNameError = _lastNameController.text.trim().isEmpty ? 'Nom requis' : null;
      _phoneError = _phoneController.text.trim().length < 8 ? 'Numéro valide requis (8 chiffres)' : null;
    });

    if (_firstNameError == null && _lastNameError == null && _phoneError == null) {
      widget.onNextStep(
        _firstNameController.text.trim(),
        _lastNameController.text.trim(),
        _phoneController.text.trim(),
      );
    }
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
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                /// Stepper dots (Étape 1 sur 3)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildStepDot(1, isActive: true),
                    _buildStepLine(),
                    _buildStepDot(2, isActive: false),
                    _buildStepLine(),
                    _buildStepDot(3, isActive: false),
                  ],
                ),
                const SizedBox(height: 24),

                Text(
                  'Étape 1 : Vos Informations 👤',
                  style: AppTextStyles.h2.copyWith(color: AppColors.brandPrimaryDark),
                ),
                const SizedBox(height: 6),
                Text(
                  'Saisissez vos données d\'identité officielles',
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
                    children: [
                      CustomTextField(
                        label: 'Prénom',
                        controller: _firstNameController,
                        prefixIcon: Icons.person_outline_rounded,
                        errorText: _firstNameError,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Nom de famille',
                        controller: _lastNameController,
                        prefixIcon: Icons.badge_outlined,
                        errorText: _lastNameError,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Numéro de téléphone (+216)',
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        prefixIcon: Icons.phone_outlined,
                        errorText: _phoneError,
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: 'Continuer (2/3)',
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

  Widget _buildStepDot(int step, {required bool isActive}) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? AppColors.brandPrimary : Colors.white,
        border: Border.all(color: AppColors.brandPrimary, width: 2),
      ),
      child: Center(
        child: Text(
          '$step',
          style: AppTextStyles.caption.copyWith(
            color: isActive ? Colors.white : AppColors.brandPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildStepLine() {
    return Container(
      width: 40,
      height: 2,
      color: AppColors.borderLight,
    );
  }
}
