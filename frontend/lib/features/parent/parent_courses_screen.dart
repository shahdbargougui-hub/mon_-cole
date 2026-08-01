import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/status_badge.dart';

/// Modèle d'un support de cours disponible pour l'enfant.
class CourseResource {
  final String id;
  final String title;
  final String subject;
  final String type; // 'pdf', 'video', 'quiz'
  final String date;
  final bool isNew;

  const CourseResource({
    required this.id,
    required this.title,
    required this.subject,
    required this.type,
    required this.date,
    this.isNew = false,
  });
}

/// Écran D5 : Bibliothèque de Cours Parent (ParentCoursesScreen).
/// Affiche les supports de cours publiés par les enseignants : PDF, vidéos et exercices (filtrables).
class ParentCoursesScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const ParentCoursesScreen({super.key, this.onBack});

  @override
  State<ParentCoursesScreen> createState() => _ParentCoursesScreenState();
}

class _ParentCoursesScreenState extends State<ParentCoursesScreen> {
  String _filterType = 'Tous';
  final List<String> _filterOptions = ['Tous', 'PDF', 'Vidéo', 'Quiz'];

  final List<CourseResource> _resources = const [
    CourseResource(
      id: '1',
      title: 'Chapitre 3 : Les Fractions et Décimaux',
      subject: 'Mathématiques • Mme. Ben Ali',
      type: 'pdf',
      date: '10 Oct 2026',
      isNew: true,
    ),
    CourseResource(
      id: '2',
      title: 'Vidéo : Géométrie dans l\'Espace',
      subject: 'Géométrie • Mme. Ben Ali',
      type: 'video',
      date: '08 Oct 2026',
    ),
    CourseResource(
      id: '3',
      title: 'Quiz Rapide : Équations du 1er Degré',
      subject: 'Mathématiques • Mme. Ben Ali',
      type: 'quiz',
      date: '05 Oct 2026',
    ),
    CourseResource(
      id: '4',
      title: 'Résumé du Chapitre 2 : La Photosynthèse',
      subject: 'Sciences • M. Mansour',
      type: 'pdf',
      date: '03 Oct 2026',
      isNew: true,
    ),
  ];

  /// Retourne les ressources filtrées selon le type sélectionné.
  List<CourseResource> get _filteredResources {
    if (_filterType == 'Tous') return _resources;
    final typeMap = {'PDF': 'pdf', 'Vidéo': 'video', 'Quiz': 'quiz'};
    return _resources.where((r) => r.type == typeMap[_filterType]).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: widget.onBack != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: AppColors.brandPrimaryDark),
                onPressed: widget.onBack,
              )
            : null,
        title: Text('Bibliothèque de Cours', style: AppTextStyles.h2),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Filtres par type
              SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  itemCount: _filterOptions.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final option = _filterOptions[index];
                    final isSelected = _filterType == option;
                    return GestureDetector(
                      onTap: () =>
                          setState(() => _filterType = option),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.brandPrimaryDark
                              : AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [if (isSelected) AppColors.cardShadow],
                        ),
                        child: Text(
                          option,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: isSelected
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),

              // Liste des ressources
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _filteredResources.length,
                  itemBuilder: (context, index) {
                    final res = _filteredResources[index];
                    IconData typeIcon;
                    Color typeColor;

                    switch (res.type) {
                      case 'video':
                        typeIcon = Icons.play_circle_fill_rounded;
                        typeColor = AppColors.statusError;
                        break;
                      case 'quiz':
                        typeIcon = Icons.quiz_rounded;
                        typeColor = AppColors.statusWarning;
                        break;
                      default:
                        typeIcon = Icons.picture_as_pdf_rounded;
                        typeColor = AppColors.roleTeacher;
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: CustomCard(
                        accentColor: typeColor,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content:
                                    Text('Ouverture de : ${res.title}')),
                          );
                        },
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: typeColor.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(typeIcon,
                                  color: typeColor, size: 28),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          res.title,
                                          style: AppTextStyles.bodyMedium
                                              .copyWith(
                                                  fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      if (res.isNew)
                                        const StatusBadge(
                                            label: 'Nouveau',
                                            type: StatusBadgeType.success),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(res.subject,
                                      style: AppTextStyles.caption),
                                  Text(res.date,
                                      style: AppTextStyles.caption.copyWith(
                                          fontSize: 11,
                                          color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                            const Icon(Icons.download_rounded,
                                color: AppColors.textSecondary, size: 20),
                          ],
                        ),
                      ),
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
