import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/theme/colors.dart';

/// Widget de bouton bascule réactif permettant à l'utilisateur de passer du mode clair au mode sombre.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  /// Construit le bouton d'icône d'alternance de thème avec indicateur visuel.
  /// 
  /// @param context Le contexte de construction Flutter.
  /// @return Widget Le bouton d'icône réactif.
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = AppColors.isDark(context);

    return Tooltip(
      message: isDark ? 'Basculer en Mode Clair' : 'Basculer en Mode Sombre',
      child: InkWell(
        onTap: () => themeProvider.toggleTheme(context),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.getSurfaceSecondary(context),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.getBorder(context)),
          ),
          child: Icon(
            isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            size: 20,
            color: isDark ? const Color(0xFFFBBF24) : AppColors.getTextPrimary(context),
          ),
        ),
      ),
    );
  }
}
