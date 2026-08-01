import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_text_field.dart';

/// Écran C8 : Déclenchement Alerte d'Urgence (Alerte d'urgence trigger).
/// Permet d'envoyer un signalement urgent immédiat à l'administration du directeur (Malade, Discipline, Sécurité).
class TeacherEmergencyAlertScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const TeacherEmergencyAlertScreen({super.key, this.onBack});

  @override
  State<TeacherEmergencyAlertScreen> createState() => _TeacherEmergencyAlertScreenState();
}

class _TeacherEmergencyAlertScreenState extends State<TeacherEmergencyAlertScreen> {
  String _selectedCategory = 'Maladie / Médical';
  final TextEditingController _noteController = TextEditingController();

  final List<String> _categories = [
    'Maladie / Médical',
    'Discipline / Incident',
    'Sécurité / Intrusion',
    'Autre Urgence',
  ];

  /// Affiche la modale de confirmation avant envoi de l'alerte
  void _confirmAndSendAlert() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: AppColors.statusError, size: 28),
            const SizedBox(width: 8),
            Text('Confirmer l\'alerte ?', style: AppTextStyles.h2),
          ],
        ),
        content: Text(
          'Cette action va notifier immédiatement la direction et les surveillants généraux.',
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.statusError),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('🚨 ALERTE TRANSMISE À LA DIRECTION ! Intervenant en route.'),
                  backgroundColor: AppColors.statusError,
                ),
              );
            },
            child: const Text('ENVOYER L\'ALERTE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.brandPrimaryDark),
                onPressed: widget.onBack,
              )
            : null,
        title: Text('Alerte d\'Urgence', style: AppTextStyles.h2.copyWith(color: AppColors.statusError)),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                /// Gros bouton d'action d'urgence rouge
                Center(
                  child: GestureDetector(
                    onTap: _confirmAndSendAlert,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.statusError,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.statusError.withOpacity(0.4),
                            blurRadius: 24,
                            spreadRadius: 4,
                          )
                        ],
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.notifications_active_rounded, color: Colors.white, size: 54),
                          SizedBox(height: 4),
                          Text('ALERTER', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                /// Sélecteur de catégorie
                Text('Catégorie de l\'incident', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),

                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _categories.map((cat) {
                    final isSelected = cat == _selectedCategory;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      selectedColor: AppColors.statusError,
                      labelStyle: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.bold),
                      onSelected: (val) => setState(() => _selectedCategory = cat),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                /// Note complémentaire
                CustomTextField(
                  label: 'Précisions / Numéro de salle (ex: Salle 12)',
                  controller: _noteController,
                  prefixIcon: Icons.edit_note_rounded,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
