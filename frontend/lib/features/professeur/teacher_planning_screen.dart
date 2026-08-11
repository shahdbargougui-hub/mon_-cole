import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/kids_icon.dart';

/// Structure d'un créneau de cours.
class ScheduleSlot {
  final String time;
  final String subject;
  final String classe;
  final String room;
  final KidsIconTheme theme;

  const ScheduleSlot({
    required this.time,
    required this.subject,
    required this.classe,
    required this.room,
    required this.theme,
  });
}

/// Écran C2 : Planning Enseignant (TeacherPlanningScreen) avec Lottie Learn.json & Kids design.
class TeacherPlanningScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const TeacherPlanningScreen({super.key, this.onBack});

  @override
  State<TeacherPlanningScreen> createState() => _TeacherPlanningScreenState();
}

class _TeacherPlanningScreenState extends State<TeacherPlanningScreen> {
  int _selectedDayIndex = 0;
  final List<String> _days = ['Lun 12', 'Mar 13', 'Mer 14', 'Jeu 15', 'Ven 16', 'Sam 17'];

  final List<ScheduleSlot> _mondaySchedule = const [
    ScheduleSlot(
      time: '08:00 - 09:30',
      subject: 'Mathématiques 📐',
      classe: '5ème A',
      room: 'Salle 12',
      theme: KidsIconTheme.purple,
    ),
    ScheduleSlot(
      time: '10:00 - 11:30',
      subject: 'Géométrie 📐',
      classe: '6ème B',
      room: 'Salle 14',
      theme: KidsIconTheme.blue,
    ),
    ScheduleSlot(
      time: '14:00 - 15:30',
      subject: 'Soutien Scolaire 💡',
      classe: '4ème C',
      room: 'Salle Info',
      theme: KidsIconTheme.green,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              /// Header Hero Lottie Animation Learn.json
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Container(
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
                            Text('Planning de la Semaine 🗓️✨', style: AppTextStyles.h3.copyWith(color: AppColors.brandPrimaryDark)),
                            const SizedBox(height: 4),
                            Text('Consulte ton emploi du temps et gère tes séances.', style: AppTextStyles.caption),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: Lottie.asset(
                          'assets/lottie/Learn.json',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              /// Alerte administrative
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.statusInfo.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.statusInfo, width: 1.5),
                ),
                child: Row(
                  children: [
                    const KidsIcon(
                      icon: Icons.info_outline_rounded,
                      size: 32,
                      iconSize: 18,
                      colorTheme: KidsIconTheme.blue,
                      isBubble: true,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Emploi du temps mis à jour le 10 Octobre par la direction.',
                        style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),

              /// Barre de sélection des jours
              SizedBox(
                height: 56,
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
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.brandPrimaryDark : Colors.white,
                          borderRadius: BorderRadius.circular(20),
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
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(slot.time, style: AppTextStyles.numeric.copyWith(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                Text(slot.subject, style: AppTextStyles.h3),
                                const SizedBox(height: 2),
                                Text('${slot.classe} • ${slot.room}', style: AppTextStyles.caption),
                              ],
                            ),
                            const Spacer(),
                            KidsIcon(
                              icon: Icons.class_rounded,
                              size: 44,
                              iconSize: 22,
                              colorTheme: slot.theme,
                              isBubble: true,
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
      );
  }
}
