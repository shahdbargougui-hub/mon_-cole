import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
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

/// Point d'entrée principal de l'application mobile "Mon École".
void main() {
  runApp(const MonEcoleApp());
}

/// Widget racine configurant le thème officiel et la navigation globale.
class MonEcoleApp extends StatelessWidget {
  const MonEcoleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mon École',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AppShellNavigator(),
    );
  }
}

/// Top-level navigator — only handles auth-flow route changes.
/// Once inside prof_home or parent_home the matching Shell widget takes over
/// and manages ALL internal navigation via setState (zero Navigator.push calls).
class AppShellNavigator extends StatefulWidget {
  const AppShellNavigator({super.key});

  @override
  State<AppShellNavigator> createState() => _AppShellNavigatorState();
}

class _AppShellNavigatorState extends State<AppShellNavigator> {
  String _currentRoute = 'splash';

  void _goto(String route) => setState(() => _currentRoute = route);

  @override
  Widget build(BuildContext context) {
    switch (_currentRoute) {
      // ── Auth flow ────────────────────────────────────────────────────────────
      case 'splash':
        return SplashScreen(onFinish: () => _goto('login'));

      case 'login':
        return LoginScreen(
          onLoginSuccess: (roleIndex) =>
              _goto(roleIndex == 1 ? 'prof_home' : 'parent_home'),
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
          onPhotoConfirmed: () => _goto('parent_home'),
          onSkip: () => _goto('parent_home'),
        );

      case 'forgot':
        return ForgotPasswordScreen(
          onResetSuccess: () => _goto('login'),
          onBack: () => _goto('login'),
        );

      // ── App shells — own ALL internal navigation, no route pushes ────────────
      case 'prof_home':
        // TeacherMainShell manages its own bottom nav and screen switching
        // internally via setState. Tapping a tab only updates _currentSection.
        return TeacherMainShell(
          onLogout: () => _goto('login'),
        );

      case 'parent_home':
        // ParentMainShell does the same for the parent flow.
        return ParentMainShell(
          onLogout: () => _goto('login'),
        );

      default:
        return SplashScreen(onFinish: () => _goto('login'));
    }
  }
}
