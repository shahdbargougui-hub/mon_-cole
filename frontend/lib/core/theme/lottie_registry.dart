/// Registry centralisé des animations Lottie et des images locales pour l'application "Mon École".
/// 
/// Rôle : Garantit l'unicité et la cohérence de l'utilisation des ressources d'animation
/// et d'images stockées localement dans les dossiers `assets/lottie/` et `assets/images/`.
abstract class AppLottieRegistry {
  // ── 1. SPLASH & AUTHENTICATION ──────────────────────────────────────────────

  /// Écran Splash (Slide 1) : Animation principale de marque école
  static const String splashScreen1 = 'assets/lottie/splash_screen1.json';

  /// Écran Splash (Slide 2) : Animation secondaire de transition
  static const String splashScreenTwo = 'assets/lottie/splash_screen_two.json';

  /// Écran Connexion (Login) : Animation école au sommet de la page
  static const String loginSchool = 'assets/lottie/school.json';

  /// Icône bouton "Continuer avec Google"
  static const String googleIcon = 'assets/images/google_icon.png';

  /// Écran OTP Verification : Boucle d'envoi du code OTP
  static const String otpSendingLoop = 'assets/lottie/otp_sending_loop.json';

  /// Écran OTP Verification : Animation de validation checkmark lors du succès
  static const String successCheckmark = 'assets/lottie/success_checkmark.json';

  // ── 2. DASHBOARD PARENT & ENSEIGNANT ───────────────────────────────────────

  /// Bannières d'en-tête (Hero) et illustrations
  static const String familyHeader = 'assets/images/family.png';
  static const String teacherHeader = 'assets/images/teacher.png';
  static const String teacherHeader2 = 'assets/images/teacher 2.png';
  static const String teacherOnTable = 'assets/images/teacher on table.jpeg';
  static const String classroom = 'assets/images/classroom.png';
  static const String kidAvatar = 'assets/images/kid1.png';
  static const String mascotGirl = 'assets/images/mascot_girl.png';

  /// Section Progression de l'enfant / élèves : Animations d'étude
  static const String kidsStudy = 'assets/lottie/kids_study.json';
  static const String studyOnline = 'assets/lottie/study online.json';
  static const String backToSchool = 'assets/lottie/Back to school!.json';

  /// Section Succès / Récompenses : Animation d'enfants joyeux
  static const String happyKids = 'assets/lottie/happy_kids.json';

  /// En-tête de la section Matières / Cours
  static const String courses = 'assets/lottie/courses.json';

  /// Animation pour l'Emploi du temps (Calendrier)
  static const String calendar = 'assets/lottie/calendar.json';

  // ── 3. MATIÈRES / COURS (SUBJECT IMAGES) ──────────────────────────────────

  static const String subjectArabe = 'assets/images/arabe.jpeg';
  static const String subjectFrench = 'assets/images/french.jpeg';
  static const String subjectEnglish = 'assets/images/english.jpeg';
  static const String subjectMath = 'assets/images/mathematique.jpeg';
  static const String subjectScience = 'assets/images/scientifique.jpeg';
  static const String subjectGeography = 'assets/images/geographique.jpeg';
  static const String subjectCivique = 'assets/images/civique.jpeg';
  static const String subjectIslamique = 'assets/images/islamique.jpeg';
  static const String subjectSportArt = 'assets/images/sport_and_art.jpeg';

  // ── 4. CHATBOT & ACTIONS SPÉCIFIQUES ───────────────────────────────────────

  /// Mascot Chatbot (Bulle flottante & Panneau étendu)
  static const String robot = 'assets/lottie/robot.json';

  /// Téléversement de document (Inscription / Fichiers)
  static const String documentUpload = 'assets/lottie/document_upload.json';

  /// Alerte de géofencing (Zone de sécurité / Bus)
  static const String geofencingAlert = 'assets/lottie/geofencing_alert.json';

  // ── ALIAS DE COMPATIBILITÉ (POUR ÉVITER LES RUPTURES D'API) ───────────────

  static const String splashBranding = splashScreen1;
  static const String loginSubmitLoading = loginSchool;
  static const String signupSubmitLoading = loginSchool;
  static const String googleOAuthRedirect = loginSchool;
  static const String otpMailSending = otpSendingLoop;
  static const String otpSuccessCheckmark = successCheckmark;
  static const String teacherScheduleSkeleton = calendar;
  static const String teacherBulletinSuccess = documentUpload;
  static const String teacherAbsenceAlert = geofencingAlert;
  static const String chatTypingDots = otpSendingLoop;
  static const String chatMessageDelivered = successCheckmark;
  static const String parentScheduleSkeleton = calendar;
  static const String parentBulletinDownloadProgress = documentUpload;
  static const String parentGpsGeofenceAlert = geofencingAlert;
  static const String parentGpsPulsingPin = geofencingAlert;
  static const String parentDocumentUploadSuccess = documentUpload;
  static const String parentChatEmptyState = happyKids;
}
