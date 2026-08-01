import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';

/// Créneau d'emploi du temps de l'élève.
class StudentScheduleSlot {
  final String time;
  final String subject;
  final String teacher;
  final String room;
  final Color color;

  const StudentScheduleSlot({
    required this.time,
    required this.subject,
    required this.teacher,
    required this.room,
    required this.color,
  });
}

/// Écran D3 : Emploi du Temps de l'Élève (ParentScheduleScreen).
/// Vue hebdomadaire de l'emploi du temps de l'enfant sélectionné, avec sélecteur de jours.
class ParentScheduleScreen extends StatefulWidget {
  /// Callback retour vers le menu parent
  final VoidCallback? onBack;

  /// Crée une instance de [ParentScheduleScreen].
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
      subject: 'Mathématiques',
      teacher: 'Mme. Salma Ben Ali',
      room: 'Salle 12',
      color: AppColors.roleTeacher,
    ),
    StudentScheduleSlot(
      time: '09:15 - 10:45',
      subject: 'Langue Arabe',
      teacher: 'M. Hedi Kallel',
      room: 'Salle 05',
      color: AppColors.brandPrimary,
    ),
    StudentScheduleSlot(
      time: '11:00 - 12:30',
      subject: 'Sciences & Technologie',
      teacher: 'M. Sami Mansour',
      room: 'Labo Sciences',
      color: AppColors.statusSuccess,
    ),
    StudentScheduleSlot(
      time: '14:00 - 15:30',
      subject: 'Histoire & Géographie',
      teacher: 'Mme. Latifa Rekik',
      room: 'Salle 08',
      color: AppColors.statusWarning,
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
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: AppColors.brandPrimaryDark),
                onPressed: widget.onBack,
              )
            : null,
        title: Text('Emploi du Temps', style: AppTextStyles.h2),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Sélecteur de jours horizontal
              SizedBox(
                height: 60,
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
                            horizontal: 4, vertical: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.brandPrimaryDark
                              : AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(16),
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
                        accentColor: slot.color,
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
                                        fontWeight: FontWeight.w600),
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
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: slot.color.withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.menu_book_rounded,
                                  color: slot.color, size: 22),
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
