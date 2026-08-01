import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/locked_overlay_card.dart';
import '../../shared/widgets/primary_button.dart';

/// Écran D4 : Bulletin / Carnet de Notes Parent (BulletinScreen).
/// Vue des notes par trimestre avec état verrouillé flouté (Locked Overlay) si la saisie par tous les profs n'est pas finalisée.
class ParentBulletinScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const ParentBulletinScreen({super.key, this.onBack});

  @override
  State<ParentBulletinScreen> createState() => _ParentBulletinScreenState();
}

class _ParentBulletinScreenState extends State<ParentBulletinScreen> {
  int _selectedTrimestre = 0; // 0 = T1, 1 = T2 (locked)
  final bool _isT2Locked = true;

  final List<Map<String, dynamic>> _grades = [
    {'subject': 'Mathématiques', 'grade': '16.5', 'coef': '3', 'teacher': 'Mme. Salma Ben Ali'},
    {'subject': 'Langue Arabe', 'grade': '15.0', 'coef': '3', 'teacher': 'M. Hedi Kallel'},
    {'subject': 'Langue Française', 'grade': '14.5', 'coef': '2', 'teacher': 'Mme. Claire Dupuis'},
    {'subject': 'Sciences', 'grade': '17.0', 'coef': '2', 'teacher': 'M. Sami Mansour'},
    {'subject': 'Histoire-Géo', 'grade': '15.5', 'coef': '1.5', 'teacher': 'Mme. Latifa Rekik'},
  ];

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
        title: Text('Bulletin Scolaire', style: AppTextStyles.h2),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              /// Onglets des trimestres
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  children: [
                    _buildTab(0, '1er Trimestre'),
                    const SizedBox(width: 8),
                    _buildTab(1, '2ème Trimestre 🔒'),
                  ],
                ),
              ),

              /// Contenu des notes avec masque de verrouillage optionnel
              Expanded(
                child: LockedOverlayCard(
                  isLocked: _selectedTrimestre == 1 && _isT2Locked,
                  lockMessage: "Encore un peu de patience ! Les notes du 2ème trimestre s'affichent dès que tous les professeurs ont terminé.",
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      /// Carte de moyenne générale
                      CustomCard(
                        accentColor: AppColors.brandPrimary,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('MOYENNE GÉNÉRALE', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold)),
                                Text('15.8 / 20', style: AppTextStyles.h1.copyWith(color: AppColors.brandPrimaryDark)),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.statusSuccess.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text('Mention : Bien ✓', style: AppTextStyles.caption.copyWith(color: AppColors.statusSuccess, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      /// Roster des matières
                      ..._grades.map((g) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: CustomCard(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(g['subject'], style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                                        Text('Coeff: ${g['coef']} • ${g['teacher']}', style: AppTextStyles.caption),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${g['grade']}/20',
                                    style: AppTextStyles.numeric.copyWith(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.brandPrimary),
                                  ),
                                ],
                              ),
                            ),
                          )),
                    ],
                  ),
                ),
              ),

              /// Pied de page bouton Télécharger PDF
              if (_selectedTrimestre == 0 || !_isT2Locked)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: PrimaryButton(
                    label: 'Télécharger le Bulletin (PDF)',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Téléchargement du bulletin officiel...')),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab(int index, String label) {
    final isSelected = index == _selectedTrimestre;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTrimestre = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.brandPrimaryDark : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [if (isSelected) AppColors.cardShadow],
          ),
          child: Center(
            child: Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
