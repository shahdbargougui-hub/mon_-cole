import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/primary_button.dart';

/// Paramètre de profil individuel (ligne avec label, valeur et icône).
class _ProfileField extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileField({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.brandPrimary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.brandPrimary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.textSecondary)),
                Text(value,
                    style: AppTextStyles.bodyMedium
                        .copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const Icon(Icons.edit_outlined,
              size: 16, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}

/// Écran D10 : Profil Parent (ParentProfileScreen).
/// Gestion du compte parent : informations personnelles, langue, notifications et déconnexion.
class ParentProfileScreen extends StatefulWidget {
  final VoidCallback? onBack;

  /// Callback déclenché lors de la déconnexion
  final VoidCallback? onLogout;

  const ParentProfileScreen({super.key, this.onBack, this.onLogout});

  @override
  State<ParentProfileScreen> createState() => _ParentProfileScreenState();
}

class _ParentProfileScreenState extends State<ParentProfileScreen> {
  bool _notifAbsences = true;
  bool _notifNotes = true;
  bool _notifMessages = true;
  bool _notifGPS = false;

  /// Ouvre une boite de dialogue de confirmation de déconnexion.
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Se Déconnecter ?', style: AppTextStyles.h2),
        content: Text(
          'Voulez-vous vraiment quitter votre compte ?',
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Annuler',
                style: AppTextStyles.body
                    .copyWith(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusError,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              widget.onLogout?.call();
            },
            child: const Text('Déconnecter',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: widget.onBack != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: AppColors.brandPrimaryDark),
                onPressed: widget.onBack,
              )
            : null,
        title: Text('Mon Profil', style: AppTextStyles.h2),
        centerTitle: true,
      ),
      body: Container(
        decoration:
            const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Avatar et nom
              Center(
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          width: 90,
                          height: 90,
                          decoration: const BoxDecoration(
                            gradient: AppColors.accentCtaGradient,
                            shape: BoxShape.circle,
                            boxShadow: [AppColors.cardShadow],
                          ),
                          child: const Center(
                            child: Text(
                              'NA',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        Container(
                          decoration: const BoxDecoration(
                            color: AppColors.brandPrimary,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(6),
                          child: const Icon(Icons.camera_alt_rounded,
                              color: Colors.white, size: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('Nadia Ammar', style: AppTextStyles.h1),
                    Text('Parent d\'Élève • 2 enfants',
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Informations personnelles
              Text('Informations Personnelles',
                  style: AppTextStyles.sectionTitle),
              const SizedBox(height: 12),
              const CustomCard(
                child: Column(
                  children: [
                    _ProfileField(
                      icon: Icons.person_outline_rounded,
                      label: 'Nom complet',
                      value: 'Nadia Ben Ammar',
                    ),
                    Divider(height: 1, color: AppColors.inputFill),
                    _ProfileField(
                      icon: Icons.phone_outlined,
                      label: 'Téléphone',
                      value: '+216 22 345 678',
                    ),
                    Divider(height: 1, color: AppColors.inputFill),
                    _ProfileField(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      value: 'nadia.ammar@gmail.com',
                    ),
                    Divider(height: 1, color: AppColors.inputFill),
                    _ProfileField(
                      icon: Icons.location_on_outlined,
                      label: 'Adresse',
                      value: '12, Rue des Jasmins, Tunis',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Paramètres de notifications
              Text('Notifications 🔔', style: AppTextStyles.sectionTitle),
              const SizedBox(height: 12),
              CustomCard(
                child: Column(
                  children: [
                    _buildNotifSwitch('Absences de l\'enfant', _notifAbsences,
                        (v) => setState(() => _notifAbsences = v)),
                    const Divider(height: 1, color: AppColors.inputFill),
                    _buildNotifSwitch('Nouvelles notes & bulletins', _notifNotes,
                        (v) => setState(() => _notifNotes = v)),
                    const Divider(height: 1, color: AppColors.inputFill),
                    _buildNotifSwitch('Messages enseignants', _notifMessages,
                        (v) => setState(() => _notifMessages = v)),
                    const Divider(height: 1, color: AppColors.inputFill),
                    _buildNotifSwitch('Alertes de géolocalisation', _notifGPS,
                        (v) => setState(() => _notifGPS = v)),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Langue
              Text('Langue & Région', style: AppTextStyles.sectionTitle),
              const SizedBox(height: 12),
              CustomCard(
                child: Row(
                  children: [
                    const Icon(Icons.language_rounded,
                        color: AppColors.brandPrimary),
                    const SizedBox(width: 16),
                    Expanded(
                        child: Text('Français (Tunisie)',
                            style: AppTextStyles.bodyMedium)),
                    const Icon(Icons.arrow_forward_ios_rounded,
                        size: 14, color: AppColors.textSecondary),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Bouton déconnexion
              PrimaryButton(
                label: 'Se Déconnecter',
                icon: Icons.logout_rounded,
                backgroundColor: AppColors.statusError,
                onPressed: _showLogoutDialog,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  /// Construit une ligne de switch pour une notification.
  Widget _buildNotifSwitch(
      String label, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.bodyMedium)),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.brandPrimary,
          ),
        ],
      ),
    );
  }
}
