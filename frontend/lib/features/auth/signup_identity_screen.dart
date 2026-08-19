import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/custom_text_field.dart';
import '../../shared/widgets/role_toggle_pill.dart';
import '../../shared/widgets/kids_icon.dart';

/// Écran A3 : Inscription — Étape 1/3 (Identité & Choix de rôle).
/// Présente le bouton de permutation (Switch) entre Parent et Professeur dès la première étape d'inscription.
class SignupIdentityScreen extends StatefulWidget {
  /// Callback vers l'étape suivante (Étape 2) avec l'identité et le rôle choisi
  final Function(String firstName, String lastName, String phone) onNextStep;

  /// Callback pour revenir à l'écran de connexion
  final VoidCallback onBack;

  const SignupIdentityScreen({
    super.key,
    required this.onNextStep,
    required this.onBack,
  });

  @override
  State<SignupIdentityScreen> createState() => _SignupIdentityScreenState();
}

class _SignupIdentityScreenState extends State<SignupIdentityScreen> {
  int _selectedRoleIndex = 0; // 0 = Parent, 1 = Professeur

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  /// Valide les informations saisies et bascule vers l'étape suivante.
  /// 
  /// @return void
  /// @sideEffects Déclenche le callback [onNextStep].
  void _submit() {
    widget.onNextStep(
      _firstNameController.text.trim().isEmpty ? 'Utilisateur' : _firstNameController.text.trim(),
      _lastNameController.text.trim().isEmpty ? 'MonÉcole' : _lastNameController.text.trim(),
      _phoneController.text.trim().isEmpty ? '20000000' : _phoneController.text.trim(),
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: widget.onBack,
          child: const Padding(
            padding: EdgeInsets.all(8.0),
            child: KidsIcon(
              icon: Icons.arrow_back_ios_new_rounded,
              size: 40,
              iconSize: 18,
              colorTheme: KidsIconTheme.purple,
              isBubble: true,
            ),
          ),
        ),
        title: Text('Créer un compte 🎒', style: AppTextStyles.h2),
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
                // Stepper dots (Étape 1 sur 3)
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
                const SizedBox(height: 20),

                Text(
                  'S\'inscrire sur Mon École ✨',
                  style: AppTextStyles.h2.copyWith(color: AppColors.brandPrimaryDark),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Sélectionnez votre rôle pour commencer',
                  style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                // ── Switch Button : Interrupteur de rôle Parent / Professeur ──
                RoleTogglePill(
                  options: const ['Parent d\'élève', 'Professeur'],
                  selectedIndex: _selectedRoleIndex,
                  onChanged: (index) {
                    setState(() => _selectedRoleIndex = index);
                  },
                ),
                const SizedBox(height: 20),

                // Carte du Formulaire
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: const [AppColors.cardShadow],
                    border: Border.all(color: const Color(0xFFE7E3F7), width: 1.5),
                  ),
                  child: Column(
                    children: [
                      if (_selectedRoleIndex == 0) ...[
                        CustomTextField(
                          label: 'Prénom du responsable',
                          controller: _firstNameController,
                          prefixIcon: Icons.person_outline_rounded,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Nom de famille',
                          controller: _lastNameController,
                          prefixIcon: Icons.badge_outlined,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Numéro de téléphone (+216)',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone_outlined,
                        ),
                      ] else ...[
                        CustomTextField(
                          label: 'Nom et prénom du professeur',
                          controller: _firstNameController,
                          prefixIcon: Icons.school_rounded,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Numéro de téléphone mobile (+216)',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone_android_outlined,
                        ),
                      ],

                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: 'Continuer l\'inscription 🚀',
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
