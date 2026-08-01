import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/status_badge.dart';

/// Écran D2 : Fiche Académique de l'Enfant (ChildDetailScreen).
/// Vue synthèse du dossier scolaire complet : progression, absences, comportement, enseignants.
class ParentChildDetailScreen extends StatelessWidget {
  /// Nom de l'enfant concerné
  final String childName;

  /// Classe de l'enfant
  final String childClass;

  /// Callback retour
  final VoidCallback? onBack;

  /// Crée une instance de [ParentChildDetailScreen].
  const ParentChildDetailScreen({
    super.key,
    this.childName = 'Youssef Ben Ammar',
    this.childClass = '5ème A',
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: onBack != null
              ? IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: AppColors.brandPrimaryDark),
                  onPressed: onBack,
                )
              : null,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(childName, style: AppTextStyles.h2),
              Text(childClass,
                  style: AppTextStyles.caption
                      .copyWith(color: AppColors.textSecondary)),
            ],
          ),
          bottom: TabBar(
            labelStyle: AppTextStyles.bodyMedium
                .copyWith(fontWeight: FontWeight.w600, fontSize: 13),
            unselectedLabelStyle:
                AppTextStyles.bodyMedium.copyWith(fontSize: 13),
            labelColor: AppColors.brandPrimary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.brandPrimary,
            indicatorWeight: 3,
            tabs: const [
              Tab(text: 'Résumé'),
              Tab(text: 'Absences'),
              Tab(text: 'Matières'),
            ],
          ),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.backgroundGradient,
          ),
          child: TabBarView(
            children: [
              _buildSummaryTab(),
              _buildAbsencesTab(),
              _buildSubjectsTab(),
            ],
          ),
        ),
      ),
    );
  }

  /// Onglet Résumé : Statistiques globales de l'élève
  Widget _buildSummaryTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Carte de progression visuelle
        CustomCard(
          accentColor: AppColors.brandPrimary,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Progression Trimestrielle 📈',
                  style: AppTextStyles.h3),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatBubble('15.8', 'Moy. T1', AppColors.brandPrimary),
                  _buildStatBubble('16.2', 'Moy. T2', AppColors.statusSuccess),
                  _buildStatBubble('—', 'Moy. T3', AppColors.textSecondary),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: const LinearProgressIndicator(
                  value: 0.81,
                  backgroundColor: AppColors.inputFill,
                  color: AppColors.brandPrimary,
                  minHeight: 10,
                ),
              ),
              const SizedBox(height: 6),
              Text('Progression générale : 81%',
                  style: AppTextStyles.caption
                      .copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Comportement et présence
        Row(
          children: [
            Expanded(
              child: CustomCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Icon(Icons.check_circle_outline_rounded,
                        color: AppColors.statusSuccess, size: 32),
                    const SizedBox(height: 8),
                    Text('96%',
                        style: AppTextStyles.h1
                            .copyWith(color: AppColors.statusSuccess)),
                    Text('Présence',
                        style: AppTextStyles.caption),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: CustomCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Icon(Icons.sentiment_satisfied_alt_rounded,
                        color: AppColors.statusWarning, size: 32),
                    const SizedBox(height: 8),
                    Text('Bien',
                        style: AppTextStyles.h1
                            .copyWith(color: AppColors.statusWarning)),
                    Text('Comportement',
                        style: AppTextStyles.caption),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Onglet Absences : Liste chronologique des absences
  Widget _buildAbsencesTab() {
    final absences = [
      {'date': '10 Oct 2026', 'motif': 'Maladie / Fièvre', 'justifie': true},
      {'date': '02 Sep 2026', 'motif': 'Non justifié', 'justifie': false},
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (absences.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.only(top: 40),
              child: Text('Aucune absence enregistrée 🎉'),
            ),
          )
        else
          ...absences.map((a) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CustomCard(
                  accentColor: (a['justifie'] as bool)
                      ? AppColors.statusWarning
                      : AppColors.statusError,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a['date'] as String,
                                style: AppTextStyles.bodyMedium
                                    .copyWith(fontWeight: FontWeight.bold)),
                            Text(a['motif'] as String,
                                style: AppTextStyles.caption),
                          ],
                        ),
                      ),
                      StatusBadge(
                        label: (a['justifie'] as bool)
                            ? 'Justifiée'
                            : 'Non justifiée',
                        type: (a['justifie'] as bool)
                            ? StatusBadgeType.warning
                            : StatusBadgeType.error,
                      ),
                    ],
                  ),
                ),
              )),
      ],
    );
  }

  /// Onglet Matières : Résultats par discipline
  Widget _buildSubjectsTab() {
    final subjects = [
      {'s': 'Mathématiques', 'g': '16.5', 'c': AppColors.roleTeacher},
      {'s': 'Langue Arabe', 'g': '15.0', 'c': AppColors.brandPrimary},
      {'s': 'Langue Française', 'g': '14.5', 'c': AppColors.statusWarning},
      {'s': 'Sciences', 'g': '17.0', 'c': AppColors.statusSuccess},
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: subjects
          .map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CustomCard(
                  accentColor: item['c'] as Color,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                          child: Text(item['s'] as String,
                              style: AppTextStyles.bodyMedium
                                  .copyWith(fontWeight: FontWeight.bold))),
                      Text('${item['g']}/20',
                          style: AppTextStyles.numeric.copyWith(
                              fontWeight: FontWeight.bold,
                              color: item['c'] as Color)),
                    ],
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildStatBubble(String value, String label, Color color) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.12),
          ),
          child: Center(
            child: Text(value,
                style: AppTextStyles.h2.copyWith(
                    color: color, fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 6),
        Text(label,
            style:
                AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
      ],
    );
  }
}
