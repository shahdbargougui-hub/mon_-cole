import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';

import '../../core/providers/auth_provider.dart';
import '../../core/providers/locale_provider.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/models/user_model.dart';
import 'widgets/profile_edit_dialog.dart';
import 'widgets/profile_stats_dialog.dart';
import 'widgets/language_selector_sheet.dart';
import 'widgets/profile_settings_dialog.dart';
import 'widgets/profile_help_dialog.dart';

/// Écran de profil unifié et haut de gamme pour l'application "Mon École".
/// 
/// Respecte strictement la composition visuelle de la maquette de référence :
/// - Header en dégradé violet (~40% de l'écran) avec bouton retour "< Back" et action d'édition de photo en haut à droite.
/// - Grand avatar circulaire centré avec bouton d'édition superposé pour le changement de photo.
/// - Nom complet de l'utilisateur connecté en gras sous l'avatar.
/// - Badge de rôle dynamique : "Professeur" (violet) avec sa spécialité, ou "Parent" (indigo)
///   avec un sélecteur horizontal des enfants permettant une bascule instantanée.
/// - Carte claire/blanche arrondie (coins hauts arrondis) remontant sur le header avec ombre douce.
/// - Liste verticale de tuiles de menu avec icônes rondes noires à gauche, labels et chevrons ">" à droite.
/// - Bouton de déconnexion rouge séparé avec boîte de dialogue de confirmation et révocation des jetons JWT.
class UnifiedProfileScreen extends StatefulWidget {
  /// Rôle forcé optionnel pour afficher le profil (par défaut, utilise le rôle du UserModel connecté).
  final UserRole? role;

  /// Callback déclenché lors de l'appui sur le bouton retour en haut à gauche.
  final VoidCallback? onBack;

  /// Callback de déconnexion redirigeant vers l'écran de login.
  final VoidCallback? onLogout;

  /// Callback vers l'assistant IA (Chatbot).
  final VoidCallback? onNavigateToChatbot;

  /// Callback vers le dossier d'inscription des pièces (Parent uniquement).
  final VoidCallback? onNavigateToInscription;

  const UnifiedProfileScreen({
    super.key,
    this.role,
    this.onBack,
    this.onLogout,
    this.onNavigateToChatbot,
    this.onNavigateToInscription,
  });

  @override
  State<UnifiedProfileScreen> createState() => _UnifiedProfileScreenState();
}

class _UnifiedProfileScreenState extends State<UnifiedProfileScreen> {
  final ImagePicker _picker = ImagePicker();

  /// Ouvre la feuille de choix pour modifier ou supprimer la photo de profil (cahier des charges 1.2).
  /// 
  /// @param context Le contexte Flutter.
  /// @return Future<void>
  Future<void> _showPhotoOptions(BuildContext context) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final locale = Provider.of<LocaleProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.getSurface(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: const [AppColors.cardShadow],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                locale.translate('select_photo'),
                style: AppTextStyles.h2Of(context).copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.brandPrimary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt_rounded, color: AppColors.brandPrimary),
                ),
                title: Text(locale.translate('take_photo'), style: AppTextStyles.bodyMediumOf(context)),
                onTap: () async {
                  Navigator.pop(ctx);
                  try {
                    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
                    if (image != null) {
                      await auth.updatePhoto(image.path);
                    }
                  } catch (_) {}
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.brandPrimary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.photo_library_rounded, color: AppColors.brandPrimary),
                ),
                title: Text(locale.translate('choose_gallery'), style: AppTextStyles.bodyMediumOf(context)),
                onTap: () async {
                  Navigator.pop(ctx);
                  try {
                    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      await auth.updatePhoto(image.path);
                    }
                  } catch (_) {}
                },
              ),
              if (auth.currentUser.photoProfil.isNotEmpty)
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.statusError.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.delete_outline_rounded, color: AppColors.statusError),
                  ),
                  title: Text(
                    locale.translate('remove_photo'),
                    style: AppTextStyles.bodyMediumOf(context).copyWith(color: AppColors.statusError),
                  ),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await auth.removePhoto();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Affiche la boîte de confirmation de déconnexion avec révocation des jetons JWT.
  /// 
  /// @param context Le contexte de construction Flutter.
  /// @return void
  void _confirmLogout(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final locale = Provider.of<LocaleProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: AppColors.getSurface(context),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.statusError.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.logout_rounded, color: AppColors.statusError, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                locale.translate('logout_confirm_title'),
                style: AppTextStyles.h2Of(context).copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          locale.translate('logout_confirm_desc'),
          style: AppTextStyles.bodyOf(context),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              locale.translate('cancel'),
              style: AppTextStyles.bodyMediumOf(context).copyWith(color: AppColors.getTextSecondary(context)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusError,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await auth.logout();
              if (widget.onLogout != null) {
                widget.onLogout!();
              }
            },
            child: Text(
              locale.translate('confirm'),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  /// Construit l'image d'avatar selon la source (réseau, fichier local ou asset).
  /// 
  /// @param photoPath Le chemin ou l'URL de la photo de profil.
  /// @param fullName Le nom complet pour générer les initiales de secours.
  /// @return ImageProvider L'image prête pour le CircleAvatar.
  ImageProvider _buildAvatarImage(String photoPath, String fullName) {
    if (photoPath.startsWith('http://') || photoPath.startsWith('https://')) {
      return CachedNetworkImageProvider(photoPath);
    }
    if (photoPath.startsWith('assets/')) {
      return AssetImage(photoPath);
    }
    if (photoPath.isNotEmpty && File(photoPath).existsSync()) {
      return FileImage(File(photoPath));
    }
    // Asset de secours
    return const AssetImage('assets/images/family.png');
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final locale = Provider.of<LocaleProvider>(context);
    final user = auth.currentUser;
    final role = widget.role ?? user.role;
    final isTeacher = role == UserRole.professeur;
    final isDark = AppColors.isDark(context);
    final isRtl = locale.isRtl;

    // Dégradé violet officiel du thème
    const LinearGradient headerGradient = LinearGradient(
      colors: [
        Color(0xFF3C21B7), // Indigo profond Paolumu
        Color(0xFF7B337E), // Violet pourpre Moon
        Color(0xFF8B63DA), // Violet lumineux
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : const Color(0xFFF6F4FB),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ═════════════════════════════════════════════════════════════════
            // 1. HEADER EN DÉGRADÉ VIOLET PLEIN ÉCRAN (~40% de l'écran)
            // ═════════════════════════════════════════════════════════════════
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
              decoration: const BoxDecoration(
                gradient: headerGradient,
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    // Barre supérieure : Bouton "< Back" à gauche & Icône Caméra à droite
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Bouton Retour style "< Back"
                        GestureDetector(
                          onTap: widget.onBack ?? () => Navigator.maybePop(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded,
                                  color: Colors.white,
                                  size: 15,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  locale.translate('back'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Bouton d'édition photo en haut à droite
                        GestureDetector(
                          onTap: () => _showPhotoOptions(context),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt_outlined,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Grand Avatar Circulaire avec bordure et bouton d'édition superposé
                    Center(
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3.5),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 48,
                              backgroundColor: Colors.white.withOpacity(0.2),
                              backgroundImage: _buildAvatarImage(user.photoProfil, user.fullName),
                              child: user.photoProfil.isEmpty
                                  ? Text(
                                      user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : 'U',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 34,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          // Bouton d'édition superposé sur l'avatar
                          GestureDetector(
                            onTap: () => _showPhotoOptions(context),
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.25),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.edit_rounded,
                                size: 16,
                                color: Color(0xFF3C21B7),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Nom complet en gras, centré
                    Text(
                      user.fullName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Badge de rôle dynamique ("Professeur" en violet ou "Parent" en indigo)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(
                        color: isTeacher
                            ? const Color(0xFF8B63DA).withOpacity(0.9)
                            : const Color(0xFF2A1035).withOpacity(0.65),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.4),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isTeacher ? Icons.school_rounded : Icons.family_restroom_rounded,
                            color: Colors.white,
                            size: 15,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isTeacher ? locale.translate('teacher') : locale.translate('parent'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Si Professeur : Matière enseignée
                    if (isTeacher) ...[
                      const SizedBox(height: 6),
                      Text(
                        user.matiere.isNotEmpty ? user.matiere : 'Mathématiques & Sciences',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.92),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],

                    // Si Parent : Sélecteur horizontal d'enfants (Bascule instantanée, cahier des charges 5.1)
                    if (!isTeacher && user.children.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          shrinkWrap: true,
                          itemCount: user.children.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, idx) {
                            final child = user.children[idx];
                            final isSelected = idx == user.selectedChildIndex;

                            return ChoiceChip(
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.face_rounded,
                                    size: 16,
                                    color: isSelected ? const Color(0xFF3C21B7) : Colors.white,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(child.name),
                                  if (child.classe.isNotEmpty) ...[
                                    const SizedBox(width: 4),
                                    Text(
                                      '(${child.classe})',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isSelected
                                            ? const Color(0xFF3C21B7).withOpacity(0.8)
                                            : Colors.white.withOpacity(0.8),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              selected: isSelected,
                              selectedColor: Colors.white,
                              backgroundColor: Colors.white.withOpacity(0.2),
                              side: BorderSide(
                                color: isSelected ? Colors.white : Colors.white.withOpacity(0.3),
                                width: 1.2,
                              ),
                              labelStyle: TextStyle(
                                color: isSelected ? const Color(0xFF3C21B7) : Colors.white,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                fontSize: 12,
                              ),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              onSelected: (_) => auth.selectChild(idx),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // ═════════════════════════════════════════════════════════════════
            // 2. CARTE BLANCHE / CLAIRE ARRONDIE REMONTANT SUR LE HEADER
            // ═════════════════════════════════════════════════════════════════
            Transform.translate(
              offset: const Offset(0, -22),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.getSurface(context),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.35 : 0.07),
                      blurRadius: 24,
                      offset: const Offset(0, -6),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                  child: Column(
                    children: [
                      // Item 1 : Modifier le profil
                      _buildMenuItem(
                        context: context,
                        icon: Icons.person_outline_rounded,
                        label: locale.translate('edit_profile'),
                        onTap: () => ProfileEditDialog.show(context),
                      ),
                      _buildDivider(context),

                      // Item 2 : Mes statistiques
                      _buildMenuItem(
                        context: context,
                        icon: Icons.bar_chart_rounded,
                        label: locale.translate('my_stats'),
                        onTap: () => ProfileStatsDialog.show(context),
                      ),
                      _buildDivider(context),

                      // Item 3 : Paramètres
                      _buildMenuItem(
                        context: context,
                        icon: Icons.settings_outlined,
                        label: locale.translate('settings'),
                        onTap: () => ProfileSettingsDialog.show(context),
                      ),
                      _buildDivider(context),

                      // Item 4 : Langue (Français / العربية / English)
                      _buildMenuItem(
                        context: context,
                        icon: Icons.language_rounded,
                        label: locale.translate('language'),
                        badgeText: locale.locale.languageCode.toUpperCase(),
                        onTap: () => LanguageSelectorSheet.show(context),
                      ),
                      _buildDivider(context),

                      // Item 5 : Assistant IA (Chatbot)
                      _buildMenuItem(
                        context: context,
                        icon: Icons.smart_toy_outlined,
                        label: locale.translate('ai_assistant'),
                        onTap: () {
                          if (widget.onNavigateToChatbot != null) {
                            widget.onNavigateToChatbot!();
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Ouverture du Chatbot IA...')),
                            );
                          }
                        },
                      ),
                      _buildDivider(context),

                      // Item 6 : Documents d'inscription (Uniquement pour Parent, cahier des charges 3.3)
                      if (!isTeacher) ...[
                        _buildMenuItem(
                          context: context,
                          icon: Icons.folder_shared_outlined,
                          label: locale.translate('registration_docs'),
                          onTap: () {
                            if (widget.onNavigateToInscription != null) {
                              widget.onNavigateToInscription!();
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Ouverture du dossier d\'inscription...')),
                              );
                            }
                          },
                        ),
                        _buildDivider(context),
                      ],

                      // Item 7 : Aide
                      _buildMenuItem(
                        context: context,
                        icon: Icons.help_outline_rounded,
                        label: locale.translate('help'),
                        onTap: () => ProfileHelpDialog.show(context),
                      ),
                      _buildDivider(context),

                      const SizedBox(height: 12),

                      // Item 8 : Se Déconnecter (Visuellement séparé avec icône et texte rouge)
                      _buildLogoutItem(
                        context: context,
                        label: locale.translate('logout'),
                        onTap: () => _confirmLogout(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construit un élément de menu standard conforme au design de référence.
  /// 
  /// Format : Icône ronde noire à gauche + Label en gras + Chevron ">" à droite.
  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    String? badgeText,
  }) {
    final isDark = AppColors.isDark(context);
    final isRtl = Provider.of<LocaleProvider>(context).isRtl;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      // Icône ronde noire à gauche (ou violet sombre en mode dark)
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2E1038) : const Color(0xFF1E1035),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 20,
        ),
      ),
      // Label principal
      title: Text(
        label,
        style: AppTextStyles.bodyMediumOf(context).copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
      // Trailing : Badge optionnel + Chevron ">"
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badgeText != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.brandPrimary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                badgeText,
                style: const TextStyle(
                  color: AppColors.brandPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Icon(
            isRtl ? Icons.arrow_back_ios_rounded : Icons.arrow_forward_ios_rounded,
            size: 15,
            color: AppColors.getTextSecondary(context).withOpacity(0.7),
          ),
        ],
      ),
    );
  }

  /// Construit l'élément de déconnexion rouge et visuellement séparé.
  Widget _buildLogoutItem({
    required BuildContext context,
    required String label,
    required VoidCallback onTap,
  }) {
    final isRtl = Provider.of<LocaleProvider>(context).isRtl;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      // Icône ronde rouge
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.statusError.withOpacity(0.12),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.logout_rounded,
          color: AppColors.statusError,
          size: 20,
        ),
      ),
      // Label rouge en gras
      title: Text(
        label,
        style: AppTextStyles.bodyMediumOf(context).copyWith(
          color: AppColors.statusError,
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
      ),
      // Chevron rouge
      trailing: Icon(
        isRtl ? Icons.arrow_back_ios_rounded : Icons.arrow_forward_ios_rounded,
        size: 15,
        color: AppColors.statusError.withOpacity(0.8),
      ),
    );
  }

  /// Séparateur fin entre chaque élément de liste.
  Widget _buildDivider(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 0.8,
      color: AppColors.getBorder(context).withOpacity(0.45),
      indent: 52,
    );
  }
}
