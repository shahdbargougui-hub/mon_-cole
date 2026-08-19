import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

import '../../core/providers/auth_provider.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/models/student_grade_model.dart';
import '../../shared/models/subject_teacher_model.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/theme_toggle_button.dart';
import 'services/teacher_gradebook_service.dart';
import 'widgets/auto_save_badge.dart';
import 'widgets/student_grade_card.dart';
import 'widgets/teacher_chip.dart';

/// Écran complet "Carnet de Notes" pour le rôle Enseignant [CarnetDeNotesScreen].
///
/// Refonte graphique moderne intégrant :
/// 1. Un Header enrichi à dégradé 3 tons (Indigo → Violet → Fuchsia), sous-titre dynamique de classe,
///    bouton retour et toggle Dark/Light mode.
/// 2. Une section horizontale glassmorphism listant l'équipe pédagogique et les autres matières.
/// 3. Une liste d'élèves animée en cascade avec des cartes en relief, jauge de progression /20
///    et champs de saisie "pill" à bordure colorée réactive.
/// 4. Un bandeau d'auto-sauvegarde avec pulsation continue.
/// 5. Un bouton final "Soumettre et verrouiller les notes" avec icône fusée animée et glow violet.
class CarnetDeNotesScreen extends StatefulWidget {
  /// Identifiant optionnel de la classe (ex: 'cls_5a').
  final String? classeId;

  /// Nom de la classe affiché en sous-titre dans l'en-tête (ex: "5ème Année A").
  final String className;

  /// Matière dispensée par l'enseignant pour la saisie (ex: "Mathématiques").
  final String subjectName;

  /// Callback exécuté lors d'un tap sur le bouton retour.
  final VoidCallback? onBack;

  /// Crée une instance complète de [CarnetDeNotesScreen].
  const CarnetDeNotesScreen({
    super.key,
    this.classeId,
    this.className = '5ème Année A',
    this.subjectName = 'Mathématiques',
    this.onBack,
  });

  @override
  State<CarnetDeNotesScreen> createState() => _CarnetDeNotesScreenState();
}

class _CarnetDeNotesScreenState extends State<CarnetDeNotesScreen>
    with SingleTickerProviderStateMixin {
  final TeacherGradebookService _gradebookService = TeacherGradebookService();

  /// Trimestre actif sélectionné (1er, 2ème ou 3ème Trimestre).
  String _selectedTrimestre = '1er Trimestre';

  /// Indique si les notes ont été validées et verrouillées pour l'administration.
  bool _isLocked = false;

  /// Indique si les données sont en cours de chargement initial.
  bool _isLoading = true;

  /// Indique si une opération de sauvegarde réseau est en cours.
  bool _isSaving = false;

  /// Date et heure de la dernière sauvegarde automatique réussie.
  DateTime _lastSavedAt = DateTime.now();

  /// Liste typée des notes des élèves de la classe.
  List<StudentGrade> _students = [];

  /// Dictionnaire des contrôleurs de texte associés à chaque élève (par eleveId).
  final Map<String, TextEditingController> _controllers = {};

  /// Équipe pédagogique (matières et professeurs de la classe).
  List<SubjectTeacher> _teachingTeam = [];

  /// Contrôleur d'animation pour le bouton fusée au press.
  late final AnimationController _rocketAnimationController;
  late final Animation<double> _rocketScaleAnimation;
  late final Animation<Offset> _rocketOffsetAnimation;

  @override
  void initState() {
    super.initState();

    // Configuration de l'animation de propulsion de la fusée
    _rocketAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _rocketScaleAnimation = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(
        parent: _rocketAnimationController,
        curve: Curves.easeOutBack,
      ),
    );

    _rocketOffsetAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0.25, -0.35),
    ).animate(
      CurvedAnimation(
        parent: _rocketAnimationController,
        curve: Curves.easeOutCubic,
      ),
    );

    _loadInitialData();
  }

  @override
  void dispose() {
    _rocketAnimationController.dispose();
    for (final ctrl in _controllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  /// Charge les élèves, leurs notes et l'équipe pédagogique depuis le service.
  ///
  /// Récupère le jeton JWT si disponible et met à jour l'état local.
  ///
  /// @return Future<void>
  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);

    String? token;
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      token = authProvider.jwtToken;
    } catch (_) {}

    final trimestreNum = _resolveTrimestreNumber(_selectedTrimestre);

    final results = await Future.wait([
      _gradebookService.fetchGradebookRoster(
        classeId: widget.classeId,
        matiere: widget.subjectName,
        trimestre: trimestreNum,
        jwtToken: token,
      ),
      _gradebookService.fetchClassTeachingTeam(
        classeId: widget.classeId,
        jwtToken: token,
      ),
    ]);

    if (mounted) {
      final studentsList = results[0] as List<StudentGrade>;
      final teamList = results[1] as List<SubjectTeacher>;

      // Initialiser ou rafraîchir les contrôleurs de saisie
      for (final s in studentsList) {
        if (!_controllers.containsKey(s.eleveId)) {
          _controllers[s.eleveId] = TextEditingController(text: s.gradeString);
        } else {
          _controllers[s.eleveId]!.text = s.gradeString;
        }
      }

      setState(() {
        _students = studentsList;
        _teachingTeam = teamList;
        _isLoading = false;
        _lastSavedAt = DateTime.now();
      });
    }
  }

  /// Convertit le libellé textuel du trimestre en entier (1, 2 ou 3).
  ///
  /// @param trimestre Libellé textuel (ex: "1er Trimestre").
  /// @return int Numéro du trimestre.
  int _resolveTrimestreNumber(String trimestre) {
    if (trimestre.contains('2')) return 2;
    if (trimestre.contains('3')) return 3;
    return 1;
  }

  /// Met à jour la note d'un élève spécifique et déclenche l'auto-sauvegarde.
  ///
  /// @param index Position de l'élève dans la liste.
  /// @param newGrade Nouvelle note saisie (nullable).
  void _onStudentGradeChanged(int index, double? newGrade) {
    if (_isLocked) return;

    setState(() {
      _students[index] = _students[index].copyWith(
        grade: newGrade,
        clearGrade: newGrade == null,
      );
      _isSaving = true;
    });

    // Simulation d'auto-sauvegarde avec mise à jour de l'horodatage
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _lastSavedAt = DateTime.now();
        });
      }
    });
  }

  /// Calcule la moyenne actuelle de la classe sur les élèves ayant une note saisie.
  ///
  /// @return double? Moyenne de la classe ou null si aucune note.
  double? _calculateClassAverage() {
    final graded = _students.where((s) => s.grade != null).toList();
    if (graded.isEmpty) return null;
    final total = graded.fold<double>(0.0, (sum, item) => sum + item.grade!);
    return total / graded.length;
  }

  /// Affiche une boîte de dialogue de confirmation avant la soumission et le verrouillage.
  ///
  /// @return Future<void>
  Future<void> _handleConfirmSubmission() async {
    if (_isLocked) return;

    final gradedCount = _students.where((s) => s.grade != null).length;
    final totalCount = _students.length;

    // Animation du lancement de la fusée
    await _rocketAnimationController.forward();
    await _rocketAnimationController.reverse();

    if (!mounted) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: AppColors.getSurface(dialogCtx),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF7C3AED).withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.lock_outline_rounded,
                color: Color(0xFF7C3AED),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Verrouiller le carnet ?',
                style: AppTextStyles.h3.copyWith(
                  color: AppColors.getTextPrimary(dialogCtx),
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Vous êtes sur le point de soumettre les notes du $_selectedTrimestre pour la matière ${widget.subjectName}.',
              style: AppTextStyles.body.copyWith(
                color: AppColors.getTextPrimary(dialogCtx),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.getSurfaceSecondary(dialogCtx),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.getBorder(dialogCtx).withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, size: 20, color: Color(0xFF7C3AED)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '$gradedCount sur $totalCount élèves ont une note enregistrée.',
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.getTextPrimary(dialogCtx),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Une fois verrouillé, seul l\'administrateur pourra autoriser une modification ultérieure.',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.getTextSecondary(dialogCtx),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(
              'Annuler',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.getTextSecondary(dialogCtx),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7C3AED),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
            ),
            child: const Text('Confirmer & Verrouiller 🔒'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _executeLockGrades();
    }
  }

  /// Exécute l'enregistrement final sur l'API backend et verrouille l'écran.
  ///
  /// @return Future<void>
  Future<void> _executeLockGrades() async {
    String? token;
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      token = authProvider.jwtToken;
    } catch (_) {}

    final trimestreNum = _resolveTrimestreNumber(_selectedTrimestre);

    final success = await _gradebookService.submitAndLockGrades(
      classeId: widget.classeId ?? 'classe_5a',
      matiere: widget.subjectName,
      trimestre: trimestreNum,
      grades: _students,
      jwtToken: token,
    );

    if (mounted && success) {
      setState(() => _isLocked = true);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Notes du $_selectedTrimestre soumises et verrouillées avec succès ! 🎉',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final totalStudents = _students.length;
    final gradedCount = _students.where((s) => s.grade != null).length;
    final classAvg = _calculateClassAverage();

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // ═════════════════════════════════════════════════════════════════
            // 1. HEADER ENRICHI (Gradient 3 tons + sous-titre + profondeur)
            // ═════════════════════════════════════════════════════════════════
            _buildEnrichedHeader(context, isDark, totalStudents),

            // ═════════════════════════════════════════════════════════════════
            // CONTENU DÉFILANT
            // ═════════════════════════════════════════════════════════════════
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7C3AED)),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadInitialData,
                      color: const Color(0xFF7C3AED),
                      child: ListView(
                        padding: const EdgeInsets.only(bottom: 24),
                        children: [
                          const SizedBox(height: 12),

                          // ── Hero Card avec Lottie ───────────────────────────
                          _buildHeroCard(context, isDark),

                          const SizedBox(height: 12),

                          // ── Sélecteur de Trimestre & Statut ─────────────────
                          _buildTrimestreSelector(context, isDark),

                          const SizedBox(height: 14),

                          // ── Section 2: Équipe pédagogique de la classe ──────
                          _buildTeachingTeamSection(context, isDark),

                          const SizedBox(height: 16),

                          // ── Bandeau d'auto-sauvegarde & Live Stats ──────────
                          _buildStatusAndStatsBar(context, gradedCount, totalStudents, classAvg),

                          const SizedBox(height: 14),

                          // ── Section 3: Liste des élèves (Saisie des notes) ─
                          _buildStudentRosterSection(context),

                          const SizedBox(height: 12),

                          // ── Section 5: Bouton d'action final ───────────────
                          _buildActionSubmitButton(context, isDark),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construit le Header enrichi avec dégradé 3 tons (Indigo → Violet → Fuchsia),
  /// coins arrondis inférieurs, ombre douce, titre centré et sous-titre de classe.
  Widget _buildEnrichedHeader(BuildContext context, bool isDark, int totalCount) {
    final effectiveCount = totalCount > 0 ? totalCount : 24;
    final subtitleText = '${widget.className} — $effectiveCount élèves';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [
                  Color(0xFF1E1B4B), // Indigo nuit
                  Color(0xFF3B0764), // Violet profond
                  Color(0xFF4C1D95), // Pourpre profond
                ]
              : const [
                  Color(0xFF3730A3), // Indigo vibrant
                  Color(0xFF6D28D9), // Violet PAOLUMU
                  Color(0xFFC026D3), // Fuchsia lumineux
                ],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.4)
                : const Color(0xFF3730A3).withOpacity(0.28),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          child: Row(
            children: [
              // ── Bouton retour rond glassmorphism ────────────────────────────
              Material(
                color: Colors.white.withOpacity(0.18),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: widget.onBack ?? () => Navigator.of(context).maybePop(),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              // ── Titre et Sous-titre de la classe ───────────────────────────
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Carnet de Notes',
                          style: AppTextStyles.h3.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 19,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text('📝', style: TextStyle(fontSize: 18)),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        subtitleText,
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white.withOpacity(0.92),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Bouton Toggle Thème Sombre/Clair ───────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  shape: BoxShape.circle,
                ),
                child: const ThemeToggleButton(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Construit la carte Hero avec le titre de saisie et l'animation Lottie.
  Widget _buildHeroCard(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark
                ? const Color(0xFF571661).withOpacity(0.4)
                : const Color(0xFFE7E3F7),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.2)
                  : const Color(0xFF3C21B7).withOpacity(0.06),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Saisie des Notes',
                        style: AppTextStyles.h3.copyWith(
                          color: isDark ? const Color(0xFFF5D5E0) : AppColors.brandPrimaryDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text('📝✨', style: TextStyle(fontSize: 18)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Saisis les moyennes de ta classe et valide le carnet en toute simplicité.',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.getTextSecondary(context),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 76,
              height: 76,
              child: Lottie.asset(
                'assets/lottie/education (1).json',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7C3AED).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.auto_stories_rounded,
                    size: 32,
                    color: Color(0xFF7C3AED),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construit le sélecteur déroulant de trimestre avec le badge de statut.
  Widget _buildTrimestreSelector(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.getSurface(context),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF571661).withOpacity(0.4)
                      : const Color(0xFFE2E8F0),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withOpacity(0.15)
                        : const Color(0xFF3C21B7).withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: DropdownButtonFormField<String>(
                value: _selectedTrimestre,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF7C3AED)),
                dropdownColor: AppColors.getSurface(context),
                items: ['1er Trimestre', '2ème Trimestre', '3ème Trimestre']
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(
                          t,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.getTextPrimary(context),
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: _isLocked
                    ? null
                    : (val) {
                        if (val != null && val != _selectedTrimestre) {
                          setState(() => _selectedTrimestre = val);
                          _loadInitialData();
                        }
                      },
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  filled: false,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          StatusBadge(
            label: _isLocked ? 'Verrouillé 🔒' : 'En Saisie ✍️',
            type: _isLocked ? StatusBadgeType.info : StatusBadgeType.warning,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
        ],
      ),
    );
  }

  /// Construit la section horizontale de l'équipe pédagogique ("Autres matières de la classe").
  Widget _buildTeachingTeamSection(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Titre discret avec icône ──────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  size: 16,
                  color: Color(0xFF7C3AED),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Autres matières de la classe',
                style: AppTextStyles.sectionTitle.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.getTextPrimary(context),
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // ── Liste horizontale scrollable des TeacherChips ─────────────────────
        SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _teachingTeam.length,
            itemBuilder: (context, index) {
              final teacher = _teachingTeam[index];
              return TeacherChip(
                teacher: teacher,
                isSelected: teacher.subjectName == widget.subjectName,
                onTap: () {
                  // Feedback visuel optionnel
                },
              );
            },
          ),
        ),
      ],
    );
  }

  /// Construit le bandeau d'auto-sauvegarde et les indicateurs statistiques rapides.
  Widget _buildStatusAndStatsBar(
    BuildContext context,
    int gradedCount,
    int totalCount,
    double? classAvg,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // ── Badge d'auto-sauvegarde pulsé ──────────────────────────────
              AutoSaveBadge(
                lastSavedAt: _lastSavedAt,
                isSaving: _isSaving,
              ),

              // ── Indicateur d'avancement de saisie (ex: 8/8 notés) ───────────
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.people_alt_rounded, size: 14, color: Color(0xFF7C3AED)),
                    const SizedBox(width: 5),
                    Text(
                      '$gradedCount/$totalCount notés',
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                        color: const Color(0xFF7C3AED),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // ── Capsule de moyenne générale en direct si calculable ────────────
          if (classAvg != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.getSurface(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.getBorder(context).withOpacity(0.4),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.analytics_rounded, size: 16, color: Color(0xFF7C3AED)),
                  const SizedBox(width: 8),
                  Text(
                    'Moyenne de classe :',
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${classAvg.toStringAsFixed(2)} / 20',
                    style: AppTextStyles.numeric.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: classAvg >= 14.0
                          ? const Color(0xFF10B981)
                          : (classAvg >= 10.0 ? const Color(0xFFF59E0B) : const Color(0xFFEF4444)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Construit la liste animée en cascade des cartes d'élèves.
  Widget _buildStudentRosterSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: AnimationLimiter(
        child: Column(
          children: AnimationConfiguration.toStaggeredList(
            duration: const Duration(milliseconds: 380),
            childAnimationBuilder: (widget) => SlideAnimation(
              verticalOffset: 28.0,
              child: FadeInAnimation(child: widget),
            ),
            children: List.generate(_students.length, (index) {
              final student = _students[index];
              final ctrl = _controllers[student.eleveId] ?? TextEditingController();

              return StudentGradeCard(
                key: ValueKey(student.eleveId),
                student: student,
                controller: ctrl,
                isLocked: _isLocked,
                index: index,
                onGradeChanged: (newVal) => _onStudentGradeChanged(index, newVal),
              );
            }),
          ),
        ),
      ),
    );
  }

  /// Construit le bouton d'action final "Soumettre et verrouiller les notes"
  /// avec dégradé riche, coins pill, glow violet et icône fusée animée.
  Widget _buildActionSubmitButton(BuildContext context, bool isDark) {
    if (_isLocked) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF10B981).withOpacity(0.12),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFF10B981).withOpacity(0.4)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_rounded, size: 20, color: Color(0xFF10B981)),
              const SizedBox(width: 8),
              Text(
                'Carnet soumis et verrouillé avec succès 🔒',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF10B981),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Semantics(
        button: true,
        label: 'Soumettre et verrouiller les notes',
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            gradient: const LinearGradient(
              colors: [
                Color(0xFF3730A3), // Indigo
                Color(0xFF7C3AED), // Violet PAOLUMU
                Color(0xFFC026D3), // Fuchsia éclatant
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x667C3AED),
                blurRadius: 20,
                offset: Offset(0, 8),
                spreadRadius: 1,
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(32),
              onTap: _handleConfirmSubmission,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Soumettre et verrouiller les notes',
                      style: AppTextStyles.button.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(width: 10),

                    // ── Icône fusée animée au press ─────────────────────────
                    AnimatedBuilder(
                      animation: _rocketAnimationController,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(
                            _rocketOffsetAnimation.value.dx * 20,
                            _rocketOffsetAnimation.value.dy * 20,
                          ),
                          child: Transform.scale(
                            scale: _rocketScaleAnimation.value,
                            child: Transform.rotate(
                              angle: math.pi / 12 * _rocketAnimationController.value,
                              child: const Text('🚀', style: TextStyle(fontSize: 20)),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
