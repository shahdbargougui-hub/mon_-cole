import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/custom_text_field.dart';
import '../../shared/widgets/role_toggle_pill.dart';
import '../../shared/widgets/kids_icon.dart';

/// Écran d'inscription - Choix de rôle et saisie des coordonnées spécifiques.
/// Permet de permuter facilement entre le profil Parent et Professeur via un interrupteur à pilule.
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
  int _selectedRoleIndex = 0; // 0 = Parent, 1 = Professeur

  // Champs de saisie spécifiques au profil Parent
  final TextEditingController _fatherNameController = TextEditingController();
  final TextEditingController _fatherPhoneController = TextEditingController();
  final TextEditingController _motherNameController = TextEditingController();
  final TextEditingController _motherPhoneController = TextEditingController();

  // Champs de saisie spécifiques au profil Professeur
  final TextEditingController _profFullNameController = TextEditingController();
  final TextEditingController _profPhoneController = TextEditingController();
  String _selectedSpecialty = 'Mathématiques';

  final List<String> _specialties = [
    'Mathématiques',
    'Langue Arabe',
    'Langue Française',
    'Langue Anglaise',
    'Sciences & Technologie',
    'Histoire & Géographie',
    'Éducation Physique & Sportive',
    'Éducation Artistique & Musique',
  ];

  /// Valide et transmet les détails du profil sélectionné à l'étape suivante.
  /// 
  /// @return void
  /// @sideEffects Déclenche le callback [onNextStep] avec les données saisies.
  void _submit() {
    final Map<String, String> details = {};

    if (_selectedRoleIndex == 0) {
      // Profil Parent : Informations des deux parents (Père & Mère / Tuteur)
      final fatherName = _fatherNameController.text.trim();
      final fatherPhone = _fatherPhoneController.text.trim();
      final motherName = _motherNameController.text.trim();
      final motherPhone = _motherPhoneController.text.trim();

      if (fatherName.isEmpty || motherName.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez renseigner les noms et prénoms des deux parents / tuteurs.'),
          ),
        );
        return;
      }

      details['fatherName'] = fatherName;
      details['fatherPhone'] = fatherPhone;
      details['motherName'] = motherName;
      details['motherPhone'] = motherPhone;
    } else {
      // Profil Professeur : Nom complet, téléphone et spécialité
      final profName = _profFullNameController.text.trim();
      final profPhone = _profPhoneController.text.trim();

      if (profName.isEmpty || profPhone.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez renseigner votre nom complet et numéro de téléphone.'),
          ),
        );
        return;
      }

      details['fullName'] = profName;
      details['phone'] = profPhone;
      details['specialty'] = _selectedSpecialty;
    }

    widget.onNextStep(_selectedRoleIndex, details);
  }

  @override
  void dispose() {
    _fatherNameController.dispose();
    _fatherPhoneController.dispose();
    _motherNameController.dispose();
    _motherPhoneController.dispose();
    _profFullNameController.dispose();
    _profPhoneController.dispose();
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
        title: Text('Inscription Scolaire 🎒', style: AppTextStyles.h2),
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
                // Illustration Lottie interactive
                Center(
                  child: SizedBox(
                    height: 130,
                    child: Lottie.asset(
                      'assets/lottie/Back to school!.json',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                Text(
                  'Sélection de Votre Profil 🏫',
                  style: AppTextStyles.h2.copyWith(color: AppColors.brandPrimaryDark),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Basculez entre Parent et Professeur pour compléter les champs requis',
                  style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                // Bouton de permutation interactif (Switch pill)
                RoleTogglePill(
                  options: const ['Parent d\'élève', 'Professeur'],
                  selectedIndex: _selectedRoleIndex,
                  onChanged: (index) {
                    setState(() => _selectedRoleIndex = index);
                  },
                ),
                const SizedBox(height: 20),

                // Card du Formulaire Dynamique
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
                        // ── Champs Profil Parent ────────────────────────────
                        Text(
                          'Coordonnées des Parents / Tuteurs 👨‍👩‍👧',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.brandPrimaryDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 14),

                        CustomTextField(
                          label: 'Nom et prénom du père',
                          controller: _fatherNameController,
                          prefixIcon: Icons.man_rounded,
                        ),
                        const SizedBox(height: 14),

                        CustomTextField(
                          label: 'Numéro de téléphone du père',
                          controller: _fatherPhoneController,
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone_android_rounded,
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          label: 'Nom et prénom de la mère (ou tuteur légal)',
                          controller: _motherNameController,
                          prefixIcon: Icons.woman_rounded,
                        ),
                        const SizedBox(height: 14),

                        CustomTextField(
                          label: 'Numéro de téléphone de la mère',
                          controller: _motherPhoneController,
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone_iphone_rounded,
                        ),
                      ] else ...[
                        // ── Champs Profil Professeur ────────────────────────
                        Text(
                          'Coordonnées de l\'Enseignant 🧑‍🏫',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.brandPrimaryDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 14),

                        CustomTextField(
                          label: 'Nom et prénom du professeur',
                          controller: _profFullNameController,
                          prefixIcon: Icons.badge_rounded,
                        ),
                        const SizedBox(height: 14),

                        CustomTextField(
                          label: 'Numéro de téléphone (+216)',
                          controller: _profPhoneController,
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone_outlined,
                        ),
                        const SizedBox(height: 16),

                        Text(
                          'Spécialité / Matière enseignée 📚',
                          style: AppTextStyles.caption.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),

                        DropdownButtonFormField<String>(
                          value: _selectedSpecialty,
                          items: _specialties
                              .map((spec) => DropdownMenuItem(
                                    value: spec,
                                    child: Text(spec, style: AppTextStyles.body),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedSpecialty = val);
                            }
                          },
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.school_rounded,
                                color: AppColors.brandPrimary),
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
                        label: 'Continuer 🚀',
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
}
