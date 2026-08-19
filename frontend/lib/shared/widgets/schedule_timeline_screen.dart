import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/lottie_registry.dart';
import '../../shared/widgets/network_lottie.dart';
import '../models/schedule_entry.dart';

/// Structure représentant un jour dans la bande de dates hebdomadaire.
class ScheduleDay {
  /// Nom du jour abrégé (ex: "Lun")
  final String dayName;

  /// Numéro de la date (ex: "12")
  final String dateNumber;

  /// Date complète associée
  final DateTime date;

  /// Indique si ce jour possède au moins un créneau
  final bool hasEntries;

  /// Crée une instance de jour pour le bandeau.
  const ScheduleDay({
    required this.dayName,
    required this.dateNumber,
    required this.date,
    required this.hasEntries,
  });
}

/// Écran réutilisable et personnalisable pour l'emploi du temps sous forme de timeline (Professeur & Parent).
class ScheduleTimelineScreen extends StatefulWidget {
  /// Rôle de l'utilisateur connecté (Enseignant ou Parent)
  final UserRole role;

  /// Titre affiché dans l'en-tête de l'écran
  final String title;

  /// Liste des jours de la semaine à afficher dans le bandeau supérieur (7 jours)
  final List<ScheduleDay> days;

  /// Map associant l'index du jour sélectionné à sa liste de créneaux
  final Map<int, List<ScheduleEntry>> scheduleByDay;

  /// Callback optionnel au clic sur le bouton de retour
  final VoidCallback? onBack;

  /// Nom de l'enfant sélectionné (uniquement pour le rôle Parent)
  final String? selectedChildName;

  /// Callback pour le changement d'enfant (Parent)
  final ValueChanged<String>? onChildChanged;

  /// Liste des enfants disponibles (Parent)
  final List<String>? childrenList;

  /// Crée un composant d'emploi du temps en timeline.
  const ScheduleTimelineScreen({
    super.key,
    required this.role,
    this.title = 'Emploi du Temps',
    required this.days,
    required this.scheduleByDay,
    this.onBack,
    this.selectedChildName,
    this.onChildChanged,
    this.childrenList,
  });

  @override
  State<ScheduleTimelineScreen> createState() => _ScheduleTimelineScreenState();
}

class _ScheduleTimelineScreenState extends State<ScheduleTimelineScreen> {
  /// Index du jour actuellement sélectionné (0 à 6)
  int _selectedDayIndex = 0;

  /// État de chargement simulé (permet de visualiser l'animation Lottie skeleton)
  bool _isLoading = false;

  /// Cache local des créneaux pour permettre la mise à jour dynamique des cases à cocher
  late Map<int, List<ScheduleEntry>> _localSchedule;

  /// Couleur principale du rôle (Violet pour Enseignant, Indigo pour Parent)
  Color get _roleColor => widget.role == UserRole.teacher
      ? const Color(0xFF6C5CE7)
      : const Color(0xFF3D2A85);

  @override
  void initState() {
    super.initState();
    // Copie locale mutable pour gérer l'interaction des cases à cocher
    _localSchedule = Map.from(widget.scheduleByDay.map(
      (key, value) => MapEntry(key, List<ScheduleEntry>.from(value)),
    ));
  }

  /// Déclenche une simulation de chargement avec l'animation Lottie calendar.json.
  /// 
  /// @return void
  /// @sideEffects Met à jour _isLoading pendant 1,5 seconde.
  void _triggerSimulatedLoading() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  /// Alterne l'état de complétion d'un créneau dans la timeline.
  /// 
  /// @param entryIndex L'index du créneau dans la journée sélectionnée.
  /// @return void
  /// @sideEffects Inverse isCompleted et reconstruit l'interface.
  void _toggleEntryCompletion(int entryIndex) {
    final currentEntries = _localSchedule[_selectedDayIndex];
    if (currentEntries == null || entryIndex >= currentEntries.length) return;

    setState(() {
      final oldEntry = currentEntries[entryIndex];
      currentEntries[entryIndex] = oldEntry.copyWith(isCompleted: !oldEntry.isCompleted);
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          currentEntries[entryIndex].isCompleted
              ? 'Créneau marqué comme effectué ! ✅'
              : 'Créneau remis en attente ⏳',
          style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500),
        ),
        backgroundColor: _roleColor,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  /// Gère le clic sur une puce d'action rapide.
  /// 
  /// @param actionLabel Le libellé de l'action rapide sélectionnée.
  /// @return void
  /// @sideEffects Affiche un message d'interaction à l'utilisateur.
  void _onQuickActionTap(String actionLabel) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Action rapide : "$actionLabel"',
          style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500),
        ),
        backgroundColor: _roleColor,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentDayEntries = _localSchedule[_selectedDayIndex] ?? [];

    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.backgroundGradient,
      ),
      child: SafeArea(
        child: Column(
          children: [
            /// En-tête supérieur avec sélecteur d'enfant et bouton de test de chargement
            _buildHeader(),

            const SizedBox(height: 8),

            /// Bandeau horizontal des 7 jours de la semaine (Interféçable et Swipeable)
            _buildHorizontalDateStrip(),

            const SizedBox(height: 12),

            /// Puces d'actions rapides (adaptées au rôle Enseignant / Parent)
            _buildQuickActionChipsRow(),

            const SizedBox(height: 14),

            /// Corps principal : Timeline verticale, état de chargement Lottie ou état vide Lottie
            Expanded(
              child: _isLoading
                  ? _buildLoadingState()
                  : currentDayEntries.isEmpty
                      ? _buildEmptyState()
                      : _buildTimelineContent(currentDayEntries),
            ),
          ],
        ),
      ),
    );
  }

  /// Construit l'en-tête principal de la page avec titre et actions.
  /// 
  /// @return Widget Composant d'en-tête.
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          if (widget.onBack != null)
            IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded, color: _roleColor, size: 20),
              onPressed: widget.onBack,
              tooltip: 'Retour',
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      widget.title,
                      style: AppTextStyles.h2.copyWith(color: AppColors.textPrimary),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: _roleColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.role == UserRole.teacher ? 'Enseignant' : 'Parent',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _roleColor,
                        ),
                      ),
                    ),
                  ],
                ),
                if (widget.role == UserRole.parent && widget.selectedChildName != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Row(
                      children: [
                        const Icon(Icons.child_care_rounded, size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          'Élève : ${widget.selectedChildName}',
                          style: AppTextStyles.caption.copyWith(color: _roleColor, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          /// Bouton interactif pour simuler le chargement Lottie calendar.json
          IconButton(
            onPressed: _triggerSimulatedLoading,
            tooltip: 'Simuler le chargement Lottie',
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: const [AppColors.cardShadow],
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Icon(Icons.refresh_rounded, color: _roleColor, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  /// Construit la bande de dates horizontale pour la semaine de 7 jours (centrée à l'écran).
  /// 
  /// @return Widget Bandeau défilable et sélectionnable centré.
  Widget _buildHorizontalDateStrip() {
    return Container(
      height: 84,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Center(
        child: GestureDetector(
          onHorizontalDragEnd: (details) {
            if (details.primaryVelocity != null) {
              if (details.primaryVelocity! < 0 && _selectedDayIndex < widget.days.length - 1) {
                // Balayage vers la gauche -> Jour suivant
                setState(() => _selectedDayIndex++);
              } else if (details.primaryVelocity! > 0 && _selectedDayIndex > 0) {
                // Balayage vers la droite -> Jour précédent
                setState(() => _selectedDayIndex--);
              }
            }
          },
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int index = 0; index < widget.days.length; index++) ...[
                  Builder(builder: (context) {
                    final day = widget.days[index];
                    final isSelected = index == _selectedDayIndex;

                    return GestureDetector(
                      onTap: () => setState(() => _selectedDayIndex = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: 58,
                        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: isSelected ? _roleColor : Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: _roleColor.withOpacity(0.35),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  )
                                ]
                              : [AppColors.cardShadow],
                          border: Border.all(
                            color: isSelected ? Colors.transparent : const Color(0xFFE7E3F7),
                            width: 1.2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              day.dayName,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                color: isSelected ? Colors.white.withOpacity(0.9) : AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              day.dateNumber,
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: isSelected ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),

                            /// Indicateur point coloré présent sous le jour si des cours sont prévus
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: day.hasEntries
                                    ? (isSelected ? Colors.white : AppColors.statusSuccess)
                                    : Colors.transparent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Construit la rangée des 2-3 puces d'actions rapides adaptées au rôle (centrées à l'écran).
  /// 
  /// @return Widget Rangée horizontale centrée de puces d'action.
  Widget _buildQuickActionChipsRow() {
    final List<Map<String, dynamic>> actions = widget.role == UserRole.teacher
        ? [
            {'label': 'Absences', 'icon': Icons.fact_check_rounded, 'color': const Color(0xFFFF5A6E)},
            {'label': 'Bulletins', 'icon': Icons.assignment_turned_in_rounded, 'color': const Color(0xFF3FC17A)},
            {'label': 'Réunions', 'icon': Icons.groups_rounded, 'color': const Color(0xFF8E44AD)},
          ]
        : [
            {'label': 'Voir enfant', 'icon': Icons.face_rounded, 'color': const Color(0xFF4E9BF5)},
            {'label': 'Contacter prof', 'icon': Icons.chat_bubble_outline_rounded, 'color': const Color(0xFFFF7A59)},
            {'label': 'Réunions', 'icon': Icons.groups_rounded, 'color': const Color(0xFF8E44AD)},
          ];

    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final act in actions)
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: InkWell(
                  onTap: () => _onQuickActionTap(act['label'] as String),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: (act['color'] as Color).withOpacity(0.3), width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: (act['color'] as Color).withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(act['icon'] as IconData, size: 16, color: act['color'] as Color),
                        const SizedBox(width: 6),
                        Text(
                          act['label'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Construit l'état de chargement simulé avec l'animation Lottie calendar.json.
  /// 
  /// @return Widget Animation Lottie centrée avec texte d'attente.
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AppNetworkLottie(
            url: AppLottieRegistry.calendar,
            width: 140,
            height: 140,
            fallbackIcon: Icons.calendar_today_rounded,
          ),
          const SizedBox(height: 16),
          Text(
            'Chargement de l\'emploi du temps...',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: _roleColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Synchronisation avec le calendrier scolaire',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  /// Construit l'état vide lorsque la journée n'a aucun créneau (ex: Dimanche).
  /// 
  /// @return Widget Animation Lottie calendar.json et texte convivial.
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const AppNetworkLottie(
              url: AppLottieRegistry.calendar,
              width: 160,
              height: 160,
              fallbackIcon: Icons.weekend_rounded,
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun cours aujourd\'hui ! ☀️',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Profitez de votre journée de repos ou révisez vos leçons pour la semaine.',
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  /// Construit la liste verticale en timeline des créneaux du jour.
  /// 
  /// @param entries La liste des créneaux du jour sélectionné.
  /// @return Widget ListView affichant les entrées chronologiques.
  Widget _buildTimelineContent(List<ScheduleEntry> entries) {
    return ListView.builder(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 24),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        final isLast = index == entries.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              /// 1. Colonne de gauche : Plage horaire ou Indicateur "En cours"
              SizedBox(
                width: 90,
                child: Padding(
                  padding: const EdgeInsets.only(top: 14, right: 8),
                  child: entry.isInProgress
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: _roleColor,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: _roleColor.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                'En cours',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                entry.timeRemainingText ?? '19m restants',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              entry.startTime,
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              entry.endTime,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              /// 2. Colonne centrale : Badge circulaire et barre connectrice verticale
              Column(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: entry.accentColor.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: entry.accentColor, width: 2),
                    ),
                    child: Icon(
                      entry.icon,
                      color: entry.accentColor,
                      size: 22,
                    ),
                  ),

                  /// Connecteur vertical liant les créneaux successifs
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 3,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: entry.accentColor.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(width: 12),

              /// 3. Carte principale à droite : Titre, sous-titre, tag type et case à cocher
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [AppColors.cardShadow],
                      border: Border.all(
                        color: entry.isInProgress
                            ? _roleColor.withOpacity(0.5)
                            : const Color(0xFFE7E3F7),
                        width: entry.isInProgress ? 1.8 : 1.2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              /// Type tag (Cours, Réunion, Événement)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: entry.accentColor.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  entry.type == ScheduleEntryType.meeting
                                      ? 'Réunion Pédagogique'
                                      : entry.type == ScheduleEntryType.event
                                          ? 'Événement Scolaire'
                                          : 'Cours',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: entry.accentColor,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                entry.title,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: entry.isCompleted
                                      ? AppColors.textSecondary
                                      : AppColors.textPrimary,
                                  decoration: entry.isCompleted
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    entry.type == ScheduleEntryType.classPeriod
                                        ? Icons.room_rounded
                                        : Icons.info_outline_rounded,
                                    size: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      entry.subtitle,
                                      style: AppTextStyles.caption,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        /// Case à cocher / Indicateur de statut circulaire (à droite)
                        IconButton(
                          onPressed: () => _toggleEntryCompletion(index),
                          tooltip: 'Valider le créneau',
                          icon: Icon(
                            entry.isCompleted
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: entry.isCompleted ? AppColors.statusSuccess : entry.accentColor,
                            size: 26,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
