import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/primary_button.dart';

/// Statut de présence d'un élève.
enum AttendanceStatus { present, absent, retard }

/// Écran C7 : Saisie des Absences (Attendance).
/// Roster d'appel d'élèves avec sélecteur 3 positions (Présent ✓, Absent ✕, Retard ●) et raccourci "Tout présent".
class TeacherAttendanceScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const TeacherAttendanceScreen({super.key, this.onBack});

  @override
  State<TeacherAttendanceScreen> createState() => _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen> {
  final List<Map<String, dynamic>> _students = [
    {'name': 'Youssef Ben Ammar', 'status': AttendanceStatus.present},
    {'name': 'Amina Triki', 'status': AttendanceStatus.present},
    {'name': 'Mohamed Karray', 'status': AttendanceStatus.retard},
    {'name': 'Sarra Dridi', 'status': AttendanceStatus.absent},
    {'name': 'Omar Gharbi', 'status': AttendanceStatus.present},
  ];

  /// Applique le statut Présent à toute la classe en 1 clic
  void _setAllPresent() {
    setState(() {
      for (var student in _students) {
        student['status'] = AttendanceStatus.present;
      }
    });
  }

  /// Soumet le rapport d'appel
  void _submitAttendance() {
    final absentCount = _students.where((s) => s['status'] == AttendanceStatus.absent).length;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Appel validé ! ($absentCount absent(s) enregistré(s))')),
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
        title: Text('Saisie des Absences', style: AppTextStyles.h2),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _setAllPresent,
            child: Text(
              'Tout présent',
              style: AppTextStyles.caption.copyWith(color: AppColors.statusSuccess, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Classe 5ème A • Cours de Math', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                    Text('${_students.length} Élèves', style: AppTextStyles.caption),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _students.length,
                  itemBuilder: (context, index) {
                    final student = _students[index];
                    final AttendanceStatus currentStatus = student['status'];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CustomCard(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: AppColors.brandPrimary.withOpacity(0.12),
                              child: Text(student['name'][0], style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                student['name'],
                                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),

                            /// Toggle chip 3 positions (Présent ✓ / Absent ✕ / Retard ●)
                            Row(
                              children: [
                                _buildStatusChip(
                                  label: '✓',
                                  color: AppColors.statusSuccess,
                                  isSelected: currentStatus == AttendanceStatus.present,
                                  onTap: () => setState(() => student['status'] = AttendanceStatus.present),
                                ),
                                const SizedBox(width: 4),
                                _buildStatusChip(
                                  label: '●',
                                  color: AppColors.statusWarning,
                                  isSelected: currentStatus == AttendanceStatus.retard,
                                  onTap: () => setState(() => student['status'] = AttendanceStatus.retard),
                                ),
                                const SizedBox(width: 4),
                                _buildStatusChip(
                                  label: '✕',
                                  color: AppColors.statusError,
                                  isSelected: currentStatus == AttendanceStatus.absent,
                                  onTap: () => setState(() => student['status'] = AttendanceStatus.absent),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: PrimaryButton(
                  label: 'Valider et soumettre l\'appel',
                  onPressed: _submitAttendance,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip({
    required String label,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isSelected ? color : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color, width: isSelected ? 2 : 1),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
