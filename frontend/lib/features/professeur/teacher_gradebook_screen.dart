import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/status_badge.dart';

/// Écran C5 : Carnet de Notes (Grade Entry / NotesScreen).
/// Permet la saisie numérique des notes par élève, l'auto-sauvegarde et le verrouillage post-soumission.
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
    {'name': 'Youssef Ben Ammar', 'controller': TextEditingController(text: '16.5')},
    {'name': 'Amina Triki', 'controller': TextEditingController(text: '18.0')},
    {'name': 'Mohamed Karray', 'controller': TextEditingController(text: '13.5')},
    {'name': 'Sarra Dridi', 'controller': TextEditingController(text: '15.0')},
    {'name': 'Omar Gharbi', 'controller': TextEditingController(text: '11.5')},
  ];

  /// Soumet définitivement le carnet de notes et verrouille la saisie.
  void _submitGrades() {
    setState(() => _isSubmittedAndLocked = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notes soumises et verrouillées pour l\'administration.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: widget.onBack != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.brandPrimaryDark),
                onPressed: widget.onBack,
              )
            : null,
        title: Text('Carnet de Notes', style: AppTextStyles.h2),
        centerTitle: true,
        actions: [
          if (_isSubmittedAndLocked)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Icon(Icons.lock_rounded, color: AppColors.brandPrimaryDark),
            ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              /// En-tête de sélection Trimestre & Statut
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                    const Icon(Icons.cloud_done_outlined, size: 16, color: AppColors.statusSuccess),
                    const SizedBox(width: 6),
                    Text(
                      'Sauvegardé automatiquement à 14:32',
                      style: AppTextStyles.caption.copyWith(color: AppColors.statusSuccess),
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
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: AppColors.brandPrimary.withOpacity(0.12),
                              child: Text('${index + 1}', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                row['name'],
                                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ),
                            SizedBox(
                              width: 80,
                              height: 44,
                              child: TextField(
                                controller: row['controller'],
                                enabled: !_isSubmittedAndLocked,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                textAlign: TextAlign.center,
                                style: AppTextStyles.numeric.copyWith(fontWeight: FontWeight.bold),
                                decoration: InputDecoration(
                                  suffixText: '/20',
                                  suffixStyle: AppTextStyles.caption,
                                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                  filled: true,
                                  fillColor: _isSubmittedAndLocked ? Colors.grey.shade200 : AppColors.inputFill,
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

              /// Bouton de soumission / verrouillage
              if (!_isSubmittedAndLocked)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: PrimaryButton(
                    label: 'Soumettre et verrouiller les notes',
                    onPressed: _submitGrades,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
