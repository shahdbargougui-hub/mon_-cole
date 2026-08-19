import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../shared/widgets/custom_card.dart';
import '../../../shared/widgets/theme_toggle_button.dart';

/// Modal de gestion des préférences et paramètres de l'application (ProfileSettingsDialog).
class ProfileSettingsDialog extends StatefulWidget {
  const ProfileSettingsDialog({super.key});

  /// Ouvre la modale des paramètres.
  /// 
  /// @param context Le contexte Flutter.
  /// @return Future<void>
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ProfileSettingsDialog(),
    );
  }

  @override
  State<ProfileSettingsDialog> createState() => _ProfileSettingsDialogState();
}

class _ProfileSettingsDialogState extends State<ProfileSettingsDialog> {
  bool _notifAbsences = true;
  bool _notifNotes = true;
  bool _notifMessages = true;
  bool _notifGPS = true;

  @override
  Widget build(BuildContext context) {
    final locale = Provider.of<LocaleProvider>(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.80,
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: const [AppColors.cardShadow],
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.settings_outlined, color: AppColors.brandPrimary, size: 24),
                    const SizedBox(width: 10),
                    Text(
                      locale.translate('settings'),
                      style: AppTextStyles.h2Of(context).copyWith(
                        color: AppColors.brandPrimaryDark,
                        fontWeight: FontWeight.bold,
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
          ),
          const Divider(height: 1),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // ── Apparence & Thème ──
                Text('Apparence Visuelle 🌙', style: AppTextStyles.sectionTitle.copyWith(color: AppColors.getTextPrimary(context))),
                const SizedBox(height: 10),
                CustomCard(
                  child: Row(
                    children: [
                      Icon(
                        AppColors.isDark(context) ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                        color: AppColors.brandPrimary,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Mode d\'affichage',
                              style: AppTextStyles.bodyMediumOf(context).copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              AppColors.isDark(context) ? 'Thème Sombre actif' : 'Thème Clair actif',
                              style: AppTextStyles.captionOf(context),
                            ),
                          ],
                        ),
                      ),
                      const ThemeToggleButton(),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Notifications ──
                Text('Notifications Push 🔔', style: AppTextStyles.sectionTitle.copyWith(color: AppColors.getTextPrimary(context))),
                const SizedBox(height: 10),
                CustomCard(
                  child: Column(
                    children: [
                      _buildSwitch('Absences et retards', _notifAbsences, (v) => setState(() => _notifAbsences = v)),
                      const Divider(height: 1),
                      _buildSwitch('Notes et bulletins scolaires', _notifNotes, (v) => setState(() => _notifNotes = v)),
                      const Divider(height: 1),
                      _buildSwitch('Messages et annonces', _notifMessages, (v) => setState(() => _notifMessages = v)),
                      const Divider(height: 1),
                      _buildSwitch('Alertes bus scolaire & GPS', _notifGPS, (v) => setState(() => _notifGPS = v)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Sécurité ──
                Text('Sécurité du Compte 🔒', style: AppTextStyles.sectionTitle.copyWith(color: AppColors.getTextPrimary(context))),
                const SizedBox(height: 10),
                CustomCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.lock_reset_rounded, color: AppColors.brandPrimary),
                    title: Text('Modifier mon mot de passe', style: AppTextStyles.bodyMediumOf(context)),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Un lien de réinitialisation vous a été envoyé par email')),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitch(String title, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(title, style: AppTextStyles.bodyMediumOf(context))),
          Switch(
            value: value,
            activeColor: AppColors.brandPrimary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
