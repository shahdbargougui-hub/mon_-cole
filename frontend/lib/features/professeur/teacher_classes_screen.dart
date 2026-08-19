import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../core/theme/lottie_registry.dart';

/// Écran C3 : Mes Classes (Roster list & liste des élèves).
/// 
/// Affiche la liste des classes attribuées à l'enseignant avec l'illustration
/// de salle de classe (`classroom.png`) et le trombinoscope des élèves avec leurs avatars (`kid1.png`).
class TeacherClassesScreen extends StatefulWidget {
  /// Callback facultatif déclenché lors du retour arrière.
  final VoidCallback? onBack;

  /// Crée une instance de l'écran de gestion des classes.
  const TeacherClassesScreen({super.key, this.onBack});

  @override
  State<TeacherClassesScreen> createState() => _TeacherClassesScreenState();
}

class _TeacherClassesScreenState extends State<TeacherClassesScreen> {
  String? _selectedClass;

  final List<Map<String, dynamic>> _classes = const [
    {
      'name': 'Classe 5ème A',
      'level': 'Collège • Salle 12',
      'count': 26,
      'avg': '15.4/20',
      'presence': '96%',
      'room': 'Salle de Géométrie',
    },
    {
      'name': 'Classe 6ème B',
      'level': 'Collège • Salle 05',
      'count': 24,
      'avg': '14.8/20',
      'presence': '92%',
      'room': 'Salle d\'Arithmétique',
    },
    {
      'name': 'Classe 4ème C',
      'level': 'Collège • Salle 09',
      'count': 28,
      'avg': '16.1/20',
      'presence': '98%',
      'room': 'Salle Polyvalente',
    },
  ];

  final List<Map<String, String>> _students = const [
    {
      'name': 'Youssef Ben Ammar',
      'avatar': 'Y',
      'avg': '16.5',
      'status': 'Présent',
      'image': AppLottieRegistry.kidAvatar,
    },
    {
      'name': 'Amina Triki',
      'avatar': 'A',
      'avg': '18.0',
      'status': 'Présent',
      'image': AppLottieRegistry.mascotGirl,
    },
    {
      'name': 'Mohamed Karray',
      'avatar': 'M',
      'avg': '13.2',
      'status': 'Retard',
      'image': AppLottieRegistry.kidAvatar,
    },
    {
      'name': 'Sarra Dridi',
      'avatar': 'S',
      'avg': '14.5',
      'status': 'Présent',
      'image': AppLottieRegistry.mascotGirl,
    },
    {
      'name': 'Omar Gharbi',
      'avatar': 'O',
      'avg': '11.0',
      'status': 'Absent',
      'image': AppLottieRegistry.kidAvatar,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.getBackgroundGradient(context),
      ),
      child: SafeArea(
        child: _selectedClass == null ? _buildClassList() : _buildStudentRoster(),
      ),
    );
  }

  /// Construit la vue de sélection des classes avec la bannière salle de classe (`classroom.png`).
  /// 
  /// @return Widget Liste déroulante des classes.
  Widget _buildClassList() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        // Bannière avec image de la salle de classe
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE2DCF8), width: 1.2),
            boxShadow: const [AppColors.cardShadow],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.roleTeacher.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Espace Pédagogique 🏫',
                        style: TextStyle(
                          color: AppColors.roleTeacher,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Mes Classes & Effectifs',
                      style: AppTextStyles.h3.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.brandPrimaryDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '3 classes assignées • 78 élèves au total',
                      style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 85,
                  height: 85,
                  color: Colors.grey.shade100,
                  child: Image.asset(
                    AppLottieRegistry.classroom,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) => const Icon(
                      Icons.meeting_room_rounded,
                      size: 40,
                      color: AppColors.roleTeacher,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Cartes des classes
        ...List.generate(_classes.length, (index) {
          final item = _classes[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: CustomCard(
              accentColor: AppColors.roleTeacher,
              onTap: () => setState(() => _selectedClass = item['name']),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.roleTeacher.withOpacity(0.12),
                    child: Text(
                      item['name'].toString().replaceAll('Classe ', ''),
                      style: AppTextStyles.h3.copyWith(
                        color: AppColors.roleTeacher,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['name'],
                          style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${item['room']} • ${item['count']} Élèves',
                          style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Moyenne : ${item['avg']}',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        'Présence : ${item['presence']}',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.statusSuccess,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondary),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  /// Construit la vue du trombinoscope des élèves avec leurs photos d'élèves (`kid1.png`).
  /// 
  /// @return Widget Liste des élèves inscrits dans la classe choisie.
  Widget _buildStudentRoster() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        // Barre supérieure avec bouton de retour vers la liste des classes
        Row(
          children: [
            IconButton(
              onPressed: () => setState(() => _selectedClass = null),
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                padding: const EdgeInsets.all(8),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedClass ?? '',
                    style: AppTextStyles.h2.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.brandPrimaryDark,
                    ),
                  ),
                  Text(
                    'Trombinoscope & Évaluations des élèves',
                    style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        ...List.generate(_students.length, (index) {
          final student = _students[index];
          final isAbsent = student['status'] == 'Absent';
          final isRetard = student['status'] == 'Retard';

          Color statusColor = AppColors.statusSuccess;
          if (isAbsent) statusColor = AppColors.statusError;
          if (isRetard) statusColor = AppColors.statusWarning;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CustomCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  // Photo / Avatar de l'élève
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 44,
                      height: 44,
                      color: const Color(0xFFFFECE8),
                      child: Image.asset(
                        student['image']!,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, err, stack) => Center(
                          child: Text(
                            student['avatar']!,
                            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student['name']!,
                          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Moyenne actuelle : ${student['avg']}/20',
                          style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      student['status']!,
                      style: AppTextStyles.caption.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
