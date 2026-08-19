import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../shared/widgets/custom_card.dart';

/// Modal d'aide, assistance et questions fréquentes (FAQ) pour l'utilisateur.
class ProfileHelpDialog extends StatelessWidget {
  const ProfileHelpDialog({super.key});

  /// Ouvre la vue d'aide de manière modale.
  /// 
  /// @param context Le contexte Flutter.
  /// @return Future<void>
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ProfileHelpDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = Provider.of<LocaleProvider>(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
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
                    const Icon(Icons.help_outline_rounded, color: AppColors.brandPrimary, size: 24),
                    const SizedBox(width: 10),
                    Text(
                      locale.translate('help'),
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
                Text('Support & Contact École 🏫', style: AppTextStyles.sectionTitle.copyWith(color: AppColors.getTextPrimary(context))),
                const SizedBox(height: 10),
                CustomCard(
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.phone_in_talk_rounded, color: AppColors.brandPrimary),
                        title: const Text('Secrétariat de l\'établissement'),
                        subtitle: const Text('+216 71 123 456'),
                        trailing: const Icon(Icons.call_rounded, color: AppColors.statusSuccess),
                        onTap: () {},
                      ),
                      const Divider(height: 1),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.email_outlined, color: AppColors.brandPrimary),
                        title: const Text('Support Technique & Assistance'),
                        subtitle: const Text('contact@monecole.tn'),
                        trailing: const Icon(Icons.send_rounded, color: AppColors.brandPrimary),
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Text('Questions Fréquentes (FAQ) 💡', style: AppTextStyles.sectionTitle.copyWith(color: AppColors.getTextPrimary(context))),
                const SizedBox(height: 10),
                _buildFaqItem('Comment télécharger le bulletin scolaire ?',
                    'Accédez à l\'onglet Bulletin depuis le menu principal pour exporter vos bulletins officiels au format PDF.'),
                const SizedBox(height: 8),
                _buildFaqItem('Comment suivre le bus scolaire de mon enfant ?',
                    'Le module Suivi GPS Bus actualise la position en temps réel pendant les trajets scolaires avec alertes geofencing.'),
                const SizedBox(height: 8),
                _buildFaqItem('Comment contacter un enseignant ?',
                    'Utilisez la messagerie interne sécurisée pour échanger directement avec l\'équipe pédagogique.'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return ExpansionTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: AppColors.brandPrimary.withOpacity(0.04),
      collapsedBackgroundColor: AppColors.brandPrimary.withOpacity(0.04),
      title: Text(question, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Text(answer, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ),
      ],
    );
  }
}
