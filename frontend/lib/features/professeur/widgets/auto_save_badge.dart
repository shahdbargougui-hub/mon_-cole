import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/text_styles.dart';

/// Badge d'indication d'enregistrement automatique [AutoSaveBadge].
///
/// Affiche l'heure du dernier enregistrement avec une animation de pulsation
/// fluide et subtile sur l'icône de synchronisation nuage/succès.
class AutoSaveBadge extends StatefulWidget {
  /// Date et heure du dernier enregistrement réussi.
  final DateTime? lastSavedAt;

  /// Texte sur-mesure optionnel (ex: "Sauvegardé automatiquement à 14:32").
  final String? customText;

  /// Indique si une opération de sauvegarde réseau est activement en cours.
  final bool isSaving;

  /// Crée un badge d'auto-sauvegarde réactif.
  ///
  /// - [lastSavedAt] : Horodatage du dernier point de sauvegarde.
  /// - [customText] : Message personnalisé remplaçant le calcul automatique.
  /// - [isSaving] : Active l'état d'animation rapide de synchronisation.
  const AutoSaveBadge({
    super.key,
    this.lastSavedAt,
    this.customText,
    this.isSaving = false,
  });

  @override
  State<AutoSaveBadge> createState() => _AutoSaveBadgeState();
}

class _AutoSaveBadgeState extends State<AutoSaveBadge> with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    // Configuration d'un battement de cœur / pulse apaisant et continu
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.14).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _opacityAnimation = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  /// Formate le message textuel d'affichage du statut de sauvegarde.
  ///
  /// Retourne le texte formaté selon l'état actuel et l'heure.
  String _buildStatusText() {
    if (widget.customText != null) return widget.customText!;
    if (widget.isSaving) return 'Sauvegarde en cours...';
    
    final time = widget.lastSavedAt ?? DateTime.now();
    final timeStr = DateFormat('HH:mm').format(time);
    return 'Sauvegardé automatiquement à $timeStr';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    final Color badgeBg = isDark
        ? const Color(0xFF064E3B).withOpacity(0.45)
        : const Color(0xFFECFDF5);

    final Color badgeBorder = isDark
        ? const Color(0xFF059669).withOpacity(0.5)
        : const Color(0xFFA7F3D0);

    final Color accentColor = isDark
        ? const Color(0xFF34D399)
        : const Color(0xFF059669);

    return Semantics(
      label: _buildStatusText(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: badgeBg,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: badgeBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Icône animée avec effet de pulsation ──────────────────────────
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                if (widget.isSaving) {
                  return const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                    ),
                  );
                }
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Opacity(
                    opacity: _opacityAnimation.value,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: accentColor.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.cloud_done_rounded,
                        size: 13,
                        color: accentColor,
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: 8),

            // ── Libellé de statut d'enregistrement ────────────────────────────
            Text(
              _buildStatusText(),
              style: AppTextStyles.caption.copyWith(
                color: accentColor,
                fontWeight: FontWeight.w600,
                fontSize: 12,
                letterSpacing: 0.1,
              ),
            ),
            const SizedBox(width: 4),

            // ── Pastille verte scintillante ───────────────────────────────────
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: accentColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withOpacity(0.6),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
