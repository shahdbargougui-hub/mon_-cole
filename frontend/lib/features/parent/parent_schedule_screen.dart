import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/kids_icon.dart';

/// Créneau d'emploi du temps de l'élève.
class StudentScheduleSlot {
  final String time;
  final String subject;
  final String teacher;
  final String room;
  final KidsIconTheme theme;

  const StudentScheduleSlot({
    required this.time,
    required this.subject,
    required this.teacher,
    required this.room,
    required this.theme,
  });
}

/// Écran D3 : Emploi du Temps de l'Élève (ParentScheduleScreen) avec Lottie Learn.json & Kids design.
class ParentScheduleScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const ParentScheduleScreen({super.key, this.onBack});

  @override
  State<ParentScheduleScreen> createState() => _ParentScheduleScreenState();
}

class _ParentScheduleScreenState extends State<ParentScheduleScreen> {
  int _selectedDayIndex = 0;
  final List<String> _days = ['Lun 12', 'Mar 13', 'Mer 14', 'Jeu 15', 'Ven 16', 'Sam 17'];

  final List<StudentScheduleSlot> _slots = const [
    StudentScheduleSlot(
      time: '07:30 - 09:00',
      subject: 'Mathématiques 📐',
      teacher: 'Mme. Salma Ben Ali',
      room: 'Salle 12',
      theme: KidsIconTheme.purple,
    ),
    StudentScheduleSlot(
      time: '09:15 - 10:45',
      subject: 'Langue Arabe 📖',
      teacher: 'M. Hedi Kallel',
      room: 'Salle 05',
      theme: KidsIconTheme.blue,
    ),
    StudentScheduleSlot(
      time: '11:00 - 12:30',
      subject: 'Sciences & Technologie 🧪',
      teacher: 'M. Sami Mansour',
      room: 'Labo Sciences',
      theme: KidsIconTheme.green,
    ),
    StudentScheduleSlot(
      time: '14:00 - 15:30',
      subject: 'Histoire & Géographie 🌍',
      teacher: 'Mme. Latifa Rekik',
      room: 'Salle 08',
      theme: KidsIconTheme.orange,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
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
                            Text('Apprendre avec joie ! 📚✨', style: AppTextStyles.h3.copyWith(color: AppColors.brandPrimaryDark)),
                            const SizedBox(height: 4),
                            Text('Consultez les matières et les salles de cours de la journée.', style: AppTextStyles.caption),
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
              const SizedBox(height: 8),

              // Sélecteur de jours horizontal
              SizedBox(
                height: 56,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _days.length,
                  itemBuilder: (context, index) {
                    final isSelected = index == _selectedDayIndex;
                    return GestureDetector(
                      onTap: () =>
                          setState(() => _selectedDayIndex = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 6),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.brandPrimaryDark
                              : AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            if (isSelected) AppColors.cardShadow
                          ],
                        ),
                        child: Center(
                          child: Text(
                            _days[index],
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Liste des créneaux
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _slots.length,
                  itemBuilder: (context, index) {
                    final slot = _slots[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: CustomCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    slot.time,
                                    style: AppTextStyles.caption.copyWith(
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(slot.subject,
                                      style: AppTextStyles.h3),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${slot.teacher} • ${slot.room}',
                                    style: AppTextStyles.caption,
                                  ),
                                ],
                              ),
                            ),
                            KidsIcon(
                              icon: Icons.menu_book_rounded,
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
      ),
    );
  }
}
