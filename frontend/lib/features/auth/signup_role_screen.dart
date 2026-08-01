import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/custom_text_field.dart';
import '../../shared/widgets/role_toggle_pill.dart';

/// Écran A4 : Inscription — Étape 2/3 (Profil Spécifique au Rôle).
/// Adapte le formulaire selon si l'utilisateur est un Parent ou un Enseignant.
class SignupRoleScreen extends StatefulWidget {
  /// Callback vers l'étape suivante (Étape 3)
  final Function(int roleIndex, Map<String, String> details) onNextStep;

  /// Callback retour à l'étape 1
  final VoidCallback onBack;

  /// Crée une instance de [SignupRoleScreen].
  const SignupRoleScreen({
    super.key,
    required this.onNextStep,
    required this.onBack,
  });

  @override
  State<SignupRoleScreen> createState() => _SignupRoleScreenState();
}

class _SignupRoleScreenState extends State<SignupRoleScreen> {
  int _selectedRoleIndex = 0; // 0 = Parent, 1 = Enseignant

  // Champs Parent
  final TextEditingController _fatherNameController = TextEditingController();
  final TextEditingController _motherNameController = TextEditingController();
  final TextEditingController _secondPhoneController = TextEditingController();

  // Champs Enseignant
  String _selectedSpecialty = 'Mathématiques';
  final List<String> _specialties = [
    'Mathématiques',
    'Langue Arabe',
    'Langue Française',
    'Sciences & Technologie',
    'Histoire & Géographie',
    'Éducation Physique',
  ];

  /// Valide et soumet l'étape 2.
  void _submit() {
    final Map<String, String> details = {};
    if (_selectedRoleIndex == 0) {
      details['fatherName'] = _fatherNameController.text.trim();
      details['motherName'] = _motherNameController.text.trim();
      details['secondPhone'] = _secondPhoneController.text.trim();
    } else {
      details['specialty'] = _selectedSpecialty;
    }

    widget.onNextStep(_selectedRoleIndex, details);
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
                /// Stepper dots (Étape 2 sur 3)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildStepDot(1, isActive: true, isDone: true),
                    _buildStepLine(isDone: true),
                    _buildStepDot(2, isActive: true, isDone: false),
                    _buildStepLine(isDone: false),
                    _buildStepDot(3, isActive: false, isDone: false),
                  ],
                ),
                const SizedBox(height: 24),

                Text(
                  'Étape 2 : Profil Spécifique 🏫',
                  style: AppTextStyles.h2.copyWith(color: AppColors.brandPrimaryDark),
                ),
                const SizedBox(height: 6),
                Text(
                  'Choisissez votre rôle dans l\'établissement',
                  style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),

                /// Pilule de sélection Parent / Enseignant
                RoleTogglePill(
                  options: const ['Parent d\'élève', 'Enseignant'],
                  selectedIndex: _selectedRoleIndex,
                  onChanged: (index) {
                    setState(() => _selectedRoleIndex = index);
                  },
                ),
                const SizedBox(height: 24),

                /// Formulaire dynamique selon le rôle
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [AppColors.cardShadow],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_selectedRoleIndex == 0) ...[
                        CustomTextField(
                          label: 'Nom du Père',
                          controller: _fatherNameController,
                          prefixIcon: Icons.man_outlined,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Nom de la Mère',
                          controller: _motherNameController,
                          prefixIcon: Icons.woman_outlined,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Second numéro de téléphone (Urgence)',
                          controller: _secondPhoneController,
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone_android_outlined,
                        ),
                      ] else ...[
                        Text(
                          'Matière & Spécialité enseignée',
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _selectedSpecialty,
                          items: _specialties
                              .map((spec) => DropdownMenuItem(
                                    value: spec,
                                    child: Text(spec, style: AppTextStyles.body),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedSpecialty = val);
                          },
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.school_outlined, color: AppColors.textSecondary),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: 'Continuer (3/3)',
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

  Widget _buildStepDot(int step, {required bool isActive, required bool isDone}) {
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
