import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/primary_button.dart';

/// Écran C6 : Aperçu et Génération du Bulletin (Génération Bulletin / Report Card Preview).
/// Affiche la fiche de bulletin trimestriel mise en page pour validation avant export PDF.
class TeacherBulletinPreviewScreen extends StatelessWidget {
  final String studentName;
  final String classe;
  final VoidCallback? onBack;

  const TeacherBulletinPreviewScreen({
    super.key,
    this.studentName = "Youssef Ben Ammar",
    this.classe = "Classe 5ème A",
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> subjects = [
      {'subject': 'Mathématiques', 'coef': 3, 'grade': '16.5', 'appreciation': 'Excellent travail'},
      {'subject': 'Langue Arabe', 'coef': 3, 'grade': '15.0', 'appreciation': 'Très bon niveau'},
      {'subject': 'Langue Française', 'coef': 2, 'grade': '14.5', 'appreciation': 'Bonne participation'},
      {'subject': 'Sciences', 'coef': 2, 'grade': '17.0', 'appreciation': 'Très curieux et rigoureux'},
      {'subject': 'Histoire-Géo', 'coef': 1.5, 'grade': '15.5', 'appreciation': 'Bonnes connaissances'},
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: onBack != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.brandPrimaryDark),
                onPressed: onBack,
              )
            : null,
        title: Text('Aperçu du Bulletin', style: AppTextStyles.h2),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    /// Fiche officielle du bulletin (Card)
                    CustomCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('BULLETIN TRIMESTRIEL', style: AppTextStyles.overline.copyWith(color: AppColors.brandPrimaryDark)),
                                  Text(studentName, style: AppTextStyles.h2),
                                  Text(classe, style: AppTextStyles.caption),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.brandPrimary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  children: [
                                    Text('Moyenne', style: AppTextStyles.caption.copyWith(fontSize: 10)),
                                    Text('15.8', style: AppTextStyles.numeric.copyWith(fontSize: 18, color: AppColors.brandPrimary)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 32),

                          /// Tableau des matières
                          Text('Résultats par Matière', style: AppTextStyles.h3),
                          const SizedBox(height: 12),

                          ...subjects.map((item) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(item['subject'], style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                                          Text('Coeff: ${item['coef']}', style: AppTextStyles.caption.copyWith(fontSize: 11)),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text('${item['grade']}/20', style: AppTextStyles.numeric.copyWith(fontWeight: FontWeight.bold)),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: Text(item['appreciation'], style: AppTextStyles.caption),
                                    ),
                                  ],
                                ),
                              )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              /// Action de génération PDF
              Padding(
                padding: const EdgeInsets.all(20),
                child: PrimaryButton(
                  label: 'Générer et Télécharger PDF 📄',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Génération du bulletin PDF en cours...')),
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
}
