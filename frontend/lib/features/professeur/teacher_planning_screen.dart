import 'package:flutter/material.dart';
import '../../shared/models/schedule_entry.dart';
import '../../shared/widgets/schedule_timeline_screen.dart';

/// Écran C2 : Planning Enseignant (TeacherPlanningScreen).
/// Redessiné avec une timeline verticale dynamique, bandeau de dates 7 jours,
/// animation Lottie calendar.json (chargement et état vide), puces d'actions rapides et déclinaison de rôle Violet.
class TeacherPlanningScreen extends StatelessWidget {
  /// Callback au clic sur le bouton de retour (optionnel)
  final VoidCallback? onBack;

  /// Crée une instance de l'écran planning enseignant.
  const TeacherPlanningScreen({super.key, this.onBack});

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

    // ── 2. Jeux de données d'emploi du temps par jour (Professeur) ──────────
    final Map<int, List<ScheduleEntry>> scheduleByDay = {
      // Index 0 (Lundi 12) : Journée complète de cours
      0: [
        ScheduleEntry(
          id: 't_m1',
          startTime: '08:00',
          endTime: '09:15',
          title: 'Mathématiques – CM1',
          subtitle: 'Salle 12 • 28 élèves',
          subjectKey: 'math',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('math'),
          icon: SubjectThemeHelper.getIcon('math'),
        ),
        ScheduleEntry(
          id: 't_m2',
          startTime: '09:30',
          endTime: '10:45',
          title: 'Langue Arabe – 5ème A',
          subtitle: 'Salle 05 • 25 élèves',
          subjectKey: 'ar',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('ar'),
          icon: SubjectThemeHelper.getIcon('ar'),
        ),
        ScheduleEntry(
          id: 't_m3',
          startTime: '11:00',
          endTime: '12:15',
          title: 'Éveil Scientifique – 4ème B',
          subtitle: 'Labo Sciences • 22 élèves',
          subjectKey: 'sci',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('sci'),
          icon: SubjectThemeHelper.getIcon('sci'),
        ),
        ScheduleEntry(
          id: 't_m4',
          startTime: '14:00',
          endTime: '15:30',
          title: 'Sport & Arts Plastiques – 6ème C',
          subtitle: 'Terrain de Sport • 30 élèves',
          subjectKey: 'art',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('art'),
          icon: SubjectThemeHelper.getIcon('art'),
        ),
      ],

      // Index 1 (Mardi 13) : Journée régulière
      1: [
        ScheduleEntry(
          id: 't_tu1',
          startTime: '08:30',
          endTime: '10:00',
          title: 'Langue Française – CM2',
          subtitle: 'Salle 09 • 26 élèves',
          subjectKey: 'fr',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('fr'),
          icon: SubjectThemeHelper.getIcon('fr'),
        ),
        ScheduleEntry(
          id: 't_tu2',
          startTime: '10:15',
          endTime: '11:45',
          title: 'Histoire & Géographie – 5ème B',
          subtitle: 'Salle 08 • 24 élèves',
          subjectKey: 'geo',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('geo'),
          icon: SubjectThemeHelper.getIcon('geo'),
        ),
      ],

      // Index 2 (Mercredi 14) : Journée avec une Réunion Pédagogique
      2: [
        ScheduleEntry(
          id: 't_we1',
          startTime: '08:30',
          endTime: '10:00',
          title: 'Réunion Pédagogique – Conseil de classe',
          subtitle: 'Salle des Enseignants • Direction & Équipe',
          type: ScheduleEntryType.meeting,
          accentColor: SubjectThemeHelper.getColor(null, type: ScheduleEntryType.meeting),
          icon: SubjectThemeHelper.getIcon(null, type: ScheduleEntryType.meeting),
        ),
        ScheduleEntry(
          id: 't_we2',
          startTime: '10:30',
          endTime: '11:45',
          title: 'Langue Anglaise – 4ème A',
          subtitle: 'Salle Info • 20 élèves',
          subjectKey: 'en',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('en'),
          icon: SubjectThemeHelper.getIcon('en'),
        ),
      ],

      // Index 3 (Jeudi 15) : Journée avec Créneau En cours ("19 min restantes")
      3: [
        ScheduleEntry(
          id: 't_th1',
          startTime: '08:30',
          endTime: '09:45',
          title: 'Mathématiques – CM1',
          subtitle: 'Salle 12 • Cours d\'Arithmétique',
          subjectKey: 'math',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('math'),
          icon: SubjectThemeHelper.getIcon('math'),
          isInProgress: true,
          timeRemainingText: '19m restants',
        ),
        ScheduleEntry(
          id: 't_th2',
          startTime: '10:00',
          endTime: '11:30',
          title: 'Éducation Civique – 6ème A',
          subtitle: 'Salle 03 • Citoyenneté',
          subjectKey: 'civ',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('civ'),
          icon: SubjectThemeHelper.getIcon('civ'),
        ),
        ScheduleEntry(
          id: 't_th3',
          startTime: '14:00',
          endTime: '15:15',
          title: 'Soutien Scolaire Arabe – 5ème A',
          subtitle: 'Bibliothèque • Groupe Réduit',
          subjectKey: 'ar',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('ar'),
          icon: SubjectThemeHelper.getIcon('ar'),
        ),
      ],

      // Index 4 (Vendredi 16) : Événement Scolaire
      4: [
        ScheduleEntry(
          id: 't_fr1',
          startTime: '08:30',
          endTime: '10:00',
          title: 'Éducation Islamique – CM1',
          subtitle: 'Salle 02 • Tajwid & Morale',
          subjectKey: 'isl',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('isl'),
          icon: SubjectThemeHelper.getIcon('isl'),
        ),
        ScheduleEntry(
          id: 't_fr2',
          startTime: '10:30',
          endTime: '12:00',
          title: 'Événement : Fête de la Science',
          subtitle: 'Cour Principale • Exposition & Ateliers',
          type: ScheduleEntryType.event,
          accentColor: SubjectThemeHelper.getColor(null, type: ScheduleEntryType.event),
          icon: SubjectThemeHelper.getIcon(null, type: ScheduleEntryType.event),
        ),
      ],

      // Index 5 (Samedi 17) : Cours du matin
      5: [
        ScheduleEntry(
          id: 't_sa1',
          startTime: '08:00',
          endTime: '10:00',
          title: 'Mathématiques Avancées – CM2',
          subtitle: 'Salle 12 • Préparation Concours',
          subjectKey: 'math',
          type: ScheduleEntryType.classPeriod,
          accentColor: SubjectThemeHelper.getColor('math'),
          icon: SubjectThemeHelper.getIcon('math'),
        ),
      ],

      // Index 6 (Dimanche 18) : Aucun cours -> État vide Lottie calendar.json
      6: [],
    };

    return ScheduleTimelineScreen(
      role: UserRole.teacher,
      title: 'Mon Emploi du Temps',
      days: days,
      scheduleByDay: scheduleByDay,
      onBack: onBack,
    );
  }
}
