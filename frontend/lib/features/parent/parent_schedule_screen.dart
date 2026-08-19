import 'package:flutter/material.dart';
import '../../shared/models/schedule_entry.dart';
import '../../shared/widgets/schedule_timeline_screen.dart';

/// Écran D3 : Emploi du Temps de l'Élève (ParentScheduleScreen).
/// Redessiné avec une timeline verticale dynamique, bandeau de dates 7 jours,
/// animation Lottie calendar.json (chargement et état vide), puces d'actions rapides et déclinaison de rôle Indigo.
class ParentScheduleScreen extends StatelessWidget {
  /// Callback au clic sur le bouton de retour (optionnel)
  final VoidCallback? onBack;

  /// Crée une instance de l'écran d'emploi du temps parent.
  const ParentScheduleScreen({super.key, this.onBack});

  @override
  Widget build(BuildContext context) {
    // ── 1. Configuration des 7 jours du bandeau horizontal ──────────────────
    final List<ScheduleDay> days = [
      ScheduleDay(dayName: 'Lun', dateNumber: '12', date: DateTime(2026, 10, 12), hasEntries: true),
      ScheduleDay(dayName: 'Mar', dateNumber: '13', date: DateTime(2026, 10, 13), hasEntries: true),
      ScheduleDay(dayName: 'Mer', dateNumber: '14', date: DateTime(2026, 10, 14), hasEntries: true),
      ScheduleDay(dayName: 'Jeu', dateNumber: '15', date: DateTime(2026, 10, 15), hasEntries: true),
      ScheduleDay(dayName: 'Ven', dateNumber: '16', date: DateTime(2026, 10, 16), hasEntries: true),
      ScheduleDay(dayName: 'Sam', dateNumber: '17', date: DateTime(2026, 10, 17), hasEntries: true),
      ScheduleDay(dayName: 'Dim', dateNumber: '18', date: DateTime(2026, 10, 18), hasEntries: false),
    ];

    // ── 2. Jeux de données d'emploi du temps par jour (Parent / Élève) ──────
    final Map<int, List<ScheduleEntry>> scheduleByDay = {
      // Index 0 (Lundi 12) : Journée complète de cours pour Youssef
      0: [
        ScheduleEntry(
          id: 'p_m1',
          startTime: '07:30',
          endTime: '09:00',
          title: 'Mathématiques 📐',
          subtitle: 'Salle 12 • Mme. Salma Ben Ali',
          subjectKey: 'math',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('math'),
          icon: SubjectThemeHelper.getIcon('math'),
        ),
        ScheduleEntry(
          id: 'p_m2',
          startTime: '09:15',
          endTime: '10:45',
          title: 'Langue Arabe 📖',
          subtitle: 'Salle 05 • M. Hedi Kallel',
          subjectKey: 'ar',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('ar'),
          icon: SubjectThemeHelper.getIcon('ar'),
        ),
        ScheduleEntry(
          id: 'p_m3',
          startTime: '11:00',
          endTime: '12:30',
          title: 'Éveil Scientifique 🧪',
          subtitle: 'Labo Sciences • M. Sami Mansour',
          subjectKey: 'sci',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('sci'),
          icon: SubjectThemeHelper.getIcon('sci'),
        ),
        ScheduleEntry(
          id: 'p_m4',
          startTime: '14:00',
          endTime: '15:30',
          title: 'Histoire & Géographie 🌍',
          subtitle: 'Salle 08 • Mme. Latifa Rekik',
          subjectKey: 'geo',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('geo'),
          icon: SubjectThemeHelper.getIcon('geo'),
        ),
      ],

      // Index 1 (Mardi 13) : Journée régulière
      1: [
        ScheduleEntry(
          id: 'p_tu1',
          startTime: '08:00',
          endTime: '09:30',
          title: 'Langue Française 📘',
          subtitle: 'Salle 09 • Mme. Sonia Chaabane',
          subjectKey: 'fr',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('fr'),
          icon: SubjectThemeHelper.getIcon('fr'),
        ),
        ScheduleEntry(
          id: 'p_tu2',
          startTime: '09:45',
          endTime: '11:15',
          title: 'Langue Anglaise 🔤',
          subtitle: 'Salle Info • Mme. Nadia Gharbi',
          subjectKey: 'en',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('en'),
          icon: SubjectThemeHelper.getIcon('en'),
        ),
        ScheduleEntry(
          id: 'p_tu3',
          startTime: '14:00',
          endTime: '15:30',
          title: 'Éducation Islamique 🕌',
          subtitle: 'Salle 02 • M. Kamel Triki',
          subjectKey: 'isl',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('isl'),
          icon: SubjectThemeHelper.getIcon('isl'),
        ),
      ],

      // Index 2 (Mercredi 14) : Journée Événement Scolaire
      2: [
        ScheduleEntry(
          id: 'p_we1',
          startTime: '09:00',
          endTime: '11:30',
          title: 'Événement : Fête de la Rentrée Scolaire 🎉',
          subtitle: 'Cour Principale • Activités & Spectacle',
          type: ScheduleEntryType.event,
          accentColor: SubjectThemeHelper.getColor(null, type: ScheduleEntryType.event),
          icon: SubjectThemeHelper.getIcon(null, type: ScheduleEntryType.event),
        ),
        ScheduleEntry(
          id: 'p_we2',
          startTime: '11:45',
          endTime: '12:30',
          title: 'Éducation Civique ⚖️',
          subtitle: 'Salle 03 • M. Ali Dridi',
          subjectKey: 'civ',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('civ'),
          icon: SubjectThemeHelper.getIcon('civ'),
        ),
      ],

      // Index 3 (Jeudi 15) : Journée avec Créneau En cours ("12 min restantes")
      3: [
        ScheduleEntry(
          id: 'p_th1',
          startTime: '08:30',
          endTime: '09:45',
          title: 'Éveil Scientifique 🧪',
          subtitle: 'Labo Sciences • M. Sami Mansour',
          subjectKey: 'sci',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('sci'),
          icon: SubjectThemeHelper.getIcon('sci'),
          isInProgress: true,
          timeRemainingText: '12 min restantes',
        ),
        ScheduleEntry(
          id: 'p_th2',
          startTime: '10:00',
          endTime: '11:30',
          title: 'Langue Française 📘',
          subtitle: 'Salle 09 • Mme. Sonia Chaabane',
          subjectKey: 'fr',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('fr'),
          icon: SubjectThemeHelper.getIcon('fr'),
        ),
        ScheduleEntry(
          id: 'p_th3',
          startTime: '14:00',
          endTime: '15:30',
          title: 'Sport & Arts Plastiques 🎨',
          subtitle: 'Gymnase • M. Tarek Sassi',
          subjectKey: 'art',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('art'),
          icon: SubjectThemeHelper.getIcon('art'),
        ),
      ],

      // Index 4 (Vendredi 16) : Réunion Parents-Profs
      4: [
        ScheduleEntry(
          id: 'p_fr1',
          startTime: '08:00',
          endTime: '09:30',
          title: 'Mathématiques 📐',
          subtitle: 'Salle 12 • Mme. Salma Ben Ali',
          subjectKey: 'math',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('math'),
          icon: SubjectThemeHelper.getIcon('math'),
        ),
        ScheduleEntry(
          id: 'p_fr2',
          startTime: '10:00',
          endTime: '11:30',
          title: 'Réunion Parents-Enseignants 👥',
          subtitle: 'Salle de Réunion • Bilan du 1er Trimestre',
          type: ScheduleEntryType.meeting,
          accentColor: SubjectThemeHelper.getColor(null, type: ScheduleEntryType.meeting),
          icon: SubjectThemeHelper.getIcon(null, type: ScheduleEntryType.meeting),
        ),
      ],

      // Index 5 (Samedi 17) : Cours du matin
      5: [
        ScheduleEntry(
          id: 'p_sa1',
          startTime: '08:30',
          endTime: '10:30',
          title: 'Langue Arabe 📖',
          subtitle: 'Salle 05 • M. Hedi Kallel',
          subjectKey: 'ar',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('ar'),
          icon: SubjectThemeHelper.getIcon('ar'),
        ),
      ],

      // Index 6 (Dimanche 18) : Aucun cours -> État vide Lottie calendar.json
      6: [],
    };

    return ScheduleTimelineScreen(
      role: UserRole.parent,
      title: 'Emploi du Temps',
      selectedChildName: 'Youssef Ben Ali (CM1)',
      days: days,
      scheduleByDay: scheduleByDay,
      onBack: onBack,
    );
  }
}
