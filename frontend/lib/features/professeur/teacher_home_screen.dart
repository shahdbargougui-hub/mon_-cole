import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/kids_icon.dart';
import '../../core/theme/lottie_registry.dart';
import '../../shared/widgets/network_lottie.dart';

/// Écran C1 : Tableau de Bord Enseignant (TeacherHomeScreen).
/// 
/// Intègre de manière harmonieuse :
/// - L'icône ronde du Chatbot IA robot violette (`KidsIcon.robot`) identique au tableau de bord parent
/// - La bannière Hero bleue avec l'enseignante et l'ampoule (`teacher.png`)
/// - L'illustration de la salle de classe active (`classroom.png`)
/// - Le suivi des élèves avec l'animation Lottie d'étude (`kids_study.json`) et l'avatar (`kid1.png`)
/// - L'aperçu dynamique de l'emploi du temps avec l'animation Lottie Calendrier (`calendar.json`)
/// - La grille d'accès rapide vers tous les modules scolaires.
class TeacherHomeScreen extends StatelessWidget {
  /// Nom de l'enseignant affiché dans l'en-tête de bienvenue.
  final String teacherName;

  /// Matière principale enseignée par le professeur.
  final String subject;

  /// Classe principale assignée.
  final String mainClass;

  /// Callback permettant la navigation fluide vers une autre section du tableau de bord.
  final Function(int sectionIndex) onNavigateToSection;

  /// Crée une instance du tableau de bord enseignant.
  /// 
  /// @param teacherName Nom du professeur (par défaut 'Mme. Salma Ben Ali').
  /// @param subject Matière enseignée (par défaut 'Mathématiques & Géométrie').
  /// @param mainClass Classe de référence (par défaut '5ème A').
  /// @param onNavigateToSection Fonction de routage interne.
  const TeacherHomeScreen({
    super.key,
    this.teacherName = "Mme. Salma Ben Ali",
    this.subject = "Mathématiques & Géométrie",
    this.mainClass = "5ème A",
    required this.onNavigateToSection,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.getBackgroundGradient(context),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24, left: 18, right: 18, top: 12),
          children: [
            // ── 1. En-tête de bienvenue avec Photo Enseignante & Icône Robot Chatbot ───────
            _buildTeacherHeader(context),
            const SizedBox(height: 16),

            // ── 2. Bannière Hero Bleue Pédagogique (teacher.png) ──────
            _buildHeroBanner(context),
            const SizedBox(height: 18),

            // ── 3. Carte Prochain Cours & Salle de Classe (classroom.png)
            _buildNextClassroomCard(context),
            const SizedBox(height: 18),

            // ── 4. Emploi du Temps du Jour & Calendrier (calendar.json)
            _buildTodayScheduleCard(context),
            const SizedBox(height: 18),

            // ── 5. Suivi & Étude des Élèves (kids_study.json & kid1.png)
            _buildStudentsStudySection(context),
            const SizedBox(height: 18),

            // ── 6. Bannière Annonces & Alerte Urgence ─────────────────
            _buildAnnouncementBanner(context),
            const SizedBox(height: 22),

            // ── 7. Grille d'actions rapides ───────────────────────────
            _buildQuickActionsGrid(context),
          ],
        ),
      ),
    );
  }

  /// Construit la section d'en-tête affichant l'avatar de l'enseignante et le bouton Chatbot Robot.
  /// 
  /// @param context Contexte Flutter pour les thèmes et styles.
  /// @return Widget Composant de l'en-tête de bienvenue.
  Widget _buildTeacherHeader(BuildContext context) {
    return Row(
      children: [
        // Avatar enseignant avec bordure et indicateur de présence
        Stack(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.roleTeacher, width: 2.2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.roleTeacher.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  AppLottieRegistry.teacherHeader,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, stack) => Image.asset(
                    AppLottieRegistry.teacherHeader2,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 2,
              bottom: 2,
              child: Container(
                width: 13,
                height: 13,
                decoration: BoxDecoration(
                  color: AppColors.statusSuccess,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bonjour Enseignante 👩‍🏫✨',
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.roleTeacher,
                ),
              ),
              Text(
                teacherName,
                style: AppTextStyles.h2.copyWith(
                  color: AppColors.brandPrimaryDark,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              Text(
                '$subject • $mainClass',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        // Raccourci vers le Chatbot IA avec l'icône Robot identique au parent dashboard
        KidsIcon.robot(
          size: 44,
          iconSize: 22,
          isBubble: true,
          onTap: () => onNavigateToSection(11),
        ),
      ],
    );
  }

  /// Construit la bannière Hero bleue reproduisant fidèlement la maquette de référence avec `teacher.png`.
  /// 
  /// @param context Contexte Flutter pour les couleurs et gradients.
  /// @return Widget Bannière avec dégradé bleu et vignette arrondie de l'enseignante.
  Widget _buildHeroBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2980B9), Color(0xFF4FACFE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x402980B9),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Espace Enseignant 📚',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Prête pour les cours !',
                  style: AppTextStyles.h2.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Gère tes classes et tes élèves facilement 🎉',
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white.withOpacity(0.92),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Conteneur carré arrondi translucide avec l'enseignante (ampoule & tablette)
          Container(
            width: 105,
            height: 105,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.22),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white.withOpacity(0.35), width: 1.2),
            ),
            padding: const EdgeInsets.all(4),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.asset(
                AppLottieRegistry.teacherHeader,
                fit: BoxFit.contain,
                errorBuilder: (ctx, err, stack) => const Icon(
                  Icons.school_rounded,
                  color: Colors.white,
                  size: 45,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Construit la carte interactive du prochain cours avec l'image de la salle de classe (`classroom.png`).
  /// 
  /// @param context Contexte Flutter.
  /// @return Widget Carte détaillée du cours avec illustration de la classe.
  Widget _buildNextClassroomCard(BuildContext context) {
    return CustomCard(
      accentColor: AppColors.roleTeacher,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: StatusBadge(
                  label: 'PROCHAIN COURS DANS 20 MIN ⏰',
                  type: StatusBadgeType.info,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '09:00 - 10:30',
                style: AppTextStyles.numeric.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.roleTeacher,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Ligne avec détails du cours à gauche et image de la classe à droite
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mathématiques — 5ème A 📐',
                      style: AppTextStyles.h3.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.brandPrimaryDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Salle 12 • Salle de Géométrie\nBâtiment B - 1er Étage',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.statusSuccess.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.group_rounded, size: 14, color: AppColors.statusSuccess),
                          const SizedBox(width: 4),
                          Text(
                            '26 Élèves inscrits',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.statusSuccess,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Image de la salle de classe
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    border: Border.all(color: Colors.grey.shade200, width: 1.2),
                  ),
                  child: Image.asset(
                    AppLottieRegistry.classroom,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) => const Icon(
                      Icons.meeting_room_rounded,
                      size: 40,
                      color: AppColors.roleTeacher,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Boutons d'actions rapides sur ce cours
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => onNavigateToSection(7),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.roleTeacher,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.fact_check_rounded, size: 17),
                  label: const Text(
                    'Faire l\'appel',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => onNavigateToSection(4),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.brandPrimaryDark,
                    side: BorderSide(color: AppColors.roleTeacher.withOpacity(0.5), width: 1.4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                  icon: const Icon(Icons.edit_note_rounded, size: 17, color: AppColors.roleTeacher),
                  label: const Text(
                    'Saisir notes',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Construit la section Emploi du Temps du jour avec l'animation Lottie `calendar.json`.
  /// 
  /// @param context Contexte Flutter.
  /// @return Widget Carte détaillée de l'emploi du temps du jour.
  Widget _buildTodayScheduleCard(BuildContext context) {
    final List<Map<String, dynamic>> todaySlots = [
      {
        'time': '08:00 - 09:15',
        'subject': 'Mathématiques – CM1',
        'room': 'Salle 12',
        'status': 'Terminé ✅',
        'isDone': true,
        'color': const Color(0xFF27AE60),
      },
      {
        'time': '09:30 - 10:45',
        'subject': 'Langue Arabe – 5ème A',
        'room': 'Salle 05',
        'status': 'En cours 🟢',
        'isDone': false,
        'isCurrent': true,
        'color': const Color(0xFF2980B9),
      },
      {
        'time': '11:00 - 12:15',
        'subject': 'Éveil Scientifique – 4ème B',
        'room': 'Labo Sciences',
        'status': 'À venir ⏳',
        'isDone': false,
        'color': const Color(0xFF8E44AD),
      },
      {
        'time': '14:00 - 15:30',
        'subject': 'Sport & Arts – 6ème C',
        'room': 'Terrain de Sport',
        'status': 'À venir ⏳',
        'isDone': false,
        'color': const Color(0xFFE67E22),
      },
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.getBorder(context), width: 1.2),
        boxShadow: [
          AppColors.isDark(context)
              ? BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10)
              : AppColors.cardShadow,
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec animation Lottie Calendrier
          Row(
            children: [
              const AppNetworkLottie(
                url: AppLottieRegistry.calendar,
                width: 48,
                height: 48,
                fallbackIcon: Icons.calendar_month_rounded,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emploi du Temps du Jour 📅',
                      style: AppTextStyles.h3.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.brandPrimaryDark,
                      ),
                    ),
                    Text(
                      'Lundi 12 Octobre • 4 Séances',
                      style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => onNavigateToSection(1),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Voir tout ➔',
                  style: TextStyle(
                    color: AppColors.roleTeacher,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: Color(0xFFEEEEEE)),
          const SizedBox(height: 12),

          // Liste des créneaux horaires
          ...todaySlots.map((slot) {
            final isCurrent = slot['isCurrent'] == true;
            final isDone = slot['isDone'] == true;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isCurrent
                    ? AppColors.roleTeacher.withOpacity(0.08)
                    : (isDone ? Colors.grey.shade50 : Colors.transparent),
                borderRadius: BorderRadius.circular(14),
                border: isCurrent
                    ? Border.all(color: AppColors.roleTeacher.withOpacity(0.4), width: 1.2)
                    : null,
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: slot['color'] as Color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 86,
                    child: Text(
                      slot['time'] as String,
                      style: AppTextStyles.numeric.copyWith(
                        fontSize: 11,
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                        color: isCurrent ? AppColors.roleTeacher : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          slot['subject'] as String,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontSize: 13,
                            fontWeight: isCurrent ? FontWeight.bold : FontWeight.w600,
                            color: AppColors.brandPrimaryDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          slot['room'] as String,
                          style: AppTextStyles.caption.copyWith(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: (slot['color'] as Color).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      slot['status'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: slot['color'] as Color,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  /// Construit la section d'étude et de travail des élèves avec l'animation `kids_study.json` et l'avatar `kid1.png`.
  /// 
  /// @param context Contexte Flutter.
  /// @return Widget Carte de suivi pédagogique des élèves.
  Widget _buildStudentsStudySection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F5FF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2DCF8), width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.roleTeacher.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Suivi Pédagogique 🎒',
                        style: TextStyle(
                          color: AppColors.roleTeacher,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Activité & Travail des Élèves',
                      style: AppTextStyles.h3.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.brandPrimaryDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Classe de 5ème A • Trimestre 1',
                      style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              // Animation Lottie kids_study.json
              const AppNetworkLottie(
                url: AppLottieRegistry.kidsStudy,
                width: 75,
                height: 75,
                fallbackIcon: Icons.menu_book_rounded,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Ligne d'indicateurs clés
          Row(
            children: [
              _buildMetricPill(
                label: 'Assiduité',
                value: '96% 🟢',
                color: const Color(0xFF27AE60),
              ),
              const SizedBox(width: 8),
              _buildMetricPill(
                label: 'Devoirs rendus',
                value: '24 / 26 📚',
                color: const Color(0xFF2980B9),
              ),
              const SizedBox(width: 8),
              _buildMetricPill(
                label: 'Moyenne',
                value: '15.4 / 20 ⭐',
                color: const Color(0xFF8E44AD),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Carte de l'élève mis à l'honneur avec kid1.png
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEDE9FE), width: 1),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 44,
                    height: 44,
                    color: const Color(0xFFFFECE8),
                    child: Image.asset(
                      AppLottieRegistry.kidAvatar,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => const Icon(
                        Icons.face_rounded,
                        color: Color(0xFFFF5C38),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Élève actif : Youssef Ben Ammar',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        '18.5/20 au dernier Devoir • Participation brillante',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.statusSuccess,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => onNavigateToSection(2),
                  icon: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondary),
                  tooltip: 'Voir le trombinoscope',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Construit un petit badge métrique coloré.
  /// 
  /// @param label Intitulé de la métrique.
  /// @param value Valeur formatée.
  /// @param color Couleur thématique.
  /// @return Widget Conteneur compact avec libellé et valeur.
  Widget _buildMetricPill({
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.25), width: 1),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// Construit la bannière des annonces administratives et alertes.
  /// 
  /// @param context Contexte Flutter.
  /// @return Widget Bannière jaune/orange d'annonce.
  Widget _buildAnnouncementBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFEAA7), width: 1.4),
      ),
      child: Row(
        children: [
          const KidsIcon(
            icon: Icons.campaign_rounded,
            size: 40,
            iconSize: 20,
            colorTheme: KidsIconTheme.orange,
            isBubble: true,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Conseil de classe du 1er Trimestre 📢',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFFB7791F),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Prévu ce vendredi à 14:00 en salle des profs.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => onNavigateToSection(5),
            icon: const Icon(Icons.warning_amber_rounded, color: Color(0xFFE53E3E), size: 22),
            tooltip: 'Alerte Urgence',
          ),
        ],
      ),
    );
  }

  /// Construit la grille des raccourcis rapides vers les différents modules de l'espace enseignant.
  /// 
  /// @param context Contexte Flutter.
  /// @return Widget Grille 2 colonnes avec animations douces et couleurs thématiques.
  Widget _buildQuickActionsGrid(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Modules & Navigation Rapide 🚀',
          style: AppTextStyles.h2.copyWith(
            color: AppColors.brandPrimaryDark,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.28,
          children: [
            _QuickActionCard(
              icon: Icons.fact_check_rounded,
              title: 'Appel Absences',
              subtitle: 'Saisie instantanée',
              theme: KidsIconTheme.green,
              onTap: () => onNavigateToSection(7),
            ),
            _QuickActionCard(
              icon: Icons.edit_note_rounded,
              title: 'Carnet de Notes',
              subtitle: 'Évaluations & Moyennes',
              theme: KidsIconTheme.yellow,
              onTap: () => onNavigateToSection(4),
            ),
            _QuickActionCard(
              icon: Icons.menu_book_rounded,
              title: 'Gestion Cours',
              subtitle: 'Fiches, PDF & Quiz',
              theme: KidsIconTheme.blue,
              onTap: () => onNavigateToSection(3),
            ),
            _QuickActionCard(
              icon: Icons.calendar_month_rounded,
              title: 'Emploi du Temps',
              subtitle: 'Planning 7 jours',
              theme: KidsIconTheme.orange,
              onTap: () => onNavigateToSection(1),
            ),
            _QuickActionCard(
              icon: Icons.groups_rounded,
              title: 'Mes Classes',
              subtitle: '3 Classes • 78 Élèves',
              theme: KidsIconTheme.purple,
              onTap: () => onNavigateToSection(2),
            ),
            _QuickActionCard(
              icon: Icons.chat_bubble_rounded,
              title: 'Messagerie',
              subtitle: 'Contacts Parents',
              theme: KidsIconTheme.pink,
              onTap: () => onNavigateToSection(8),
            ),
          ],
        ),
      ],
    );
  }
}

/// Carte d'action rapide pour la grille de navigation.
class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final KidsIconTheme theme;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            AppColors.isDark(context)
                ? BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8)
                : AppColors.cardShadow,
          ],
          border: Border.all(color: AppColors.getBorder(context), width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            KidsIcon(icon: icon, size: 38, iconSize: 20, colorTheme: theme),
            const SizedBox(height: 8),
            Text(
              title,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: AppColors.brandPrimaryDark,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              subtitle,
              style: AppTextStyles.caption.copyWith(fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}