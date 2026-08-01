import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/status_badge.dart';

/// Écran C11 : Profil & Paramètres Enseignant.
/// Gère les informations personnelles, la spécialité, les paramètres de notification et la déconnexion.
class TeacherProfileScreen extends StatelessWidget {
  final VoidCallback? onLogout;
  final VoidCallback? onBack;

  const TeacherProfileScreen({
    super.key,
    this.onLogout,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: onBack != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.brandPrimaryDark),
                onPressed: onBack,
              )
            : null,
        title: Text('Mon Profil Enseignant', style: AppTextStyles.h2),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              /// En-tête profil avec avatar
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: AppColors.roleTeacher.withOpacity(0.2),
                      child: const Icon(Icons.person_rounded, color: AppColors.roleTeacher, size: 54),
                    ),
                    const SizedBox(height: 14),
                    Text('Mme. Salma Ben Ali', style: AppTextStyles.h1.copyWith(color: AppColors.brandPrimaryDark)),
                    const SizedBox(height: 4),
                    const StatusBadge(label: 'Enseignante de Mathématiques', type: StatusBadgeType.info),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              /// Informations personnelles (Card)
              CustomCard(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.email_outlined, color: AppColors.roleTeacher),
                      title: Text('Adresse E-mail', style: AppTextStyles.caption),
                      subtitle: Text('salma.benali@ecole.tn', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.phone_outlined, color: AppColors.roleTeacher),
                      title: Text('Téléphone', style: AppTextStyles.caption),
                      subtitle: Text('+216 98 765 432', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.school_outlined, color: AppColors.roleTeacher),
                      title: Text('Classes attribuées', style: AppTextStyles.caption),
                      subtitle: Text('5ème A, 6ème B, 4ème C', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              /// Bouton Déconnexion
              ListTile(
                onTap: onLogout,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                tileColor: AppColors.statusError.withOpacity(0.1),
                leading: const Icon(Icons.logout_rounded, color: AppColors.statusError),
                title: Text('Se déconnecter', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.statusError, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
