import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gestionnaire réactif de la langue et de l'internationalisation (LocaleProvider).
/// 
/// Supporte les 3 langues officielles :
/// - Français (fr) : LTR
/// - Arabe (ar) : RTL (Directionality inversée automatiquement)
/// - Anglais (en) : LTR
/// 
/// Sauvegarde le choix dans les `SharedPreferences` et notifie les consommateurs pour
/// une mise à jour instantanée de l'interface et de la direction d'écriture.
class LocaleProvider extends ChangeNotifier {
  static const String _prefKey = 'app_language_code';

  Locale _locale = const Locale('fr');

  /// Retourne la [Locale] actuellement sélectionnée.
  Locale get locale => _locale;

  /// Indique si la langue active est de droite à gauche (RTL, ex: Arabe).
  bool get isRtl => _locale.languageCode == 'ar';

  /// Retourne la direction du texte pour le composant [Directionality].
  TextDirection get textDirection =>
      isRtl ? TextDirection.rtl : TextDirection.ltr;

  /// Constructeur initialisant et restaurant la langue depuis le stockage local.
  LocaleProvider() {
    _loadLocaleFromPrefs();
  }

  /// Charge la préférence de langue sauvegardée dans SharedPreferences.
  /// 
  /// @return Future<void>
  /// @sideEffects Met à jour `_locale` et notifie les widgets abonnés.
  Future<void> _loadLocaleFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString(_prefKey);
      if (savedCode != null && (savedCode == 'fr' || savedCode == 'ar' || savedCode == 'en')) {
        _locale = Locale(savedCode);
        notifyListeners();
      }
    } catch (_) {
      // Ignorer silencieusement en cas d'erreur de lecture
    }
  }

  /// Définit une nouvelle langue, la persiste et notifie l'application.
  /// 
  /// @param languageCode Code de langue ISO ('fr', 'ar', 'en').
  /// @return Future<void>
  Future<void> setLocale(String languageCode) async {
    if (_locale.languageCode == languageCode) return;
    _locale = Locale(languageCode);
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, languageCode);
    } catch (_) {}
  }

  /// Dictionnaire de traductions pour les libellés de l'écran de profil et des sous-écrans.
  static final Map<String, Map<String, String>> _translations = {
    'fr': {
      'profile': 'Mon Profil',
      'back': 'Retour',
      'teacher': 'Professeur',
      'parent': 'Parent',
      'admin': 'Administrateur',
      'edit_profile': 'Modifier le profil',
      'my_stats': 'Mes statistiques',
      'settings': 'Paramètres',
      'language': 'Langue',
      'ai_assistant': 'Assistant IA',
      'registration_docs': 'Documents d\'inscription',
      'help': 'Aide',
      'logout': 'Se déconnecter',
      'logout_confirm_title': 'Se Déconnecter ?',
      'logout_confirm_desc': 'Voulez-vous vraiment vous déconnecter de votre compte ?',
      'cancel': 'Annuler',
      'confirm': 'Déconnecter',
      'save': 'Enregistrer',
      'success_save': 'Profil mis à jour avec succès',
      'dark_mode': 'Mode Sombre',
      'light_mode': 'Mode Clair',
      'select_photo': 'Changer la photo de profil',
      'take_photo': 'Prendre une photo',
      'choose_gallery': 'Choisir depuis la galerie',
      'remove_photo': 'Supprimer la photo',
      'children_label': 'Mes Enfants',
      'subject': 'Matière enseignée',
      'classes': 'Classes assignées',
      'father': 'Père',
      'mother': 'Mère',
      'phone': 'Téléphone',
      'email': 'Adresse E-mail',
      'address': 'Adresse du domicile',
      'city': 'Ville',
      'gps': 'Localisation GPS',
    },
    'ar': {
      'profile': 'ملفي الشخصي',
      'back': 'رجوع',
      'teacher': 'أستاذ',
      'parent': 'ولي أمر',
      'admin': 'إدارة',
      'edit_profile': 'تعديل الملف الشخصي',
      'my_stats': 'إحصائياتي',
      'settings': 'الإعدادات',
      'language': 'اللغة',
      'ai_assistant': 'المساعد الذكي (IA)',
      'registration_docs': 'وثائق التسجيل',
      'help': 'المساعدة والدعم',
      'logout': 'تسجيل الخروج',
      'logout_confirm_title': 'تسجيل الخروج ؟',
      'logout_confirm_desc': 'هل أنت متأكد من رغبتك في تسجيل الخروج من حسابك ؟',
      'cancel': 'إلغاء',
      'confirm': 'تأكيد الخروج',
      'save': 'حفظ التعديلات',
      'success_save': 'تم تحديث الملف الشخصي بنجاح',
      'dark_mode': 'الوضع الليلي',
      'light_mode': 'الوضع النهاري',
      'select_photo': 'تغيير الصورة الشخصية',
      'take_photo': 'التقاط صورة بالكاميرا',
      'choose_gallery': 'اختيار من المعرض',
      'remove_photo': 'حذف الصورة',
      'children_label': 'أبنائي',
      'subject': 'المادة التدريسية',
      'classes': 'الأقسام المسندة',
      'father': 'الأب',
      'mother': 'الأم',
      'phone': 'رقم الهاتف',
      'email': 'البريد الإلكتروني',
      'address': 'عنوان السكن',
      'city': 'المدينة',
      'gps': 'الموقع الجغرافي GPS',
    },
    'en': {
      'profile': 'My Profile',
      'back': 'Back',
      'teacher': 'Teacher',
      'parent': 'Parent',
      'admin': 'Administrator',
      'edit_profile': 'Edit Profile',
      'my_stats': 'My Statistics',
      'settings': 'Settings',
      'language': 'Language',
      'ai_assistant': 'AI Assistant',
      'registration_docs': 'Registration Documents',
      'help': 'Help & Support',
      'logout': 'Log Out',
      'logout_confirm_title': 'Log Out?',
      'logout_confirm_desc': 'Are you sure you want to log out from your account?',
      'cancel': 'Cancel',
      'confirm': 'Log Out',
      'save': 'Save Changes',
      'success_save': 'Profile updated successfully',
      'dark_mode': 'Dark Mode',
      'light_mode': 'Light Mode',
      'select_photo': 'Change profile photo',
      'take_photo': 'Take a photo',
      'choose_gallery': 'Choose from gallery',
      'remove_photo': 'Remove photo',
      'children_label': 'My Children',
      'subject': 'Teaching Subject',
      'classes': 'Assigned Classes',
      'father': 'Father',
      'mother': 'Mother',
      'phone': 'Phone Number',
      'email': 'Email Address',
      'address': 'Home Address',
      'city': 'City',
      'gps': 'GPS Location',
    },
  };

  /// Traduit une clé donnée selon la langue actuellement sélectionnée.
  /// 
  /// @param key La clé de traduction.
  /// @return String Le texte traduit ou la clé si non trouvée.
  String translate(String key) {
    final lang = _locale.languageCode;
    return _translations[lang]?[key] ?? _translations['fr']?[key] ?? key;
  }
}
