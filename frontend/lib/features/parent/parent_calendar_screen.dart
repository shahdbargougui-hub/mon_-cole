import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/status_badge.dart';

/// Modèle d'un événement scolaire.
class SchoolEvent {
  final String id;
  final String title;
  final String date;
  final String time;
  final String category; // 'reunion', 'examen', 'vacances', 'sortie'
  final Color color;

  const SchoolEvent({
    required this.id,
    required this.title,
    required this.date,
    required this.time,
    required this.category,
    required this.color,
  });
}

/// Écran D9 : Agenda & Calendrier Scolaire (ParentCalendarScreen).
/// Calendrier mensuel interactif avec liste des événements, examens et réunions pédagogiques.
class ParentCalendarScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const ParentCalendarScreen({super.key, this.onBack});

  @override
  State<ParentCalendarScreen> createState() => _ParentCalendarScreenState();
}

class _ParentCalendarScreenState extends State<ParentCalendarScreen> {
  DateTime _selectedDay = DateTime(2026, 10, 12);

  final List<SchoolEvent> _events = const [
    SchoolEvent(
      id: '1',
      title: 'Conseil de Classe 1er Trimestre',
      date: '12 Oct 2026',
      time: '14:00 - 16:00',
      category: 'reunion',
      color: AppColors.brandPrimary,
    ),
    SchoolEvent(
      id: '2',
      title: 'Examen de Mathématiques',
      date: '15 Oct 2026',
      time: '08:00 - 10:00',
      category: 'examen',
      color: AppColors.statusError,
    ),
    SchoolEvent(
      id: '3',
      title: 'Sortie Pédagogique - Musée Bardo',
      date: '22 Oct 2026',
      time: 'Journée Complète',
      category: 'sortie',
      color: AppColors.statusSuccess,
    ),
    SchoolEvent(
      id: '4',
      title: 'Vacances de Toussaint',
      date: '28 Oct - 03 Nov 2026',
      time: 'Congé Scolaire',
      category: 'vacances',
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
        title: Text('Agenda Scolaire', style: AppTextStyles.h2),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Mini calendrier mensuel (simulé par grille)
              CustomCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Octobre 2026', style: AppTextStyles.h2),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.chevron_left_rounded),
                              onPressed: () {},
                            ),
                            IconButton(
                              icon: const Icon(Icons.chevron_right_rounded),
                              onPressed: () {},
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Jours de la semaine
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: ['L', 'M', 'M', 'J', 'V', 'S', 'D']
                          .map((d) => SizedBox(
                                width: 32,
                                child: Text(d,
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.caption.copyWith(
                                        fontWeight: FontWeight.bold)),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 8),
                    // Grille de jours
                    _buildCalendarGrid(),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Liste des événements
              Text('Événements à Venir 📌',
                  style: AppTextStyles.h2
                      .copyWith(color: AppColors.brandPrimaryDark)),
              const SizedBox(height: 14),

              ..._events.map((event) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: CustomCard(
                      accentColor: event.color,
                      child: Row(
                        children: [
                          // Badge catégorie
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: event.color.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              _categoryIcon(event.category),
                              color: event.color,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  event.title,
                                  style: AppTextStyles.bodyMedium
                                      .copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                Text(event.date,
                                    style: AppTextStyles.caption.copyWith(
                                        color: AppColors.textSecondary)),
                                Text(event.time,
                                    style: AppTextStyles.caption.copyWith(
                                        color: event.color,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                          StatusBadge(
                            label: _categoryLabel(event.category),
                            customColor: event.color,
                          ),
                        ],
                      ),
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  /// Construit la grille des jours du mois
  Widget _buildCalendarGrid() {
    // Commence Octobre 2026 un jeudi (jour index 4)
    const int startOffset = 3;
    const int daysInMonth = 31;

    return Wrap(
      children: [
        ...List.generate(startOffset, (_) => const SizedBox(width: 32, height: 36)),
        ...List.generate(daysInMonth, (i) {
          final day = i + 1;
          final isSelected = day == _selectedDay.day;
          // Jours avec événements
          final hasEvent = [12, 15, 22, 28].contains(day);

          return GestureDetector(
            onTap: () => setState(() {
              _selectedDay = DateTime(2026, 10, day);
            }),
            child: Container(
              width: 32,
              height: 36,
              margin: const EdgeInsets.symmetric(vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.brandPrimary
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$day',
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isSelected
                          ? Colors.white
                          : AppColors.textPrimary,
                    ),
                  ),
                  if (hasEvent)
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white70
                            : AppColors.brandPrimary,
                        shape: BoxShape.circle,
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

  /// Retourne l'icône correspondant à la catégorie d'un événement.
  IconData _categoryIcon(String category) {
    switch (category) {
      case 'examen':
        return Icons.edit_note_rounded;
      case 'sortie':
        return Icons.directions_bus_rounded;
      case 'vacances':
        return Icons.beach_access_rounded;
      case 'reunion':
      default:
        return Icons.groups_rounded;
    }
  }

  /// Retourne le libellé lisible de la catégorie de l'événement.
  String _categoryLabel(String category) {
    switch (category) {
      case 'examen':
        return 'Examen';
      case 'sortie':
        return 'Sortie';
      case 'vacances':
        return 'Vacances';
      case 'reunion':
      default:
        return 'Réunion';
    }
  }
}
