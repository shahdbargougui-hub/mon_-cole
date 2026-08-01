import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/custom_text_field.dart';

/// Structure d'un cours.
class CourseItem {
  final String id;
  final String title;
  final String subject;
  final String type; // 'pdf', 'video', 'quiz'
  final String date;

  CourseItem({
    required this.id,
    required this.title,
    required this.subject,
    required this.type,
    required this.date,
  });
}

/// Écran C4 : Gestion des Cours et Quizz (CoursProfScreen).
/// Permet la publication de cours (PDF, Vidéo) et la création de QCM interactifs.
class TeacherCoursesScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const TeacherCoursesScreen({super.key, this.onBack});

  @override
  State<TeacherCoursesScreen> createState() => _TeacherCoursesScreenState();
}

class _TeacherCoursesScreenState extends State<TeacherCoursesScreen> {
  final List<CourseItem> _courses = [
    CourseItem(
      id: '1',
      title: 'Chapitre 3 : Les Fractions et Décimaux',
      subject: 'Mathématiques • 5ème A',
      type: 'pdf',
      date: '10 Octobre 2026',
    ),
    CourseItem(
      id: '2',
      title: 'Vidéo Explicative : La Géométrie dans l\'Espace',
      subject: 'Géométrie • 6ème B',
      type: 'video',
      date: '08 Octobre 2026',
    ),
    CourseItem(
      id: '3',
      title: 'Quiz Rapide : Équations du 1er Degré',
      subject: 'Mathématiques • 5ème A',
      type: 'quiz',
      date: '05 Octobre 2026',
    ),
  ];

  /// Ouvre la feuille modale pour ajouter un cours
  void _openAddCourseSheet() {
    final titleController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Ajouter un Nouveau Cours 📚', style: AppTextStyles.h2),
            const SizedBox(height: 16),
            CustomTextField(label: 'Titre du cours', controller: titleController),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.picture_as_pdf_rounded),
                    label: const Text('Joindre PDF'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.quiz_rounded),
                    label: const Text('Créer Quiz'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Publier le cours',
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  setState(() {
                    _courses.insert(
                      0,
                      CourseItem(
                        id: DateTime.now().toString(),
                        title: titleController.text,
                        subject: 'Mathématiques • 5ème A',
                        type: 'pdf',
                        date: 'Aujourd\'hui',
                      ),
                    );
                  });
                }
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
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
        title: Text('Gestion des Cours', style: AppTextStyles.h2),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddCourseSheet,
        backgroundColor: AppColors.accentCtaEnd,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text('Ajouter un cours', style: AppTextStyles.bodyMedium.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: _courses.length,
            itemBuilder: (context, index) {
              final course = _courses[index];
              IconData typeIcon;
              Color typeColor;

              switch (course.type) {
                case 'video':
                  typeIcon = Icons.play_circle_fill_rounded;
                  typeColor = AppColors.statusError;
                  break;
                case 'quiz':
                  typeIcon = Icons.quiz_rounded;
                  typeColor = AppColors.statusWarning;
                  break;
                case 'pdf':
                default:
                  typeIcon = Icons.picture_as_pdf_rounded;
                  typeColor = AppColors.roleTeacher;
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: CustomCard(
                  accentColor: typeColor,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: typeColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(typeIcon, color: typeColor, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(course.title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(course.subject, style: AppTextStyles.caption),
                            Text(course.date, style: AppTextStyles.caption.copyWith(fontSize: 11, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.more_vert_rounded, color: AppColors.textSecondary),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
