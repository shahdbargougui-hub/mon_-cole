import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';

/// Structure d'un créneau de cours.
class ScheduleSlot {
  final String time;
  final String subject;
  final String classe;
  final String room;
  final Color color;

  const ScheduleSlot({
    required this.time,
    required this.subject,
    required this.classe,
    required this.room,
    required this.color,
  });
}

/// Écran C2 : Planning Enseignant (PlanningProfScreen).
/// Vue calendrier hebdomadaire sur 7 jours avec créneaux de cours et alertes de modification par l'administration.
class TeacherPlanningScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const TeacherPlanningScreen({super.key, this.onBack});

  @override
  State<TeacherPlanningScreen> createState() => _TeacherPlanningScreenState();
}

class _TeacherPlanningScreenState extends State<TeacherPlanningScreen> {
  int _selectedDayIndex = 0; // 0 = Lundi, 1 = Mardi, ...
  final List<String> _days = ['Lun 12', 'Mar 13', 'Mer 14', 'Jeu 15', 'Ven 16', 'Sam 17'];

  final List<ScheduleSlot> _mondaySchedule = const [
    ScheduleSlot(
      time: '08:00 - 09:30',
      subject: 'Mathématiques',
      classe: '5ème A',
      room: 'Salle 12',
      color: AppColors.roleTeacher,
    ),
    ScheduleSlot(
      time: '10:00 - 11:30',
      subject: 'Géométrie',
      classe: '6ème B',
      room: 'Salle 14',
      color: AppColors.brandPrimary,
    ),
    ScheduleSlot(
      time: '14:00 - 15:30',
      subject: 'Soutien Scolaire',
      classe: '4ème C',
      room: 'Salle Info',
      color: AppColors.statusSuccess,
    ),
  ];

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
        title: Text('Mon Emploi du Temps', style: AppTextStyles.h2),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              /// Alerte administrative en cas de modification
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.statusInfo.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.statusInfo),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: AppColors.statusInfo, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Emploi du temps mis à jour le 10 Octobre par la direction.',
                        style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),

              /// Barre de sélection des jours
              SizedBox(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _days.length,
                  itemBuilder: (context, index) {
                    final isSelected = index == _selectedDayIndex;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedDayIndex = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.brandPrimaryDark : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [if (isSelected) AppColors.cardShadow],
                        ),
                        child: Center(
                          child: Text(
                            _days[index],
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: isSelected ? Colors.white : AppColors.textSecondary,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              /// Liste des créneaux horaires
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _mondaySchedule.length,
                  itemBuilder: (context, index) {
                    final slot = _mondaySchedule[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: CustomCard(
                        accentColor: slot.color,
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(slot.time, style: AppTextStyles.numeric.copyWith(fontSize: 13, color: AppColors.textSecondary)),
                                const SizedBox(height: 6),
                                Text(slot.subject, style: AppTextStyles.h3),
                                const SizedBox(height: 2),
                                Text('${slot.classe} • ${slot.room}', style: AppTextStyles.caption),
                              ],
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: slot.color.withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.class_rounded, color: slot.color, size: 22),
                            ),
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
