import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/custom_text_field.dart';
import '../../shared/widgets/kids_icon.dart';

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

/// Écran C4 : Gestion des Cours (TeacherCoursesScreen) avec Lottie Chemistry Class.json & Kids design.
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
      title: 'Chapitre 3 : Les Fractions et Décimaux 📐',
      subject: 'Mathématiques • 5ème A',
      type: 'pdf',
      date: '10 Octobre 2026',
    ),
    CourseItem(
      id: '2',
      title: 'Vidéo Explicative : La Géométrie 🎥',
      subject: 'Géométrie • 6ème B',
      type: 'video',
      date: '08 Octobre 2026',
    ),
    CourseItem(
      id: '3',
      title: 'Quiz Rapide : Équations du 1er Degré ⚡',
      subject: 'Mathématiques • 5ème A',
      type: 'quiz',
      date: '05 Octobre 2026',
    ),
  ];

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
            Text('Ajouter un Nouveau Cours 📚✨', style: AppTextStyles.h2),
            const SizedBox(height: 16),
            CustomTextField(label: 'Titre du cours', controller: titleController),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.brandPrimary),
                    label: const Text('Joindre PDF'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.quiz_rounded, color: AppColors.brandPrimary),
                    label: const Text('Créer Quiz'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Publier le cours 🚀',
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddCourseSheet,
        backgroundColor: const Color(0xFFFF8A50),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text('Ajouter un cours 🚀', style: AppTextStyles.bodyMedium.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.getBackgroundGradient(context),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              /// Header Hero Lottie Animation Chemistry Class.json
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
                          Text('Publie tes cours ! 🧪✨', style: AppTextStyles.h3.copyWith(color: AppColors.brandPrimaryDark)),
                          const SizedBox(height: 4),
                          Text('Ajoute des fiches PDF, des explications et des quiz amusants.', style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 90,
                      height: 90,
                      child: Lottie.asset(
                        'assets/lottie/Chemistry Class.json',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              ...List.generate(_courses.length, (index) {
                final course = _courses[index];
                IconData typeIcon;
                KidsIconTheme theme;

                switch (course.type) {
                  case 'video':
                    typeIcon = Icons.play_circle_fill_rounded;
                    theme = KidsIconTheme.red;
                    break;
                  case 'quiz':
                    typeIcon = Icons.quiz_rounded;
                    theme = KidsIconTheme.orange;
                    break;
                  case 'pdf':
                  default:
                    typeIcon = Icons.picture_as_pdf_rounded;
                    theme = KidsIconTheme.blue;
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: CustomCard(
                    child: Row(
                      children: [
                        KidsIcon(
                          icon: typeIcon,
                          size: 46,
                          iconSize: 24,
                          colorTheme: theme,
                          isBubble: true,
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
                        const KidsIcon(
                          icon: Icons.more_vert_rounded,
                          size: 34,
                          iconSize: 18,
                          colorTheme: KidsIconTheme.purple,
                          isBubble: true,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
