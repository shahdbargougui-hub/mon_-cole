import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/status_badge.dart';

/// Écran C1 : Accueil Enseignant (Home).
/// Tableau de bord principal pour l'enseignant incluant le prochain cours, le compte à rebours et la grille d'actions rapides.
class TeacherHomeScreen extends StatelessWidget {
  /// Nom de l'enseignant
  final String teacherName;

  /// Navigation vers une section spécifique (0=Planning, 1=Classes, 2=Cours, 3=Notes, 4=Absences, 5=Alerte)
  final Function(int sectionIndex) onNavigateToSection;

  /// Crée une instance de [TeacherHomeScreen].
  const TeacherHomeScreen({
    super.key,
    this.teacherName = "Mme. Salma Ben Ali",
    required this.onNavigateToSection,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              /// En-tête de bienvenue
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.roleTeacher.withOpacity(0.2),
                    child: const Icon(Icons.person_rounded, color: AppColors.roleTeacher, size: 30),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bonjour 👋', style: AppTextStyles.caption),
                        Text(
                          teacherName,
                          style: AppTextStyles.h2.copyWith(color: AppColors.brandPrimaryDark),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_none_rounded, color: AppColors.brandPrimaryDark),
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 20),

              /// Carte "Prochain cours" avec compte à rebours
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
                    Text('Mathématiques — Classe 5ème A', style: AppTextStyles.h2),
                    const SizedBox(height: 4),
                    Text('Salle 12 • Salle de Géométrie', style: AppTextStyles.caption),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => onNavigateToSection(4), // Appel d'appel
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.roleTeacher,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.fact_check_rounded, color: Colors.white, size: 18),
                          label: Text('Faire l\'appel', style: AppTextStyles.bodyMedium.copyWith(color: Colors.white, fontSize: 13)),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton.icon(
                          onPressed: () => onNavigateToSection(3), // Carnet de notes
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

              /// Bannière d'annonce importante
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.statusWarning.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.statusWarning, width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.campaign_rounded, color: AppColors.statusWarning, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Conseil de classe du 1er Trimestre', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                          Text('Prévu ce vendredi à 14:00 en salle des profs.', style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              /// Grille d'actions rapides (Cours, Notes, Absences, Alerte)
              Text('Actions Rapides ⚡', style: AppTextStyles.h2.copyWith(color: AppColors.brandPrimaryDark)),
              const SizedBox(height: 14),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.3,
                children: [
                  _buildQuickActionCard(
                    icon: Icons.menu_book_rounded,
                    title: 'Gestion Cours',
                    subtitle: '4 cours publiés',
                    color: AppColors.roleTeacher,
                    onTap: () => onNavigateToSection(2),
                  ),
                  _buildQuickActionCard(
                    icon: Icons.grade_rounded,
                    title: 'Carnet de Notes',
                    subtitle: 'Saisie trimestre',
                    color: AppColors.brandPrimary,
                    onTap: () => onNavigateToSection(3),
                  ),
                  _buildQuickActionCard(
                    icon: Icons.check_box_outlined,
                    title: 'Appel Absences',
                    subtitle: '24 élèves présents',
                    color: AppColors.statusSuccess,
                    onTap: () => onNavigateToSection(4),
                  ),
                  _buildQuickActionCard(
                    icon: Icons.warning_amber_rounded,
                    title: 'Alerte Urgence',
                    subtitle: 'Signaler direction',
                    color: AppColors.statusError,
                    onTap: () => onNavigateToSection(5),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [AppColors.cardShadow],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const Spacer(),
            Text(title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, fontSize: 14)),
            Text(subtitle, style: AppTextStyles.caption.copyWith(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
