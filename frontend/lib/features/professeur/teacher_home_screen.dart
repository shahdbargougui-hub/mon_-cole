import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/kids_icon.dart';

/// Écran C1 : Accueil Enseignant — contenu uniquement, sans Scaffold ni nav.
/// Le TeacherMainShell fournit le Scaffold et la bottom nav globale.
class TeacherHomeScreen extends StatelessWidget {
  final String teacherName;
  final Function(int sectionIndex) onNavigateToSection;

  const TeacherHomeScreen({
    super.key,
    this.teacherName = "Mme. Salma Ben Ali",
    required this.onNavigateToSection,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.backgroundGradient,
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 20, left: 20, right: 20, top: 12),
          children: [
            // ── En-tête de bienvenue ──────────────────────────────────
            Row(
              children: [
                const KidsIcon(
                  icon: Icons.travel_explore_rounded,
                  size: 52,
                  iconSize: 28,
                  colorTheme: KidsIconTheme.blue,
                  isBubble: true,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bonjour Enseignante 👩‍🏫✨',
                        style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        teacherName,
                        style: AppTextStyles.h2.copyWith(color: AppColors.brandPrimaryDark),
                      ),
                    ],
                  ),
                ),
                
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/'),
                  child: KidsIcon.profile(size: 44, iconSize: 22)),
              ],
            ),
            const SizedBox(height: 16),

            // ── Bannière Lottie Hero ──────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2980B9), Color(0xFF4FACFE)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x402980B9),
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Espace Enseignant 📚',
                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Prête pour les cours !',
                          style: AppTextStyles.h2.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Gère tes classes et tes élèves facilement 🎉',
                          style: AppTextStyles.caption.copyWith(color: Colors.white.withOpacity(0.9)),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 100,
                    height: 100,
                    child: Lottie.asset('assets/lottie/education.json', fit: BoxFit.contain),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // ── Carte Prochain cours ──────────────────────────────────
            CustomCard(
              accentColor: AppColors.roleTeacher,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const StatusBadge(
                        label: 'PROCHAIN COURS EN 25 MIN',
                        type: StatusBadgeType.info,
                      ),
                      Text('09:00 - 10:30', style: AppTextStyles.numeric.copyWith(fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Mathématiques — Classe 5ème A 📐', style: AppTextStyles.h2),
                  const SizedBox(height: 4),
                  Text('Salle 12 • Salle de Géométrie', style: AppTextStyles.caption),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => onNavigateToSection(7),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.roleTeacher,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        icon: const Icon(Icons.fact_check_rounded, color: Colors.white, size: 18),
                        label: Text(
                          'Faire l\'appel',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: () => onNavigateToSection(4),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        icon: const Icon(Icons.edit_note_rounded, size: 18),
                        label: const Text('Saisir notes'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Bannière annonce ──────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.statusWarning.withOpacity(0.15),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.statusWarning, width: 1.5),
              ),
              child: const Row(
                children: [
                  KidsIcon(
                    icon: Icons.campaign_rounded,
                    size: 44,
                    iconSize: 22,
                    colorTheme: KidsIconTheme.orange,
                    isBubble: true,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Conseil de classe du 1er Trimestre 📢',
                        ),
                        Text(
                          'Prévu ce vendredi à 14:00 en salle des profs.',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Grille actions rapides ────────────────────────────────
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.25,
              children: [
                _QuickActionCard(
                  icon: Icons.fact_check_rounded,
                  title: 'Appel Absences',
                  subtitle: '24 élèves présents',
                  theme: KidsIconTheme.green,
                  onTap: () => onNavigateToSection(7),
                ),
                _QuickActionCard(
                  icon: Icons.edit_note_rounded,
                  title: 'Carnet de Notes',
                  subtitle: 'Saisie trimestre',
                  theme: KidsIconTheme.yellow,
                  onTap: () => onNavigateToSection(4),
                ),
                _QuickActionCard(
                  icon: Icons.menu_book_rounded,
                  title: 'Gestion Cours',
                  subtitle: '4 cours publiés',
                  theme: KidsIconTheme.blue,
                  onTap: () => onNavigateToSection(3),
                ),
                _QuickActionCard(
                  icon: Icons.warning_amber_rounded,
                  title: 'Alerte Urgence',
                  subtitle: 'Signaler direction',
                  theme: KidsIconTheme.red,
                  onTap: () => onNavigateToSection(5),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Private helper widget ─────────────────────────────────────────────────────
class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final KidsIconTheme theme;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [AppColors.cardShadow],
          border: Border.all(color: const Color(0xFFE7E3F7), width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            KidsIcon(icon: icon, size: 42, iconSize: 20, colorTheme: theme),
            const Spacer(),
            Text(
              title,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.brandPrimaryDark),
            ),
            Text(subtitle, style: AppTextStyles.caption.copyWith(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}