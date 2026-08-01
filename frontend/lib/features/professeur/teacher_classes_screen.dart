import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';

/// Écran C3 : Mes Classes (Roster list & liste des élèves).
/// Affiche la liste des classes attribuées à l'enseignant et la liste d'élèves pour chaque classe.
class TeacherClassesScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const TeacherClassesScreen({super.key, this.onBack});

  @override
  State<TeacherClassesScreen> createState() => _TeacherClassesScreenState();
}

class _TeacherClassesScreenState extends State<TeacherClassesScreen> {
  String? _selectedClass;

  final List<Map<String, dynamic>> _classes = [
    {'name': 'Classe 5ème A', 'count': 26, 'avg': '15.4/20', 'presence': '96%'},
    {'name': 'Classe 6ème B', 'count': 24, 'avg': '14.8/20', 'presence': '92%'},
    {'name': 'Classe 4ème C', 'count': 28, 'avg': '16.1/20', 'presence': '98%'},
  ];

  final List<Map<String, String>> _students = [
    {'name': 'Youssef Ben Ammar', 'avatar': 'Y', 'avg': '16.5', 'status': 'Présent'},
    {'name': 'Amina Triki', 'avatar': 'A', 'avg': '18.0', 'status': 'Présent'},
    {'name': 'Mohamed Karray', 'avatar': 'M', 'avg': '13.2', 'status': 'Retard'},
    {'name': 'Sarra Dridi', 'avatar': 'S', 'avg': '14.5', 'status': 'Présent'},
    {'name': 'Omar Gharbi', 'avatar': 'O', 'avg': '11.0', 'status': 'Absent'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: widget.onBack != null || _selectedClass != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.brandPrimaryDark),
                onPressed: () {
                  if (_selectedClass != null) {
                    setState(() => _selectedClass = null);
                  } else if (widget.onBack != null) {
                    widget.onBack!();
                  }
                },
              )
            : null,
        title: Text(_selectedClass ?? 'Mes Classes', style: AppTextStyles.h2),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: _selectedClass == null ? _buildClassList() : _buildStudentRoster(),
        ),
      ),
    );
  }

  /// Vue des cartes de classes
  Widget _buildClassList() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _classes.length,
      itemBuilder: (context, index) {
        final item = _classes[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: CustomCard(
            accentColor: AppColors.roleTeacher,
            onTap: () => setState(() => _selectedClass = item['name']),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.roleTeacher.withOpacity(0.15),
                  child: Text(
                    item['name'].substring(7, 8),
                    style: AppTextStyles.h2.copyWith(color: AppColors.roleTeacher),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['name'], style: AppTextStyles.h3),
                      Text('${item['count']} Élèves inscrits', style: AppTextStyles.caption),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Moyenne: ${item['avg']}', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                    Text('Présence: ${item['presence']}', style: AppTextStyles.caption.copyWith(color: AppColors.statusSuccess)),
                  ],
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.textSecondary),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Vue du trombinoscope des élèves
  Widget _buildStudentRoster() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _students.length,
      itemBuilder: (context, index) {
        final student = _students[index];
        final isAbsent = student['status'] == 'Absent';

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: CustomCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.brandPrimary.withOpacity(0.15),
                  child: Text(student['avatar']!, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(student['name']!, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                      Text('Moyenne actuelle : ${student['avg']}/20', style: AppTextStyles.caption),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isAbsent ? AppColors.statusError.withOpacity(0.15) : AppColors.statusSuccess.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    student['status']!,
                    style: AppTextStyles.caption.copyWith(
                      color: isAbsent ? AppColors.statusError : AppColors.statusSuccess,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
