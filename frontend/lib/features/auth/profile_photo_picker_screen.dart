import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';

/// Écran A10 : Sélection et Recadrage de Photo de Profil (Post Signup).
/// Permet à l'utilisateur de choisir une photo depuis la galerie ou l'appareil photo.
class ProfilePhotoPickerScreen extends StatefulWidget {
  /// Callback appelé lors de la confirmation de la photo
  final VoidCallback onPhotoConfirmed;

  /// Callback appelé en cas de saut de cette étape (Skip)
  final VoidCallback onSkip;

  /// Crée une instance de [ProfilePhotoPickerScreen].
  const ProfilePhotoPickerScreen({
    super.key,
    required this.onPhotoConfirmed,
    required this.onSkip,
  });

  @override
  State<ProfilePhotoPickerScreen> createState() => _ProfilePhotoPickerScreenState();
}

class _ProfilePhotoPickerScreenState extends State<ProfilePhotoPickerScreen> {
  bool _hasSelectedPhoto = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: widget.onSkip,
            child: Text(
              'Plus tard',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.brandPrimaryDark),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.getBackgroundGradient(context),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Text(
                  'Photo de Profil 📸',
                  style: AppTextStyles.h1.copyWith(color: AppColors.brandPrimaryDark),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Ajoutez une photo claire pour vous identifier facilement au sein de l\'établissement.',
                  style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                /// Recadreur circular d'avatar (Avatar cropper container)
                Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(color: AppColors.brandPrimary, width: 4),
                          boxShadow: [AppColors.cardShadow],
                        ),
                        child: CircleAvatar(
                          radius: 76,
                          backgroundColor: AppColors.brandPrimary.withOpacity(0.1),
                          child: Icon(
                            _hasSelectedPhoto ? Icons.person_rounded : Icons.person_add_alt_1_rounded,
                            size: 80,
                            color: AppColors.brandPrimary,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.accentCtaEnd,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 22),
                            onPressed: () {
                              setState(() => _hasSelectedPhoto = true);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                /// Options de sélection
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildOptionButton(
                      icon: Icons.photo_library_rounded,
                      label: 'Galerie',
                      onTap: () => setState(() => _hasSelectedPhoto = true),
                    ),
                    _buildOptionButton(
                      icon: Icons.camera_alt_rounded,
                      label: 'Appareil Photo',
                      onTap: () => setState(() => _hasSelectedPhoto = true),
                    ),
                  ],
                ),

                const Spacer(),

                PrimaryButton(
                  label: _hasSelectedPhoto ? 'Valider ma photo' : 'Continuer sans photo',
                  onPressed: _hasSelectedPhoto ? widget.onPhotoConfirmed : widget.onSkip,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [AppColors.cardShadow],
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.brandPrimary, size: 22),
            const SizedBox(width: 8),
            Text(label, style: AppTextStyles.bodyMedium),
          ],
        ),
      ),
    );
  }
}
