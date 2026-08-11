import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import 'kids_icon.dart';

/// A single, premium-designed AppBar used by both [TeacherMainShell] and
/// [ParentMainShell]. Only the [title] string and the optional [onBack]
/// callback change between screens — everything else stays identical.
///
/// Pass [actions] for per-screen trailing widgets (e.g. the lock icon in
/// the gradebook or the AI-shield in messages).
class MonEcoleAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onBack;
  final List<Widget> actions;
  /// Optional sub-line shown below the title (e.g. sub-tab or child name).
  final String? subtitle;
  /// Optional TabBar to attach below the AppBar (e.g. child detail tabs).
  final PreferredSizeWidget? bottom;

  const MonEcoleAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.actions = const [],
    this.subtitle,
    this.bottom,
  });

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight + (bottom?.preferredSize.height ?? 0),
      );

  @override
  Widget build(BuildContext context) {
    return AppBar(
      // ── Premium gradient background ──────────────────────────────────
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF5B3FCE), Color(0xFF8E6FFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      shadowColor: Colors.transparent,
      centerTitle: true,

      // ── Leading back button ──────────────────────────────────────────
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

      // ── Dynamic title (+ optional subtitle) ──────────────────────────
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

      // ── Optional trailing actions ─────────────────────────────────────
      actions: actions.isNotEmpty
          ? [
              ...actions,
              const SizedBox(width: 8),
            ]
          : null,

      // ── Optional bottom (e.g. TabBar) ─────────────────────────────────
      bottom: bottom,
    );
  }
}
