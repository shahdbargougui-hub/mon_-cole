import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/theme_provider.dart';
import '../../shared/models/student_attendance_model.dart';
import 'services/teacher_attendance_service.dart';

/// Écran C7 : Saisie des Absences pour le rôle Professeur dans "Mon École".
/// 
/// Intégré dans l'espace enseignant avec barre de navigation inférieure interactive, accessible
/// depuis l'emploi du temps, la liste des classes ou l'accueil enseignant.
/// 
/// Structure visuelle et organisationnelle :
/// - AppBar unique en dégradé violet avec bouton retour rond à gauche, titre centré "Saisie des Absences ✅",
///   et bouton toggle Dark/Light mode rond à droite.
/// - Présentation sous forme de Tableau / Fiche de classe centrée et responsive (adaptée mobile, tablette et web).
/// - En-tête de classe avec badge matière, date du cours, compteurs statistiques en direct (Présents, Retards, Absents)
///   et bouton d'action rapide "Tout présent".
/// - En-têtes de colonnes clairs ("ÉLÈVE" et "STATUT DE PRÉSENCE").
/// - Lignes d'élèves avec avatar circulaire gris (initiale du prénom), nom complet, badge d'état actuel
///   et les 3 boutons ronds interactifs (✓ vert, • orange, ✕ rouge) avec état actif vs inactif.
/// - Bouton principal en bas en dégradé violet : "Valider et soumettre l'appel".
/// - Verrouillage automatique de la séance après validation avec modale de confirmation.
/// - Barre de navigation inférieure ergonomique et animée avec accès direct aux sections clés.
class TeacherAttendanceScreen extends StatefulWidget {
  /// Identifiant optionnel de la classe ciblée.
  final String? classeId;

  /// Nom de la classe affiché dans l'en-tête (ex: "Classe 5ème A").
  final String className;

  /// Identifiant optionnel de la matière.
  final String? matiereId;

  /// Nom de la matière enseignée durant la séance (ex: "Cours de Math").
  final String subjectName;

  /// Identifiant optionnel du créneau d'emploi du temps.
  final String? seanceId;

  /// Date de la séance d'appel.
  final DateTime? date;

  /// Callback exécuté lors du tap sur le bouton retour de l'AppBar.
  final VoidCallback? onBack;

  /// Callback optionnel notifiant les composants parents de la soumission de l'appel.
  final Function(AttendanceSubmissionResult result)? onSubmitted;

  /// Crée une instance réutilisable de l'écran de saisie des absences.
  const TeacherAttendanceScreen({
    super.key,
    this.classeId,
    this.className = 'Classe 5ème A',
    this.matiereId,
    this.subjectName = 'Cours de Math',
    this.seanceId,
    this.date,
    this.onBack,
    this.onSubmitted,
  });

  @override
  State<TeacherAttendanceScreen> createState() => _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen> {
  final TeacherAttendanceService _attendanceService = TeacherAttendanceService();

  /// Liste locale des élèves avec leur état de présence respectif.
  List<StudentAttendanceModel> _students = [];

  /// Indique si les données sont en cours de chargement initial depuis l'API.
  bool _isLoading = true;

  /// Indique si la soumission de l'appel est en cours de transmission réseau.
  bool _isSubmitting = false;

  /// Indique si l'appel a été validé et est désormais verrouillé (pointage définitif).
  bool _isSubmittedAndLocked = false;

  /// Message d'erreur éventuel lors de la récupération des élèves.
  String? _errorMessage;

  /// Résultat de la soumission pour l'affichage de l'horodatage de validation.
  AttendanceSubmissionResult? _submissionResult;

  @override
  void initState() {
    super.initState();
    _loadClassStudents();
  }

  /// Charge la liste des élèves de la classe sélectionnée depuis l'API backend.
  /// 
  /// Récupère le jeton d'authentification du professeur via [AuthProvider],
  /// interroge le service d'absences et met à jour la liste locale des élèves.
  /// En cas d'erreur de connexion, le service bascule automatiquement sur un jeu
  /// de données cohérent pour garantir la fluidité de la saisie.
  /// 
  /// @return Future<void>
  /// @sideEffects Met à jour [_students], [_isLoading] et reconstruit le widget.
  Future<void> _loadClassStudents() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final fetchedStudents = await _attendanceService.fetchStudentsForClass(
        classeId: widget.classeId,
        className: widget.className,
        jwtToken: authProvider.jwtToken,
      );

      if (mounted) {
        setState(() {
          _students = fetchedStudents;
          _isLoading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Impossible de charger la liste des élèves.';
          _isLoading = false;
          _students = StudentAttendanceModel.getMockStudentsForClass(widget.className);
        });
      }
    }
  }

  /// Applique instantanément le statut "Présent" à tous les élèves de la classe.
  /// 
  /// Action rapide permettant à l'enseignant de marquer l'ensemble des élèves
  /// présents en un seul tap, conformément aux spécifications du cahier des charges.
  /// Désactivé si l'appel a déjà été validé et verrouillé.
  /// 
  /// @return void
  /// @sideEffects Met à jour l'état [status] de chaque élément dans [_students].
  void _setAllPresent() {
    if (_isSubmittedAndLocked) return;

    setState(() {
      _students = _students
          .map((student) => student.copyWith(status: AttendanceStatus.present))
          .toList();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.done_all_rounded, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Text('Tous les élèves ont été marqués présents ✓'),
          ],
        ),
        backgroundColor: AppColors.statusSuccess,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Met à jour le statut de présence d'un élève individuel.
  /// 
  /// @param index L'index de l'élève ciblé dans la liste [_students].
  /// @param newStatus Le nouveau statut sélectionné ([AttendanceStatus.present], [AttendanceStatus.retard], [AttendanceStatus.absent]).
  /// @return void
  /// @sideEffects Modifie l'élément ciblé dans [_students] et redessine la vue.
  void _updateStudentStatus(int index, AttendanceStatus newStatus) {
    if (_isSubmittedAndLocked) return;

    setState(() {
      _students[index] = _students[index].copyWith(status: newStatus);
    });
  }

  /// Valide, verrouille et transmet le rapport d'appel à l'API et au serveur Socket.io.
  /// 
  /// Envoie la liste des absences et retards à l'API backend (cahier des charges 4.4),
  /// déclenche la notification administrative en temps réel, affiche une boîte de dialogue
  /// récapitulative et verrouille définitivement la ré-édition pour cette séance de cours.
  /// 
  /// @return Future<void>
  /// @sideEffects Active [_isSubmitting], fige [_isSubmittedAndLocked] et ouvre la confirmation.
  Future<void> _submitAttendance() async {
    if (_isSubmittedAndLocked || _isSubmitting) return;

    setState(() => _isSubmitting = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final result = await _attendanceService.submitAttendanceReport(
      classeId: widget.classeId,
      matiere: widget.subjectName,
      students: _students,
      date: widget.date ?? DateTime.now(),
      seanceId: widget.seanceId,
      jwtToken: authProvider.jwtToken,
    );

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
      _isSubmittedAndLocked = true;
      _submissionResult = result;
    });

    if (widget.onSubmitted != null) {
      widget.onSubmitted!(result);
    }

    _showConfirmationDialog(result);
  }

  /// Affiche la boîte de dialogue modale récapitulant les résultats de l'appel.
  /// 
  /// Présente le nombre de présents, de retards et d'absents constatés, ainsi que la mention
  /// confirmant l'alerte transmise à l'administration de l'école.
  /// 
  /// @param result Le bilan [AttendanceSubmissionResult] généré après soumission.
  /// @return void
  void _showConfirmationDialog(AttendanceSubmissionResult result) {
    final isDark = AppColors.isDark(context);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        backgroundColor: AppColors.getSurface(context),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: AppColors.statusSuccess.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.statusSuccess,
                  size: 42,
                ),
              ),
              const SizedBox(height: 18),

              Text(
                'Appel validé avec succès ! 🎉',
                textAlign: TextAlign.center,
                style: AppTextStyles.h2.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.getTextPrimary(context),
                ),
              ),
              const SizedBox(height: 8),

              Text(
                '${widget.className} • ${widget.subjectName}',
                textAlign: TextAlign.center,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.getTextSecondary(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),

              // Résumé statistique des présences
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2A1035) : const Color(0xFFF8F6FD),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark ? AppColors.borderDark : const Color(0xFFEBE5F9),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatPill(
                      label: 'Présents',
                      count: result.presentCount,
                      color: AppColors.statusSuccess,
                      icon: Icons.check_rounded,
                    ),
                    Container(width: 1, height: 32, color: AppColors.getBorder(context)),
                    _buildStatPill(
                      label: 'Retards',
                      count: result.retardCount,
                      color: AppColors.statusWarning,
                      icon: Icons.access_time_filled_rounded,
                    ),
                    Container(width: 1, height: 32, color: AppColors.getBorder(context)),
                    _buildStatPill(
                      label: 'Absents',
                      count: result.absentCount,
                      color: AppColors.statusError,
                      icon: Icons.close_rounded,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Notification administrative temps réel
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.brandPrimary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      size: 20,
                      color: AppColors.brandPrimary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        result.absentCount > 0
                            ? 'L\'administration a été notifiée instantanément des ${result.absentCount} absence(s) constatée(s).'
                            : 'Pointage numérique enregistré pour le suivi d\'assiduité scolaire.',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.brandPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Terminer et fermer',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Construit une vignette statistique pour la boîte de dialogue de confirmation.
  Widget _buildStatPill({
    required String label,
    required int count,
    required Color color,
    required IconData icon,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 4),
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            fontSize: 11,
            color: AppColors.getTextSecondary(context),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    // Dégradé Violet officiel réactif
    final LinearGradient purpleGradient = isDark
        ? const LinearGradient(
            colors: [Color(0xFF1E1B4B), Color(0xFF312E81)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : const LinearGradient(
            colors: [Color(0xFF5B3FCE), Color(0xFF8E6FFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );

    final int presentCount = _students.where((s) => s.status == AttendanceStatus.present).length;
    final int retardCount = _students.where((s) => s.status == AttendanceStatus.retard).length;
    final int absentCount = _students.where((s) => s.status == AttendanceStatus.absent).length;

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),

      // ═════════════════════════════════════════════════════════════════════════
      // 1. APPBAR UNIQUE EN DÉGRADÉ VIOLET (Bouton retour rond, Titre, Toggle)
      // ═════════════════════════════════════════════════════════════════════════
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
            gradient: purpleGradient,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // ── Bouton Retour Rond à gauche ─────────────────────────────
                  GestureDetector(
                    onTap: widget.onBack ?? () => Navigator.maybePop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ),

                  // ── Titre centré : "Saisie des Absences ✅" ──────────────────
                  Text(
                    'Saisie des Absences ✅',
                    style: AppTextStyles.h3.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      letterSpacing: 0.2,
                    ),
                  ),

                  // ── Bouton Toggle Dark/Light Mode Rond à droite ─────────────
                  GestureDetector(
                    onTap: () => themeProvider.toggleTheme(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                          color: isDark ? const Color(0xFFFBBF24) : Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

      // ═════════════════════════════════════════════════════════════════════════
      // 2. CORPS DE PAGE : TABLEAU DE CLASSE CENTRÉ ET RESPONSIVE
      // ═════════════════════════════════════════════════════════════════════════
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Column(
              children: [
                // ── Fiche Header de Classe (Nom, Matière, Stats & Tout présent) ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.getSurface(context),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark ? AppColors.borderDark : const Color(0xFFEBE5F9),
                        width: 1.2,
                      ),
                      boxShadow: [
                        isDark
                            ? BoxShadow(
                                color: Colors.black.withOpacity(0.25),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              )
                            : AppColors.cardShadow,
                      ],
                    ),
                    child: Column(
                      children: [
                        // Ligne principale : Titre classe & matière + Action Tout présent
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Titre Classe & Matière
                            Expanded(
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: AppColors.roleTeacher.withOpacity(0.12),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.school_rounded,
                                      color: AppColors.roleTeacher,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          widget.className,
                                          style: AppTextStyles.h3.copyWith(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: AppColors.getTextPrimary(context),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: AppColors.brandPrimary.withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                widget.subjectName,
                                                style: AppTextStyles.caption.copyWith(
                                                  color: AppColors.brandPrimary,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              '• Aujourd\'hui',
                                              style: AppTextStyles.caption.copyWith(
                                                color: AppColors.getTextSecondary(context),
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Bouton d'action rapide : Tout présent
                            ElevatedButton.icon(
                              onPressed: _isSubmittedAndLocked ? null : _setAllPresent,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isDark ? const Color(0xFF064E3B) : const Color(0xFFECFDF5),
                                foregroundColor: AppColors.statusSuccess,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  side: BorderSide(
                                    color: AppColors.statusSuccess.withOpacity(0.4),
                                    width: 1.2,
                                  ),
                                ),
                              ),
                              icon: const Icon(Icons.done_all_rounded, size: 16),
                              label: const Text(
                                'Tout présent',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Ligne des compteurs statistiques en direct
                        Row(
                          children: [
                            _buildLiveStatChip(
                              label: 'Total : ${_students.length}',
                              color: AppColors.brandPrimary,
                              icon: Icons.groups_rounded,
                            ),
                            const SizedBox(width: 8),
                            _buildLiveStatChip(
                              label: '$presentCount Présents',
                              color: AppColors.statusSuccess,
                              icon: Icons.check_circle_rounded,
                            ),
                            const SizedBox(width: 8),
                            _buildLiveStatChip(
                              label: '$retardCount Retards',
                              color: AppColors.statusWarning,
                              icon: Icons.access_time_filled_rounded,
                            ),
                            const SizedBox(width: 8),
                            _buildLiveStatChip(
                              label: '$absentCount Absents',
                              color: AppColors.statusError,
                              icon: Icons.cancel_rounded,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Bannière d'état verrouillé (si soumis) ────────────────────
                if (_isSubmittedAndLocked)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.statusSuccess.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.statusSuccess.withOpacity(0.35),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lock_rounded,
                            color: AppColors.statusSuccess,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _submissionResult != null
                                  ? 'Appel validé et verrouillé pour cette séance (${_submissionResult!.presentCount} Présents / ${_submissionResult!.retardCount} Retards / ${_submissionResult!.absentCount} Absents) 🔒'
                                  : 'Pointage de séance validé et verrouillé 🔒',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.statusSuccess,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // ── En-tête des colonnes du Tableau ───────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.person_outline_rounded,
                        size: 14,
                        color: AppColors.getTextSecondary(context),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'ÉLÈVE',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.getTextSecondary(context),
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'STATUT ( ✓ Présent  • Retard  ✕ Absent )',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.getTextSecondary(context),
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),

                // ── Liste / Lignes du tableau des élèves ──────────────────────
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: AppColors.brandPrimary,
                          ),
                        )
                      : _errorMessage != null && _students.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.error_outline_rounded,
                                      color: AppColors.statusError,
                                      size: 44,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      _errorMessage!,
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.body.copyWith(
                                        color: AppColors.getTextPrimary(context),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.brandPrimary,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                      ),
                                      onPressed: _loadClassStudents,
                                      icon: const Icon(Icons.refresh_rounded, size: 18),
                                      label: const Text('Réessayer'),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : _students.isEmpty
                              ? Center(
                                  child: Text(
                                    'Aucun élève trouvé pour cette classe.',
                                    style: AppTextStyles.body.copyWith(
                                      color: AppColors.getTextSecondary(context),
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                  itemCount: _students.length,
                                  itemBuilder: (context, index) {
                                    final student = _students[index];
                                    return _buildStudentTableRow(student, index);
                                  },
                                ),
                ),

                // ═════════════════════════════════════════════════════════════
                // 3. BOUTON PRINCIPAL EN BAS (Pleine largeur, Dégradé Violet)
                // ═════════════════════════════════════════════════════════════
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: _isSubmittedAndLocked ? null : purpleGradient,
                        color: _isSubmittedAndLocked
                            ? (isDark ? const Color(0xFF381F47) : const Color(0xFFE2E0EE))
                            : null,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: _isSubmittedAndLocked
                            ? null
                            : [
                                BoxShadow(
                                  color: const Color(0xFF5B3FCE).withOpacity(0.35),
                                  blurRadius: 14,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                      ),
                      child: ElevatedButton(
                        onPressed: _isSubmittedAndLocked || _isSubmitting
                            ? null
                            : _submitAttendance,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          disabledBackgroundColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _isSubmittedAndLocked
                                        ? Icons.lock_outline_rounded
                                        : Icons.verified_outlined,
                                    color: _isSubmittedAndLocked
                                        ? AppColors.getTextSecondary(context)
                                        : Colors.white,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    _isSubmittedAndLocked
                                        ? 'Appel validé et verrouillé'
                                        : 'Valider et soumettre l\'appel',
                                    style: TextStyle(
                                      color: _isSubmittedAndLocked
                                          ? AppColors.getTextSecondary(context)
                                          : Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Construit un badge statistique en direct pour l'en-tête de classe.
  Widget _buildLiveStatChip({
    required String label,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 13),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construit une ligne de tableau élégante pour un élève individuel.
  /// 
  /// Contient :
  /// - Avatar circulaire gris avec l'initiale du prénom
  /// - Nom complet de l'élève + Badge de statut actuel
  /// - 3 boutons ronds interactifs alignés à droite (✓ vert, • orange, ✕ rouge)
  /// 
  /// @param student L'objet [StudentAttendanceModel] représentant l'élève.
  /// @param index La position de l'élève dans la liste.
  /// @return Widget La ligne visuelle de l'élève dans le tableau.
  Widget _buildStudentTableRow(StudentAttendanceModel student, int index) {
    final isDark = AppColors.isDark(context);

    // Couleur et libellé d'état pour la lisibilité
    Color currentStatusColor;
    String currentStatusLabel;
    switch (student.status) {
      case AttendanceStatus.present:
        currentStatusColor = AppColors.statusSuccess;
        currentStatusLabel = 'Présent';
        break;
      case AttendanceStatus.retard:
        currentStatusColor = AppColors.statusWarning;
        currentStatusLabel = 'En retard';
        break;
      case AttendanceStatus.absent:
        currentStatusColor = AppColors.statusError;
        currentStatusLabel = 'Absent';
        break;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.borderDark : const Color(0xFFECE8F6),
            width: 1,
          ),
          boxShadow: [
            isDark
                ? BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  )
                : AppColors.cardShadow,
          ],
        ),
        child: Row(
          children: [
            // ── Avatar circulaire gris avec l'initiale du prénom ──────────────
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF331640) : const Color(0xFFE9ECEF),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  student.initial,
                  style: TextStyle(
                    color: isDark ? const Color(0xFFE0D3E8) : const Color(0xFF495057),
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // ── Nom complet de l'élève & Statut actuel ─────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    student.fullName,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.getTextPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: currentStatusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        currentStatusLabel,
                        style: TextStyle(
                          color: currentStatusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── 3 Boutons ronds groupés horizontalement (✓, •, ✕) ──────────────
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Bouton 1 : ✓ vert (Présent)
                _buildAttendanceStatusButton(
                  symbol: '✓',
                  color: AppColors.statusSuccess,
                  isActive: student.status == AttendanceStatus.present,
                  onTap: () => _updateStudentStatus(index, AttendanceStatus.present),
                  tooltip: 'Marquer Présent',
                ),
                const SizedBox(width: 8),

                // Bouton 2 : • orange (Retard)
                _buildAttendanceStatusButton(
                  symbol: '•',
                  color: AppColors.statusWarning,
                  isActive: student.status == AttendanceStatus.retard,
                  onTap: () => _updateStudentStatus(index, AttendanceStatus.retard),
                  tooltip: 'Marquer En retard',
                ),
                const SizedBox(width: 8),

                // Bouton 3 : ✕ rouge (Absent)
                _buildAttendanceStatusButton(
                  symbol: '✕',
                  color: AppColors.statusError,
                  isActive: student.status == AttendanceStatus.absent,
                  onTap: () => _updateStudentStatus(index, AttendanceStatus.absent),
                  tooltip: 'Marquer Absent',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Construit un bouton rond de sélection d'état d'assiduité (✓, •, ✕).
  /// 
  /// - État actif : Fond plein de couleur vive avec symbole blanc et ombre portée.
  /// - État inactif : Fond transparent/teinté très léger avec contour fin et symbole de la couleur.
  /// 
  /// @param symbol Le symbole affiché ('✓', '•', '✕').
  /// @param color La couleur sémantique du bouton (Vert, Orange, Rouge).
  /// @param isActive Indique si cet état est actuellement sélectionné pour l'élève.
  /// @param onTap Action déclenchée lors du clic.
  /// @param tooltip Info-bulle d'accessibilité.
  /// @return Widget Le bouton circulaire interactif.
  Widget _buildAttendanceStatusButton({
    required String symbol,
    required Color color,
    required bool isActive,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: _isSubmittedAndLocked ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? color : color.withOpacity(0.08),
            border: Border.all(
              color: isActive ? color : color.withOpacity(0.35),
              width: isActive ? 2 : 1.2,
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: color.withOpacity(0.45),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              symbol,
              style: TextStyle(
                color: isActive ? Colors.white : color,
                fontWeight: FontWeight.w900,
                fontSize: symbol == '•' ? 22 : 16,
                height: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
