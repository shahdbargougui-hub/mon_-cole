import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/locked_overlay_card.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/kids_icon.dart';
import '../../core/theme/lottie_registry.dart';
import '../../shared/widgets/network_lottie.dart';

/// Écran D4 : Bulletin / Carnet de Notes Parent (ParentBulletinScreen) avec Lottie education (1).json & Kids design.
class ParentBulletinScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const ParentBulletinScreen({super.key, this.onBack});

  @override
  State<ParentBulletinScreen> createState() => _ParentBulletinScreenState();
}

class _ParentBulletinScreenState extends State<ParentBulletinScreen> {
  bool _isDownloading = false;
  int _selectedTrimestre = 0;
  final bool _isT2Locked = true;

  final List<Map<String, dynamic>> _grades = [
    {
      'subject': 'Mathématiques 📐',
      'grade': '16.5',
      'coef': '3',
      'teacher': 'Mme. Salma Ben Ali',
      'theme': KidsIconTheme.purple,
    },
    {
      'subject': 'Langue Arabe 📖',
      'grade': '15.0',
      'coef': '3',
      'teacher': 'M. Hedi Kallel',
      'theme': KidsIconTheme.blue,
    },
    {
      'subject': 'Langue Française ✍️',
      'grade': '14.5',
      'coef': '2',
      'teacher': 'Mme. Claire Dupuis',
      'theme': KidsIconTheme.pink,
    },
    {
      'subject': 'Sciences 🧪',
      'grade': '17.0',
      'coef': '2',
      'teacher': 'M. Sami Mansour',
      'theme': KidsIconTheme.green,
    },
    {
      'subject': 'Histoire-Géo 🌍',
      'grade': '15.5',
      'coef': '1.5',
      'teacher': 'Mme. Latifa Rekik',
      'theme': KidsIconTheme.orange,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: widget.onBack != null
          ? AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                onPressed: widget.onBack,
              ),
            )
          : null,
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.getBackgroundGradient(context),
        ),
        child: SafeArea(
          child: Column(
            children: [
              /// Header Hero Lottie Animation education (1).json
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
                            Text(
                              'Résultats & Félicitations ! 🏆',
                              style: AppTextStyles.h3.copyWith(color: AppColors.brandPrimaryDark),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Consultez le bulletin trimestriel et les mentions des profs.',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                      AppNetworkLottie(
                        url: AppLottieRegistry.parentBulletinDownloadProgress,
                        width: 70,
                        height: 70,
                        fallbackIcon: Icons.picture_as_pdf_rounded,
                      ),
                    ],
                  ),
                ),
              ),

              /// Onglets des trimestres
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    _buildTab(0, '1er Trimestre ⭐'),
                    const SizedBox(width: 8),
                    _buildTab(1, '2ème Trimestre 🔒'),
                  ],
                ),
              ),

              /// Contenu des notes
              Expanded(
                child: LockedOverlayCard(
                  isLocked: _selectedTrimestre == 1 && _isT2Locked,
                  lockMessage:
                      "Encore un peu de patience ! Les notes du 2ème trimestre s'affichent dès que tous les professeurs ont terminé.",
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      /// Carte de moyenne générale
                      CustomCard(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MOYENNE GÉNÉRALE 🎯',
                                  style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '15.8 / 20',
                                  style: AppTextStyles.h1.copyWith(color: AppColors.brandPrimaryDark),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.statusSuccess.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                'Mention : Bien 🎉',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.statusSuccess,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      /// Roster des matières
                      ..._grades.map(
                        (g) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: CustomCard(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                KidsIcon(
                                  icon: Icons.star_rounded,
                                  size: 44,
                                  iconSize: 22,
                                  colorTheme: g['theme'] as KidsIconTheme,
                                  isBubble: true,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        g['subject'],
                                        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        'Coeff: ${g['coef']} • ${g['teacher']}',
                                        style: AppTextStyles.caption,
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${g['grade']}/20',
                                  style: AppTextStyles.numeric.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                    color: AppColors.brandPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (_selectedTrimestre == 0 || !_isT2Locked)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: PrimaryButton(
                    label: 'Télécharger le Bulletin (PDF) 📄',
                    isLoading: _isDownloading,
                    loadingLottieUrl: AppLottieRegistry.parentBulletinDownloadProgress,
                    onPressed: () {
                      setState(() => _isDownloading = true);
                      Future.delayed(const Duration(milliseconds: 1500), () {
                        if (mounted) {
                          setState(() => _isDownloading = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Téléchargement du bulletin officiel réussi ! 📄✨'),
                            ),
                          );
                        }
                      });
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
            borderRadius: BorderRadius.circular(20),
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