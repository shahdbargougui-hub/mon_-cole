import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../shared/models/subject_teacher_model.dart';

/// Carte compacte [TeacherChip] affichant une matière avec son image d'illustration officielle
/// et l'enseignant responsable au centre.
///
/// Intègre un effet de glassmorphism subtil, un avatar circulaire contenant l'image
/// issue des assets du projet, et un alignement centré sans dépassement de pixels.
class TeacherChip extends StatefulWidget {
  /// Données typées de l'enseignant et de sa matière.
  final SubjectTeacher teacher;

  /// Indique si cette carte est actuellement sélectionnée ou ciblée.
  final bool isSelected;

  /// Action optionnelle déclenchée au tap sur la carte.
  final VoidCallback? onTap;

  /// Crée une carte d'enseignant compacte.
  ///
  /// - [teacher] : Modèle [SubjectTeacher] contenant la matière et le professeur.
  /// - [isSelected] : Indique la sélection visuelle.
  /// - [onTap] : Callback lors de l'interaction utilisateur.
  const TeacherChip({
    super.key,
    required this.teacher,
    this.isSelected = false,
    this.onTap,
  });

  @override
  State<TeacherChip> createState() => _TeacherChipState();
}

class _TeacherChipState extends State<TeacherChip> {
  bool _isHoveredOrPressed = false;

  /// Met à jour l'état de contact tactile pour la micro-animation.
  ///
  /// @param pressed État booléen de contact tactile.
  void _setPressed(bool pressed) {
    if (_isHoveredOrPressed != pressed) {
      setState(() => _isHoveredOrPressed = pressed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final teacher = widget.teacher;

    // Définition des couleurs du fond glassmorphism adaptées au thème
    final Color glassBg = isDark
        ? const Color(0xFF2D164B).withOpacity(0.7)
        : Colors.white.withOpacity(0.85);

    final Color glassBorder = isDark
        ? const Color(0xFF6B21A8).withOpacity(0.4)
        : const Color(0xFFE2E8F0);

    return Semantics(
      label: 'Matière ${teacher.subjectName}, Enseignant ${teacher.teacherName}',
      button: widget.onTap != null,
      child: AnimatedScale(
        scale: _isHoveredOrPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeInOut,
        child: GestureDetector(
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: widget.onTap,
          child: Container(
            width: 118,
            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: glassBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: widget.isSelected
                    ? AppColors.brandPrimary
                    : glassBorder,
                width: widget.isSelected ? 1.8 : 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withOpacity(0.25)
                      : const Color(0xFF3C21B7).withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // ── Contenu principal parfaitement centré ─────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // ── Avatar rond centré avec image d'illustration des assets ──
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [teacher.gradientStart, teacher.gradientEnd],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: teacher.gradientStart.withOpacity(0.35),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                              border: Border.all(
                                color: Colors.white.withOpacity(0.9),
                                width: 2,
                              ),
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                teacher.imageAsset,
                                width: 52,
                                height: 52,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  // Repli élégant avec l'icône de la matière
                                  return Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [teacher.gradientStart, teacher.gradientEnd],
                                      ),
                                    ),
                                    child: Icon(
                                      teacher.icon,
                                      size: 24,
                                      color: Colors.white,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 7),

                          // ── Nom de la matière centré ─────────────────────────
                          Text(
                            teacher.subjectName,
                            style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: AppColors.getTextPrimary(context),
                              height: 1.15,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 3),

                          // ── Nom de l'enseignant centré ───────────────────────
                          Text(
                            teacher.teacherName,
                            style: AppTextStyles.overline.copyWith(
                              fontSize: 10,
                              color: AppColors.getTextSecondary(context),
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.1,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                    // ── Badge discret "Vous" en haut à droite si prof connecté ──
                    if (teacher.isCurrentTeacher)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF7C3AED),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF7C3AED).withOpacity(0.4),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: const Text(
                            'Vous',
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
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
      ),
    );
  }
}
