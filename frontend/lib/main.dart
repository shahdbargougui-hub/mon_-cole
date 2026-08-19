import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/locale_provider.dart';
import 'shared/models/user_model.dart';
import 'features/auth/splash_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/signup_identity_screen.dart';
import 'features/auth/signup_role_screen.dart';
import 'features/auth/signup_credentials_screen.dart';
import 'features/auth/otp_verification_screen.dart';
import 'features/auth/forgot_password_screen.dart';
import 'features/auth/map_picker_screen.dart';
import 'features/auth/document_upload_screen.dart';
import 'features/auth/profile_photo_picker_screen.dart';
// Shells — own the bottom nav and all internal navigation; never push routes.
import 'features/professeur/teacher_main_shell.dart';
import 'features/parent/parent_main_shell.dart';
import 'features/chatbot/lottie_showcase_screen.dart';
import 'features/chat/responsive_chat_view.dart';
import 'features/chat/models/chat_models.dart';

/// Point d'entrée principal de l'application mobile "Mon École".
/// 
/// Initialise et lance l'arbre complet des composants Flutter avec support du thème réactif,
/// du gestionnaire d'authentification et de l'internationalisation avec direction RTL.
/// @return void
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ],
      child: const MonEcoleApp(),
    ),
  );
}

/// Widget racine configurant le thème officiel (Clair/Sombre), la langue et la navigation globale.
class MonEcoleApp extends StatelessWidget {
  const MonEcoleApp({super.key});

  /// Construit la structure globale de l'application avec le thème et le navigateur racine.
  /// 
  /// @param context Le contexte de construction Flutter.
  /// @return Widget L'application MaterialApp configurée.
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);

    return MaterialApp(
      title: 'Mon École',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      locale: localeProvider.locale,
      supportedLocales: const [
        Locale('fr', ''),
        Locale('ar', ''),
        Locale('en', ''),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: localeProvider.textDirection,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const AppShellNavigator(),
    );
  }
}

/// Navigateur de premier niveau gérant les redirections du flux d'authentification et les espaces principaux.
class AppShellNavigator extends StatefulWidget {
  const AppShellNavigator({super.key});

  @override
  State<AppShellNavigator> createState() => _AppShellNavigatorState();
}

/// État du navigateur racine contrôlant la route active.
class _AppShellNavigatorState extends State<AppShellNavigator> {
  /// Identifiant de la route d'authentification ou de l'espace courant ('splash', 'login', 'parent_home', 'prof_home', etc.)
  String _currentRoute = 'splash';

  /// Modifie la route courante pour afficher la page ou l'espace cible.
  /// 
  /// @param route Le nom de la route d'accès souhaitée.
  /// @return void
  /// @sideEffects Met à jour l'état visuel et déclenche la reconstruction de la vue.
  void _goto(String route) => setState(() => _currentRoute = route);

  /// Génère l'écran approprié en fonction du nom de la route active.
  /// 
  /// @param context Le contexte de construction Flutter.
  /// @return Widget Le composant d'écran correspondant à la route courante.
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    switch (_currentRoute) {
      // ── Flux d'authentification ───────────────────────────────────────────────
      case 'splash':
        return SplashScreen(onFinish: () => _goto('login'));

      case 'login':
        return LoginScreen(
          onLoginSuccess: (roleIndex) {
            final role = roleIndex == 1 ? UserRole.professeur : UserRole.parent;
            authProvider.loginWithRole(role);
            _goto(roleIndex == 1 ? 'prof_home' : 'parent_home');
          },
          onGoToSignup: () => _goto('signup1'),
          onForgotPassword: () => _goto('forgot'),
        );

      case 'signup1':
        return SignupIdentityScreen(
          onNextStep: (fName, lName, phone) => _goto('signup2'),
          onBack: () => _goto('login'),
        );

      case 'signup2':
        return SignupRoleScreen(
          onNextStep: (role, details) => _goto('signup3'),
          onBack: () => _goto('signup1'),
        );

      case 'signup3':
        return SignupCredentialsScreen(
          onFinishSignup: (email, pass) => _goto('otp'),
          onBack: () => _goto('signup2'),
        );

      case 'otp':
        return OtpVerificationScreen(
          destination: 'parent@ecole.tn',
          onVerified: () => _goto('map'),
          onBack: () => _goto('signup3'),
        );

      case 'map':
        return MapPickerScreen(
          onAddressConfirmed: (addr) => _goto('docs'),
          onBack: () => _goto('otp'),
        );

      case 'docs':
        return DocumentUploadScreen(
          onCompleted: () => _goto('photo'),
          onBack: () => _goto('map'),
        );

      case 'photo':
        return ProfilePhotoPickerScreen(
          onPhotoConfirmed: () {
            authProvider.loginWithRole(UserRole.parent);
            _goto('parent_home');
          },
          onSkip: () {
            authProvider.loginWithRole(UserRole.parent);
            _goto('parent_home');
          },
        );

      case 'forgot':
        return ForgotPasswordScreen(
          onResetSuccess: () => _goto('login'),
          onBack: () => _goto('login'),
        );

      // ── Espaces principaux (Parent & Enseignant) ──────────────────────────────
      case 'prof_home':
        return TeacherMainShell(
          onLogout: () => _goto('login'),
        );

      case 'parent_home':
        return ParentMainShell(
          onLogout: () => _goto('login'),
        );

      case 'showcase':
        return LottieShowcaseScreen(
          onBack: () => _goto('login'),
        );

      case 'chat_demo':
        return ResponsiveChatView(
          role: ChatRole.professeur,
          onBackToHome: () => _goto('login'),
        );

      default:
        return SplashScreen(onFinish: () => _goto('login'));
    }
  }
}
