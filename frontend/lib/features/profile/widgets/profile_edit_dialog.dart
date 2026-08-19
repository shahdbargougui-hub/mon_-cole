import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../shared/models/user_model.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/primary_button.dart';

/// Boîte modale de modification des données du profil utilisateur.
/// 
/// Adapte dynamiquement les champs de saisie selon le rôle de l'utilisateur :
/// - **Professeur** : Nom, Prénom, Téléphone, Spécialité/Matière, E-mail, Classes attribuées.
/// - **Parent** : Noms & Prénoms des deux parents (Père et Mère), Téléphones respectifs,
///   E-mail de contact, Ville, Adresse postale et Localisation du domicile.
class ProfileEditDialog extends StatefulWidget {
  /// Crée une instance du formulaire d'édition de profil.
  const ProfileEditDialog({super.key});

  /// Affiche la boîte de dialogue d'édition de manière modale.
  /// 
  /// @param context Le contexte de construction Flutter.
  /// @return Future<void>
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ProfileEditDialog(),
    );
  }

  @override
  State<ProfileEditDialog> createState() => _ProfileEditDialogState();
}

class _ProfileEditDialogState extends State<ProfileEditDialog> {
  late TextEditingController _nomCtrl;
  late TextEditingController _prenomCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _matiereCtrl;
  late TextEditingController _classesCtrl;

  late TextEditingController _nomPereCtrl;
  late TextEditingController _prenomPereCtrl;
  late TextEditingController _phonePereCtrl;
  late TextEditingController _nomMereCtrl;
  late TextEditingController _prenomMereCtrl;
  late TextEditingController _phoneMereCtrl;
  late TextEditingController _villeCtrl;
  late TextEditingController _adresseCtrl;
  late TextEditingController _gpsCtrl;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final user = auth.currentUser;

    _nomCtrl = TextEditingController(text: user.nom);
    _prenomCtrl = TextEditingController(text: user.prenom);
    _emailCtrl = TextEditingController(text: user.email);
    _phoneCtrl = TextEditingController(text: user.telephone);
    _matiereCtrl = TextEditingController(text: user.matiere);
    _classesCtrl = TextEditingController(text: user.classes);

    _nomPereCtrl = TextEditingController(text: user.nomPere);
    _prenomPereCtrl = TextEditingController(text: user.prenomPere);
    _phonePereCtrl = TextEditingController(text: user.telephonePere);
    _nomMereCtrl = TextEditingController(text: user.nomMere);
    _prenomMereCtrl = TextEditingController(text: user.prenomMere);
    _phoneMereCtrl = TextEditingController(text: user.telephoneMere);
    _villeCtrl = TextEditingController(text: user.ville);
    _adresseCtrl = TextEditingController(text: user.adresseDomicile);
    _gpsCtrl = TextEditingController(text: user.coordGPS);
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _matiereCtrl.dispose();
    _classesCtrl.dispose();
    _nomPereCtrl.dispose();
    _prenomPereCtrl.dispose();
    _phonePereCtrl.dispose();
    _nomMereCtrl.dispose();
    _prenomMereCtrl.dispose();
    _phoneMereCtrl.dispose();
    _villeCtrl.dispose();
    _adresseCtrl.dispose();
    _gpsCtrl.dispose();
    super.dispose();
  }

  /// Sauvegarde les modifications saisies dans le provider d'authentification.
  /// 
  /// @return Future<void>
  /// @sideEffects Met à jour le profil de l'utilisateur et ferme le modal.
  Future<void> _handleSave() async {
    setState(() => _isSaving = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final current = auth.currentUser;

    UserModel updated;
    if (current.role == UserRole.professeur) {
      updated = current.copyWith(
        nom: _nomCtrl.text.trim(),
        prenom: _prenomCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        telephone: _phoneCtrl.text.trim(),
        matiere: _matiereCtrl.text.trim(),
        classes: _classesCtrl.text.trim(),
      );
    } else {
      updated = current.copyWith(
        nomPere: _nomPereCtrl.text.trim(),
        prenomPere: _prenomPereCtrl.text.trim(),
        telephonePere: _phonePereCtrl.text.trim(),
        nomMere: _nomMereCtrl.text.trim(),
        prenomMere: _prenomMereCtrl.text.trim(),
        telephoneMere: _phoneMereCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        telephone: _phonePereCtrl.text.trim().isNotEmpty
            ? _phonePereCtrl.text.trim()
            : _phoneMereCtrl.text.trim(),
        nom: _nomPereCtrl.text.trim(),
        prenom: _prenomPereCtrl.text.trim(),
        ville: _villeCtrl.text.trim(),
        adresseDomicile: _adresseCtrl.text.trim(),
        coordGPS: _gpsCtrl.text.trim(),
      );
    }

    await auth.updateProfile(updated);
    if (!mounted) return;
    setState(() => _isSaving = false);

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          Provider.of<LocaleProvider>(context, listen: false)
              .translate('success_save'),
        ),
        backgroundColor: AppColors.statusSuccess,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final locale = Provider.of<LocaleProvider>(context);
    final isTeacher = auth.currentUser.role == UserRole.professeur;

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: const [AppColors.cardShadow],
      ),
      child: Column(
        children: [
          // Barre de glissement supérieure
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          // En-tête du modal
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  locale.translate('edit_profile'),
                  style: AppTextStyles.h2Of(context).copyWith(
                    color: AppColors.brandPrimaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Formulaire de saisie scrollable
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (isTeacher) ...[
                  // ─── Champs Professeur ───
                  CustomTextField(
                    label: 'Prénom',
                    controller: _prenomCtrl,
                    prefixIcon: Icons.person_outline_rounded,
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    label: 'Nom de famille',
                    controller: _nomCtrl,
                    prefixIcon: Icons.badge_outlined,
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    label: locale.translate('email'),
                    controller: _emailCtrl,
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    label: locale.translate('phone'),
                    controller: _phoneCtrl,
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    label: locale.translate('subject'),
                    controller: _matiereCtrl,
                    prefixIcon: Icons.menu_book_rounded,
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    label: locale.translate('classes'),
                    controller: _classesCtrl,
                    prefixIcon: Icons.groups_rounded,
                  ),
                ] else ...[
                  // ─── Champs Parent (Père & Mère) ───
                  Text(
                    'Informations du Père 👨',
                    style: AppTextStyles.bodyMediumOf(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.brandPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Prénom du Père',
                          controller: _prenomPereCtrl,
                          prefixIcon: Icons.person_outline,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomTextField(
                          label: 'Nom du Père',
                          controller: _nomPereCtrl,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  CustomTextField(
                    label: 'Téléphone du Père',
                    controller: _phonePereCtrl,
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),

                  const SizedBox(height: 20),
                  Text(
                    'Informations de la Mère 👩',
                    style: AppTextStyles.bodyMediumOf(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.brandPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Prénom de la Mère',
                          controller: _prenomMereCtrl,
                          prefixIcon: Icons.person_outline,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomTextField(
                          label: 'Nom de la Mère',
                          controller: _nomMereCtrl,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  CustomTextField(
                    label: 'Téléphone de la Mère',
                    controller: _phoneMereCtrl,
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),

                  const SizedBox(height: 20),
                  Text(
                    'Coordonnées & Domicile 📍',
                    style: AppTextStyles.bodyMediumOf(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.brandPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CustomTextField(
                    label: locale.translate('email'),
                    controller: _emailCtrl,
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 10),
                  CustomTextField(
                    label: locale.translate('city'),
                    controller: _villeCtrl,
                    prefixIcon: Icons.location_city_rounded,
                  ),
                  const SizedBox(height: 10),
                  CustomTextField(
                    label: locale.translate('address'),
                    controller: _adresseCtrl,
                    prefixIcon: Icons.home_work_outlined,
                  ),
                  const SizedBox(height: 10),
                  CustomTextField(
                    label: locale.translate('gps'),
                    controller: _gpsCtrl,
                    prefixIcon: Icons.pin_drop_outlined,
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),

          // Bouton de validation
          Padding(
            padding: const EdgeInsets.all(20),
            child: PrimaryButton(
              label: locale.translate('save'),
              icon: Icons.check_circle_outline_rounded,
              isLoading: _isSaving,
              onPressed: _handleSave,
            ),
          ),
        ],
      ),
    );
  }
}
