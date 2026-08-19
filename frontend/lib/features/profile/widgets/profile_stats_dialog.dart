import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../shared/models/user_model.dart';
import '../../../shared/widgets/custom_card.dart';
import '../../../shared/widgets/kids_icon.dart';

/// Modal affichant les statistiques clés et métriques de scolarité de l'utilisateur.
/// 
/// Adapte les métriques selon le rôle :
/// - **Professeur** : Nombre de classes, total élèves, moyenne générale des classes, cours en ligne.
/// - **Parent** : Statistiques détaillées de l'enfant sélectionné (Moyenne, Rang, Présence, Devoirs).
class ProfileStatsDialog extends StatelessWidget {
  const ProfileStatsDialog({super.key});

  /// Ouvre la vue des statistiques sous forme de feuille modale.
  /// 
  /// @param context Le contexte de construction Flutter.
  /// @return Future<void>
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ProfileStatsDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final locale = Provider.of<LocaleProvider>(context);
    final user = auth.currentUser;
    final isTeacher = user.role == UserRole.professeur;
    final activeChild = user.activeChild;

    return Container(
      height: MediaQuery.of(context).size.height * 0.80,
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: const [AppColors.cardShadow],
      ),
      child: Column(
        children: [
          // Barre de glissement
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          // En-tête
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.insights_rounded, color: AppColors.brandPrimary, size: 24),
                    const SizedBox(width: 10),
                    Text(
                      locale.translate('my_stats'),
                      style: AppTextStyles.h2Of(context).copyWith(
                        color: AppColors.brandPrimaryDark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (isTeacher) ...[
                  // ─── Statistiques Enseignant ───
                  Text(
                    'Activité Pédagogique & Enseignement 👩‍🏫',
                    style: AppTextStyles.bodyMediumOf(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.brandPrimaryDark,
                    ),
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'Classes Actives',
                          value: '3',
                          subtitle: user.classes.isNotEmpty ? user.classes : '5A, 6B, 4C',
                          colorTheme: KidsIconTheme.purple,
                          icon: Icons.groups_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: _StatCard(
                          title: 'Total Élèves',
                          value: '78',
                          subtitle: 'Élèves suivis',
                          colorTheme: KidsIconTheme.blue,
                          icon: Icons.school_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'Moyenne Générale',
                          value: '14.8/20',
                          subtitle: '+0.6 vs trimestre 1',
                          colorTheme: KidsIconTheme.green,
                          icon: Icons.grade_rounded,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          title: 'Cours Publiés',
                          value: '18',
                          subtitle: 'Documents & Devoirs',
                          colorTheme: KidsIconTheme.orange,
                          icon: Icons.menu_book_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  CustomCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Taux de présence des élèves',
                            style: AppTextStyles.bodyMediumOf(context).copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: 0.94,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.statusSuccess),
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        const SizedBox(height: 8),
                        Text('94% d\'assiduité globale sur les 30 derniers jours',
                            style: AppTextStyles.captionOf(context)),
                      ],
                    ),
                  ),
                ] else ...[
                  // ─── Statistiques Parent (Enfant sélectionné) ───
                  Row(
                    children: [
                      const KidsIcon(
                        icon: Icons.face_rounded,
                        size: 40,
                        iconSize: 22,
                        colorTheme: KidsIconTheme.pink,
                        isBubble: true,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Suivi de ${activeChild?.name ?? "l'enfant"} ⭐',
                              style: AppTextStyles.bodyMediumOf(context).copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.brandPrimaryDark,
                              ),
                            ),
                            Text(
                              'Classe : ${activeChild?.classe ?? "5ème A"}',
                              style: AppTextStyles.captionOf(context),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  const Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'Moyenne Trimestre',
                          value: '16.5/20',
                          subtitle: 'Mention Très Bien',
                          colorTheme: KidsIconTheme.yellow,
                          icon: Icons.star_rounded,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          title: 'Rang en Classe',
                          value: '3ème',
                          subtitle: 'Sur 26 élèves',
                          colorTheme: KidsIconTheme.purple,
                          icon: Icons.emoji_events_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'Taux de Présence',
                          value: '98%',
                          subtitle: '0 absence injustifiée',
                          colorTheme: KidsIconTheme.green,
                          icon: Icons.check_circle_rounded,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          title: 'Devoirs Rendus',
                          value: '24/25',
                          subtitle: '96% de complétion',
                          colorTheme: KidsIconTheme.blue,
                          icon: Icons.assignment_turned_in_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  CustomCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Progression par Matière',
                            style: AppTextStyles.bodyMediumOf(context).copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        _buildSubjectProgress('Mathématiques', 0.88, '17.5/20', AppColors.brandPrimary),
                        const SizedBox(height: 10),
                        _buildSubjectProgress('Français', 0.80, '16.0/20', AppColors.accentCtaEnd),
                        const SizedBox(height: 10),
                        _buildSubjectProgress('Sciences & Découverte', 0.90, '18.0/20', AppColors.statusSuccess),
                        const SizedBox(height: 10),
                        _buildSubjectProgress('Arabe', 0.75, '15.0/20', AppColors.statusWarning),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectProgress(String subject, double progress, String note, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(subject, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            Text(note, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color)),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey.shade200,
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final KidsIconTheme colorTheme;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.colorTheme,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.getBorder(context).withOpacity(0.5)),
        boxShadow: const [AppColors.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KidsIcon(icon: icon, size: 36, iconSize: 20, colorTheme: colorTheme),
          const SizedBox(height: 10),
          Text(value, style: AppTextStyles.h2Of(context).copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(title, style: AppTextStyles.captionOf(context).copyWith(fontWeight: FontWeight.w600)),
          Text(subtitle, style: AppTextStyles.captionOf(context).copyWith(color: AppColors.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}
