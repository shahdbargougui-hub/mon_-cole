import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/status_badge.dart';

/// Écran D7 : Liste des Enseignants & Contact Rapide (ParentTeachersListScreen).
/// Annuaire pédagogique des professeurs de l'enfant avec bouton de démarrage de discussion.
class ParentTeachersListScreen extends StatelessWidget {
  final VoidCallback? onBack;

  /// Callback pour ouvrir la messagerie avec un enseignant donné
  final Function(String teacherName)? onMessageTeacher;

  const ParentTeachersListScreen({
    super.key,
    this.onBack,
    this.onMessageTeacher,
  });

  final List<Map<String, String>> _teachers = const [
    {
      'name': 'Mme. Salma Ben Ali',
      'subject': 'Mathématiques & Géométrie',
      'email': 'salma.benali@ecole.tn',
      'status': 'En ligne',
    },
    {
      'name': 'M. Hedi Kallel',
      'subject': 'Langue Arabe',
      'email': 'hedi.kallel@ecole.tn',
      'status': 'Hors ligne',
    },
    {
      'name': 'Mme. Claire Dupuis',
      'subject': 'Langue Française',
      'email': 'claire.dupuis@ecole.tn',
      'status': 'En ligne',
    },
    {
      'name': 'M. Sami Mansour',
      'subject': 'Sciences & Technologie',
      'email': 'sami.mansour@ecole.tn',
      'status': 'Hors ligne',
    },
    {
      'name': 'Mme. Latifa Rekik',
      'subject': 'Histoire & Géographie',
      'email': 'latifa.rekik@ecole.tn',
      'status': 'En ligne',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        title: Text('Mes Enseignants', style: AppTextStyles.h2),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: _teachers.length,
            itemBuilder: (context, index) {
              final teacher = _teachers[index];
              final isOnline = teacher['status'] == 'En ligne';

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: CustomCard(
                  child: Row(
                    children: [
                      // Avatar avec indicateur de présence
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor:
                                AppColors.roleTeacher.withOpacity(0.15),
                            child: Text(
                              teacher['name']![0],
                              style: AppTextStyles.h2
                                  .copyWith(color: AppColors.roleTeacher),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: isOnline
                                    ? AppColors.statusSuccess
                                    : AppColors.textSecondary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Colors.white, width: 2),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 16),

                      // Informations de l'enseignant
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              teacher['name']!,
                              style: AppTextStyles.bodyMedium
                                  .copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 2),
                            Text(teacher['subject']!,
                                style: AppTextStyles.caption),
                            const SizedBox(height: 4),
                            StatusBadge(
                              label: teacher['status']!,
                              type: isOnline
                                  ? StatusBadgeType.success
                                  : StatusBadgeType.info,
                            ),
                          ],
                        ),
                      ),

                      // Bouton contacter
                      IconButton(
                        onPressed: () {
                          if (onMessageTeacher != null) {
                            onMessageTeacher!(teacher['name']!);
                          }
                        },
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.roleTeacher.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.chat_bubble_outline_rounded,
                            color: AppColors.roleTeacher,
                            size: 20,
                          ),
                        ),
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
