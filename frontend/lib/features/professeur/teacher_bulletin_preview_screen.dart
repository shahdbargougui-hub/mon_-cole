import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/kids_icon.dart';
import '../../core/theme/lottie_registry.dart';
import '../../shared/widgets/network_lottie.dart';

/// Écran C6 : Aperçu du Bulletin avec Lottie education (1).json & Kids design.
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
      {'subject': 'Mathématiques 📐', 'coef': 3, 'grade': '16.5', 'appreciation': 'Excellent travail', 'theme': KidsIconTheme.purple},
      {'subject': 'Langue Arabe 📖', 'coef': 3, 'grade': '15.0', 'appreciation': 'Très bon niveau', 'theme': KidsIconTheme.blue},
      {'subject': 'Langue Française ✍️', 'coef': 2, 'grade': '14.5', 'appreciation': 'Bonne participation', 'theme': KidsIconTheme.pink},
      {'subject': 'Sciences 🧪', 'coef': 2, 'grade': '17.0', 'appreciation': 'Très curieux et rigoureux', 'theme': KidsIconTheme.green},
      {'subject': 'Histoire-Géo 🌍', 'coef': 1.5, 'grade': '15.5', 'appreciation': 'Bonnes connaissances', 'theme': KidsIconTheme.orange},
    ];

    return Container(
        decoration: BoxDecoration(
          gradient: AppColors.getBackgroundGradient(context),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    /// Header Lottie Hero
                    Container(
                      padding: const EdgeInsets.all(16),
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
                                Text('Bulletin Trimestriel 🏆✨', style: AppTextStyles.h3.copyWith(color: AppColors.brandPrimaryDark)),
                                const SizedBox(height: 4),
                                Text('Vérification et validation avant la publication officielle.', style: AppTextStyles.caption),
                              ],
                            ),
                          ),
                          const AppNetworkLottie(
                            url: AppLottieRegistry.teacherBulletinSuccess,
                            width: 150,
                            height: 150,
                            repeat: false,
                            fallbackIcon: Icons.verified_rounded,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    /// Fiche officielle du bulletin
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
                                  Text('BULLETIN TRIMESTRIEL', style: AppTextStyles.overline.copyWith(color: AppColors.brandPrimaryDark, fontWeight: FontWeight.bold)),
                                  Text(studentName, style: AppTextStyles.h2),
                                  Text(classe, style: AppTextStyles.caption),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.brandPrimary.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  children: [
                                    Text('Moyenne', style: AppTextStyles.caption.copyWith(fontSize: 10, fontWeight: FontWeight.bold)),
                                    Text('15.8', style: AppTextStyles.numeric.copyWith(fontSize: 18, color: AppColors.brandPrimary, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 32),

                          Text('Résultats par Matière 🎯', style: AppTextStyles.h3),
                          const SizedBox(height: 12),

                          ...subjects.map((item) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  children: [
                                    KidsIcon(
                                      icon: Icons.star_rounded,
                                      size: 38,
                                      iconSize: 18,
                                      colorTheme: item['theme'] as KidsIconTheme,
                                      isBubble: true,
                                    ),
                                    const SizedBox(width: 10),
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
                                      child: Text('${item['grade']}/20', style: AppTextStyles.numeric.copyWith(fontWeight: FontWeight.bold, color: AppColors.brandPrimary)),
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

              Padding(
                padding: const EdgeInsets.all(20),
                child: PrimaryButton(
                  label: 'Générer et Télécharger PDF 📄',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Génération du bulletin PDF en cours... 🚀')),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
  }
}
