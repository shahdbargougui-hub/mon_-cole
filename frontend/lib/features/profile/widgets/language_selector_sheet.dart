import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/text_styles.dart';

/// Feuille modale de sélection de la langue de l'application (Français / Arabe / Anglais).
/// 
/// Permet à l'utilisateur de choisir sa langue d'affichage préférée, qui est immédiatement
/// enregistrée dans `SharedPreferences` et appliquée à l'arbre des composants (avec RTL pour l'arabe).
class LanguageSelectorSheet extends StatelessWidget {
  const LanguageSelectorSheet({super.key});

  /// Affiche le sélecteur de langue sous forme de feuille modale inférieure.
  /// 
  /// @param context Le contexte Flutter.
  /// @return Future<void>
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const LanguageSelectorSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);
    final currentCode = localeProvider.locale.languageCode;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: const [AppColors.cardShadow],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Barre de glissement
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.language_rounded, color: AppColors.brandPrimary),
                    const SizedBox(width: 10),
                    Text(
                      localeProvider.translate('language'),
                      style: AppTextStyles.h2Of(context).copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.brandPrimaryDark,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(height: 20),

            _buildLanguageOption(
              context: context,
              flag: '🇫🇷',
              title: 'Français',
              subtitle: 'Langue officielle par défaut',
              code: 'fr',
              isSelected: currentCode == 'fr',
              onTap: () {
                localeProvider.setLocale('fr');
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 10),

            _buildLanguageOption(
              context: context,
              flag: '🇹🇳',
              title: 'العربية',
              subtitle: 'اللغة العربية مع دعم الاتجاه (RTL)',
              code: 'ar',
              isSelected: currentCode == 'ar',
              onTap: () {
                localeProvider.setLocale('ar');
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 10),

            _buildLanguageOption(
              context: context,
              flag: '🇬🇧',
              title: 'English',
              subtitle: 'International English language',
              code: 'en',
              isSelected: currentCode == 'en',
              onTap: () {
                localeProvider.setLocale('en');
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption({
    required BuildContext context,
    required String flag,
    required String title,
    required String subtitle,
    required String code,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.brandPrimary.withOpacity(0.08)
              : AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.brandPrimary : AppColors.getBorder(context),
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodyMediumOf(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: isSelected ? AppColors.brandPrimary : null,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyles.captionOf(context).copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.brandPrimary,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}
