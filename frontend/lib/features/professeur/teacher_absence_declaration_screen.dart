import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/custom_text_field.dart';
import '../../core/theme/lottie_registry.dart';
import '../../shared/widgets/network_lottie.dart';

/// Écran C10 : Déclarer mon Absence (Enseignant).
/// Formulaire de demande et déclaration d'absence auprès de la direction de l'école.
class TeacherAbsenceDeclarationScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const TeacherAbsenceDeclarationScreen({super.key, this.onBack});

  @override
  State<TeacherAbsenceDeclarationScreen> createState() => _TeacherAbsenceDeclarationScreenState();
}

class _TeacherAbsenceDeclarationScreenState extends State<TeacherAbsenceDeclarationScreen> {
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 1));
  String _selectedReason = 'Maladie / Médical';
  final TextEditingController _detailsController = TextEditingController();

  final List<String> _reasons = [
    'Maladie / Médical',
    'Congé Administratif',
    'Formation Pédagogique',
    'Événement Familial',
    'Autre Motif',
  ];

  /// Envoie la demande d'absence
  void _submitDeclaration() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Déclaration d\'absence transmise à la direction avec succès !')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        decoration: BoxDecoration(
          gradient: AppColors.getBackgroundGradient(context),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Demande de Congé / Absence 📝',
                          style: AppTextStyles.h1.copyWith(color: AppColors.brandPrimaryDark),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Informez à l\'avance la direction pour organiser le remplacement des cours.',
                          style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const AppNetworkLottie(
                    url: AppLottieRegistry.teacherAbsenceAlert,
                    width: 80,
                    height: 80,
                    fallbackIcon: Icons.notification_important_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              /// Sélection des dates
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [AppColors.cardShadow],
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.calendar_today_rounded, color: AppColors.roleTeacher),
                      title: Text('Date de début', style: AppTextStyles.caption),
                      subtitle: Text('${_startDate.day}/${_startDate.month}/${_startDate.year}', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _startDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) setState(() => _startDate = picked);
                      },
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.event_available_rounded, color: AppColors.roleTeacher),
                      title: Text('Date de fin', style: AppTextStyles.caption),
                      subtitle: Text('${_endDate.day}/${_endDate.month}/${_endDate.year}', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _endDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) setState(() => _endDate = picked);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              /// Motif
              DropdownButtonFormField<String>(
                value: _selectedReason,
                items: _reasons.map((r) => DropdownMenuItem(value: r, child: Text(r, style: AppTextStyles.bodyMedium))).toList(),
                onChanged: (val) => setState(() => _selectedReason = val!),
                decoration: const InputDecoration(
                  labelText: 'Motif de l\'absence',
                  prefixIcon: Icon(Icons.assignment_late_outlined),
                ),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                label: 'Précisions / Commentaire',
                controller: _detailsController,
                prefixIcon: Icons.notes_rounded,
              ),
              const SizedBox(height: 32),

              PrimaryButton(
                label: 'Notifier la Direction',
                onPressed: _submitDeclaration,
              ),
            ],
          ),
        ),
      );
  }
}
