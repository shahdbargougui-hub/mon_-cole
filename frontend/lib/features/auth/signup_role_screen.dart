import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/custom_text_field.dart';
import '../../shared/widgets/role_toggle_pill.dart';
import '../../shared/widgets/kids_icon.dart';

/// Écran A4 : Inscription — Étape 2/3 avec Lottie Back to school!.json & Kids design.
class SignupRoleScreen extends StatefulWidget {
  final Function(int roleIndex, Map<String, String> details) onNextStep;
  final VoidCallback onBack;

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

  final TextEditingController _fatherNameController = TextEditingController();
  final TextEditingController _motherNameController = TextEditingController();
  final TextEditingController _secondPhoneController = TextEditingController();

  String _selectedSpecialty = 'Mathématiques';
  final List<String> _specialties = [
    'Mathématiques',
    'Langue Arabe',
    'Langue Française',
    'Sciences & Technologie',
    'Histoire & Géographie',
    'Éducation Physique',
  ];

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
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                /// Stepper dots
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
                const SizedBox(height: 16),

                /// Back to school Lottie Animation
                Center(
                  child: SizedBox(
                    height: 140,
                    child: Lottie.asset(
                      'assets/lottie/Back to school!.json',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                Text(
                  'Étape 2 : Ton Rôle Scolaire 🏫✨',
                  style: AppTextStyles.h2.copyWith(color: AppColors.brandPrimaryDark),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Choisis ton rôle dans l\'école',
                  style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                RoleTogglePill(
                  options: const ['Parent d\'élève', 'Enseignant'],
                  selectedIndex: _selectedRoleIndex,
                  onChanged: (index) {
                    setState(() => _selectedRoleIndex = index);
                  },
                ),
                const SizedBox(height: 20),

                /// Formulaire dynamique
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: const [AppColors.cardShadow],
                    border: Border.all(color: const Color(0xFFE7E3F7), width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_selectedRoleIndex == 0) ...[
                        CustomTextField(
                          label: 'Nom du Père',
                          controller: _fatherNameController,
                          prefixIcon: Icons.man_rounded,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Nom de la Mère',
                          controller: _motherNameController,
                          prefixIcon: Icons.woman_rounded,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Second numéro de téléphone (Urgence)',
                          controller: _secondPhoneController,
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone_android_rounded,
                        ),
                      ] else ...[
                        Text(
                          'Matière & Spécialité enseignée 📚',
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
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
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.school_rounded, color: AppColors.brandPrimary),
                            filled: true,
                            fillColor: AppColors.inputFill,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: 'Continuer vers l\'étape 3 🚀',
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
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDone || isActive ? AppColors.brandPrimary : Colors.white,
        border: Border.all(color: AppColors.brandPrimary, width: 2.5),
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
      width: 44,
      height: 3,
      color: isDone ? AppColors.brandPrimary : AppColors.borderLight,
    );
  }
}
