import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/kids_icon.dart';

/// Écran C5 : Carnet de Notes (TeacherGradebookScreen) avec Lottie education (1).json & Kids design.
class TeacherGradebookScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const TeacherGradebookScreen({super.key, this.onBack});

  @override
  State<TeacherGradebookScreen> createState() => _TeacherGradebookScreenState();
}

class _TeacherGradebookScreenState extends State<TeacherGradebookScreen> {
  String _selectedTrimestre = '1er Trimestre';
  bool _isSubmittedAndLocked = false;

  final List<Map<String, dynamic>> _gradeRows = [
    {'name': 'Youssef Ben Ammar', 'controller': TextEditingController(text: '16.5'), 'theme': KidsIconTheme.purple},
    {'name': 'Amina Triki', 'controller': TextEditingController(text: '18.0'), 'theme': KidsIconTheme.pink},
    {'name': 'Mohamed Karray', 'controller': TextEditingController(text: '13.5'), 'theme': KidsIconTheme.blue},
    {'name': 'Sarra Dridi', 'controller': TextEditingController(text: '15.0'), 'theme': KidsIconTheme.green},
    {'name': 'Omar Gharbi', 'controller': TextEditingController(text: '11.5'), 'theme': KidsIconTheme.orange},
  ];

  void _submitGrades() {
    setState(() => _isSubmittedAndLocked = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notes soumises et verrouillées pour l\'administration. 🎉')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              /// Header Lottie Hero education (1).json
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [AppColors.cardShadow],
                    border: Border.all(color: const Color(0xFFE7E3F7), width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Saisie des Notes 📝✨', style: AppTextStyles.h3.copyWith(color: AppColors.brandPrimaryDark)),
                            const SizedBox(height: 4),
                            Text('Saisis les moyennes de ta classe et valide le carnet.', style: AppTextStyles.caption),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: Lottie.asset(
                          'assets/lottie/education (1).json',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              /// En-tête de sélection Trimestre & Statut
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedTrimestre,
                        items: ['1er Trimestre', '2ème Trimestre', '3ème Trimestre']
                            .map((t) => DropdownMenuItem(value: t, child: Text(t, style: AppTextStyles.bodyMedium)))
                            .toList(),
                        onChanged: _isSubmittedAndLocked
                            ? null
                            : (val) => setState(() => _selectedTrimestre = val!),
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          filled: true,
                          fillColor: AppColors.inputFill,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    StatusBadge(
                      label: _isSubmittedAndLocked ? 'Verrouillé 🔒' : 'En Saisie ✍️',
                      type: _isSubmittedAndLocked ? StatusBadgeType.info : StatusBadgeType.warning,
                    ),
                  ],
                ),
              ),

              /// Indication d'auto-sauvegarde
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    const Icon(Icons.cloud_done_rounded, size: 18, color: AppColors.statusSuccess),
                    const SizedBox(width: 6),
                    Text(
                      'Sauvegardé automatiquement à 14:32 🟢',
                      style: AppTextStyles.caption.copyWith(color: AppColors.statusSuccess, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              /// Roster d'élèves pour la saisie des notes
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _gradeRows.length,
                  itemBuilder: (context, index) {
                    final row = _gradeRows[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CustomCard(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            KidsIcon(
                              icon: Icons.person_rounded,
                              size: 40,
                              iconSize: 20,
                              colorTheme: row['theme'] as KidsIconTheme,
                              isBubble: true,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                row['name'],
                                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ),
                            SizedBox(
                              width: 90,
                              height: 46,
                              child: TextField(
                                controller: row['controller'],
                                enabled: !_isSubmittedAndLocked,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                textAlign: TextAlign.center,
                                style: AppTextStyles.numeric.copyWith(fontWeight: FontWeight.bold, fontSize: 16),
                                decoration: InputDecoration(
                                  suffixText: '/20',
                                  suffixStyle: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold),
                                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                  filled: true,
                                  fillColor: _isSubmittedAndLocked ? Colors.grey.shade200 : AppColors.inputFill,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              if (!_isSubmittedAndLocked)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: PrimaryButton(
                    label: 'Soumettre et verrouiller les notes 🚀',
                    onPressed: _submitGrades,
                  ),
                ),
            ],
          ),
        ),
      );
  }
}
