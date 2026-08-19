import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../shared/models/student_grade_model.dart';

/// Carte de saisie de note pour un élève [StudentGradeCard].
///
/// Intègre :
/// - Une jauge de progression supérieure représentant la note / 20.
/// - Un avatar circulaire en dégradé personnalisé avec initiales.
/// - Le nom complet de l'élève avec lisibilité optimale.
/// - Un champ de saisie sous forme de capsule ("pill") avec bordure réactive
///   (vert si >= 16, orange si 10-15.9, rouge si < 10).
/// - Un retour haptique et visuel au tap (micro-scale animation).
class StudentGradeCard extends StatefulWidget {
  /// Modèle de note et informations de l'élève.
  final StudentGrade student;

  /// Contrôleur de texte associé au champ de saisie de note.
  final TextEditingController controller;

  /// Indique si les notes sont verrouillées (mode lecture seule).
  final bool isLocked;

  /// Callback exécuté lors de la modification de la note.
  final ValueChanged<double?>? onGradeChanged;

  /// Index de la ligne pour les animations et semantics.
  final int index;

  /// Crée une carte de saisie de note pour un élève.
  ///
  /// - [student] : Données de l'élève.
  /// - [controller] : Contrôleur du champ texte.
  /// - [isLocked] : Verrouillage après soumission.
  /// - [onGradeChanged] : Événement de mise à jour.
  /// - [index] : Position de l'élément dans la liste.
  const StudentGradeCard({
    super.key,
    required this.student,
    required this.controller,
    this.isLocked = false,
    this.onGradeChanged,
    this.index = 0,
  });

  @override
  State<StudentGradeCard> createState() => _StudentGradeCardState();
}

class _StudentGradeCardState extends State<StudentGradeCard> {
  bool _isPressed = false;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  /// Met à jour l'état de pression tactile pour l'animation d'échelle.
  ///
  /// @param pressed Booléen indiquant si la carte est touchée.
  void _setPressed(bool pressed) {
    if (_isPressed != pressed) {
      setState(() => _isPressed = pressed);
    }
  }

  /// Analyse la saisie texte et notifie le parent de la nouvelle note.
  ///
  /// Valide que la valeur est comprise entre 0.0 et 20.0.
  ///
  /// @param text Chaîne saisie dans le champ.
  void _handleTextChanged(String text) {
    final cleanText = text.replaceAll(',', '.').trim();
    if (cleanText.isEmpty) {
      widget.onGradeChanged?.call(null);
      return;
    }
    final val = double.tryParse(cleanText);
    if (val != null && val >= 0.0 && val <= 20.0) {
      widget.onGradeChanged?.call(val);
    }
  }

  /// Retourne la couleur de bordure de la capsule de note selon la valeur actuelle.
  ///
  /// - Vert (#10B981) si note >= 16.0
  /// - Orange (#F59E0B) si note >= 10.0 et < 16.0
  /// - Rouge (#EF4444) si note < 10.0
  /// - Bordure neutre si vide
  Color _resolvePillBorderColor(BuildContext context, double? grade) {
    if (grade == null) {
      return _focusNode.hasFocus
          ? AppColors.brandPrimary
          : AppColors.getBorder(context).withOpacity(0.5);
    }
    if (grade >= 16.0) return const Color(0xFF10B981);
    if (grade >= 10.0) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  /// Retourne la couleur de fond de la capsule de saisie de note.
  Color _resolvePillFillColor(BuildContext context, double? grade) {
    if (widget.isLocked) {
      return AppColors.isDark(context)
          ? const Color(0xFF26123D)
          : const Color(0xFFF1F5F9);
    }
    if (grade == null) {
      return AppColors.isDark(context)
          ? const Color(0xFF330A3B)
          : AppColors.inputFill;
    }
    if (grade >= 16.0) {
      return const Color(0xFF10B981).withOpacity(0.08);
    }
    if (grade >= 10.0) {
      return const Color(0xFFF59E0B).withOpacity(0.08);
    }
    return const Color(0xFFEF4444).withOpacity(0.08);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final student = widget.student;
    final currentGrade = student.grade;
    final progressRatio = student.progressRatio;
    final scoreColor = student.scoreColor;

    final Color cardBg = AppColors.getSurface(context);
    final Color cardBorder = isDark
        ? const Color(0xFF571661).withOpacity(0.4)
        : const Color(0xFFE9E5F5);

    return Semantics(
      label: 'Élève ${student.nomComplet}, Note ${student.gradeString} sur 20',
      child: AnimatedScale(
        scale: _isPressed ? 0.985 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeInOut,
        child: GestureDetector(
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: cardBorder, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withOpacity(0.3)
                      : const Color(0xFF3C21B7).withOpacity(0.07),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Barre de progression fine en haut de la carte (/20) ─────
                  Container(
                    height: 4,
                    width: double.infinity,
                    color: isDark
                        ? Colors.white.withOpacity(0.06)
                        : const Color(0xFFF1EDF8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: AnimatedFractionallySizedBox(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        widthFactor: progressRatio,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: currentGrade == null
                                  ? [Colors.transparent, Colors.transparent]
                                  : [
                                      scoreColor.withOpacity(0.7),
                                      scoreColor,
                                    ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ── Contenu principal de la ligne de l'élève ───────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        // ── Avatar avec dégradé circulaire et initiales ────────
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: student.gradientColors,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: student.gradientColors.first.withOpacity(0.35),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              student.initiales,
                              style: AppTextStyles.caption.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),

                        // ── Nom complet et appréciation contextuelle ───────────
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                student.nomComplet,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  color: AppColors.getTextPrimary(context),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Text(
                                    currentGrade != null
                                        ? (currentGrade >= 16.0
                                            ? 'Excellent niveau 🌟'
                                            : (currentGrade >= 10.0
                                                ? 'Acquis / En progrès 👍'
                                                : 'À consolider ⚠️'))
                                        : 'En attente de notation',
                                    style: AppTextStyles.overline.copyWith(
                                      color: currentGrade != null
                                          ? scoreColor
                                          : AppColors.getTextSecondary(context),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),

                        // ── Champ de saisie Pill avec bordure réactive ────────
                        Container(
                          width: 104,
                          height: 46,
                          decoration: BoxDecoration(
                            color: _resolvePillFillColor(context, currentGrade),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: _resolvePillBorderColor(context, currentGrade),
                              width: _focusNode.hasFocus || currentGrade != null ? 1.8 : 1.2,
                            ),
                            boxShadow: [
                              if (currentGrade != null)
                                BoxShadow(
                                  color: scoreColor.withOpacity(0.12),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: widget.controller,
                                  focusNode: _focusNode,
                                  enabled: !widget.isLocked,
                                  keyboardType: const TextInputType.numberWithOptions(
                                    decimal: true,
                                    signed: false,
                                  ),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(RegExp(r'^\d{0,2}(\.|\,)?\d{0,2}')),
                                  ],
                                  textAlign: TextAlign.center,
                                  onChanged: _handleTextChanged,
                                  style: AppTextStyles.numeric.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: currentGrade != null
                                        ? scoreColor
                                        : AppColors.getTextPrimary(context),
                                  ),
                                  decoration: InputDecoration(
                                    hintText: '--',
                                    hintStyle: AppTextStyles.numeric.copyWith(
                                      color: AppColors.getTextSecondary(context).withOpacity(0.5),
                                      fontSize: 15,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                                    isDense: true,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: Text(
                                  '/20',
                                  style: AppTextStyles.caption.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                    color: AppColors.getTextSecondary(context).withOpacity(0.7),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
