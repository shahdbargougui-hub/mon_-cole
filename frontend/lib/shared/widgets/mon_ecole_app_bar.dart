import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import 'kids_icon.dart';
import 'theme_toggle_button.dart';

/// Barre d'application unifiée réutilisable [MonEcoleAppBar].
/// Intègre dynamiquement l'alternance de thème (Sombre/Clair) et adapte les dégradés.
class MonEcoleAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onBack;
  final List<Widget> actions;
  /// Sous-titre optionnel affiché sous le titre principal.
  final String? subtitle;
  /// Composant TabBar optionnel rattaché sous l'AppBar.
  final PreferredSizeWidget? bottom;
  /// Indique si le bouton d'alternance de thème doit être inclus dans les actions.
  final bool showThemeToggle;

  const MonEcoleAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.actions = const [],
    this.subtitle,
    this.bottom,
    this.showThemeToggle = true,
  });

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight + (bottom?.preferredSize.height ?? 0),
      );

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    final List<Widget> allActions = [
      ...actions,
      if (showThemeToggle) ...[
        const Padding(
          padding: EdgeInsets.only(right: 8.0),
          child: ThemeToggleButton(),
        ),
      ],
    ];

    return AppBar(
      // ── Background avec dégradé réactif ────────────────────────────────
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? const [Color(0xFF1E1B4B), Color(0xFF312E81)]
                : const [Color(0xFF5B3FCE), Color(0xFF8E6FFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      shadowColor: Colors.transparent,
      centerTitle: true,

      // ── Bouton de retour à gauche ──────────────────────────────────────
      leading: onBack != null
          ? GestureDetector(
              onTap: onBack,
              child: const Padding(
                padding: EdgeInsets.all(10.0),
                child: KidsIcon(
                  icon: Icons.arrow_back_ios_new_rounded,
                  size: 36,
                  iconSize: 16,
                  colorTheme: KidsIconTheme.purple,
                  isBubble: true,
                ),
              ),
            )
          : null,

      // ── Titre et sous-titre ───────────────────────────────────────────
      title: subtitle != null
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: AppTextStyles.h3.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle!,
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white.withOpacity(0.75),
                    fontSize: 11,
                  ),
                ),
              ],
            )
          : Text(
              title,
              style: AppTextStyles.h3.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),

      // ── Actions à droite (avec ThemeToggleButton) ────────────────────
      actions: allActions.isNotEmpty ? allActions : null,

      // ── Optional bottom (e.g. TabBar) ─────────────────────────────────
      bottom: bottom,
    );
  }
}
