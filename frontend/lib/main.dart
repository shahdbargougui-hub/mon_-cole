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
import 'features/professeur/teacher_home_screen.dart';
import 'features/professeur/teacher_planning_screen.dart';
import 'features/professeur/teacher_classes_screen.dart';
import 'features/professeur/teacher_courses_screen.dart';
import 'features/professeur/teacher_gradebook_screen.dart';
import 'features/professeur/teacher_bulletin_preview_screen.dart';
import 'features/professeur/teacher_attendance_screen.dart';
import 'features/professeur/teacher_emergency_alert_screen.dart';
import 'features/professeur/teacher_messages_screen.dart';
import 'features/professeur/teacher_absence_declaration_screen.dart';
import 'features/professeur/teacher_profile_screen.dart';
import 'features/parent/parent_home_screen.dart';
import 'features/parent/parent_child_detail_screen.dart';
import 'features/parent/parent_schedule_screen.dart';
import 'features/parent/parent_bulletin_screen.dart';
import 'features/parent/parent_courses_screen.dart';
import 'features/parent/parent_gps_tracking_screen.dart';
import 'features/parent/parent_teachers_list_screen.dart';
import 'features/parent/parent_messages_screen.dart';
import 'features/parent/parent_calendar_screen.dart';
import 'features/parent/parent_profile_screen.dart';
import 'features/parent/parent_inscription_screen.dart';

/// Point d'entrée principal de l'application mobile "Mon École".
void main() {
  runApp(const MonEcoleApp());
}

/// Widget racine configurant le thème officiel et la navigation d'exposition des modules.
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

/// Shell de démonstration interactive permettant de naviguer à travers tous les écrans implémentés.
class AppShellNavigator extends StatefulWidget {
  const AppShellNavigator({super.key});

  @override
  State<AppShellNavigator> createState() => _AppShellNavigatorState();
}

class _AppShellNavigatorState extends State<AppShellNavigator> {
  /// Route active parmi tous les modules de l'application.
  String _currentRoute = 'splash';
  /// Sous-section active du module Professeur (0 = accueil).
  int _teacherSubSection = 0;
  /// Sous-section active du module Parent :
  /// 0=Accueil 1=Fiche 2=EdT 3=Bulletin 4=Cours 5=GPS 6=Enseignants 7=Messages 8=Agenda 9=Profil 10=Dossier
  int _parentSubSection = 0;

  @override
  Widget build(BuildContext context) {
    switch (_currentRoute) {
      case 'splash':
        return SplashScreen(
          onFinish: () => setState(() => _currentRoute = 'login'),
        );
      case 'login':
        return LoginScreen(
          onLoginSuccess: (roleIndex) {
            setState(() {
              if (roleIndex == 1) {
                _currentRoute = 'prof_home';
              } else {
                _currentRoute = 'parent_home';
              }
            });
          },
          onGoToSignup: () => setState(() => _currentRoute = 'signup1'),
          onForgotPassword: () => setState(() => _currentRoute = 'forgot'),
        );
      case 'signup1':
        return SignupIdentityScreen(
          onNextStep: (fName, lName, phone) => setState(() => _currentRoute = 'signup2'),
          onBack: () => setState(() => _currentRoute = 'login'),
        );
      case 'signup2':
        return SignupRoleScreen(
          onNextStep: (role, details) => setState(() => _currentRoute = 'signup3'),
          onBack: () => setState(() => _currentRoute = 'signup1'),
        );
      case 'signup3':
        return SignupCredentialsScreen(
          onFinishSignup: (email, pass) => setState(() => _currentRoute = 'otp'),
          onBack: () => setState(() => _currentRoute = 'signup2'),
        );
      case 'otp':
        return OtpVerificationScreen(
          destination: 'parent@ecole.tn',
          onVerified: () => setState(() => _currentRoute = 'map'),
          onBack: () => setState(() => _currentRoute = 'signup3'),
        );
      case 'map':
        return MapPickerScreen(
          onAddressConfirmed: (addr) => setState(() => _currentRoute = 'docs'),
          onBack: () => setState(() => _currentRoute = 'otp'),
        );
      case 'docs':
        return DocumentUploadScreen(
          onCompleted: () => setState(() => _currentRoute = 'photo'),
          onBack: () => setState(() => _currentRoute = 'map'),
        );
      case 'photo':
        return ProfilePhotoPickerScreen(
          onPhotoConfirmed: () => setState(() => _currentRoute = 'parent_home'),
          onSkip: () => setState(() => _currentRoute = 'parent_home'),
        );
      case 'forgot':
        return ForgotPasswordScreen(
          onResetSuccess: () => setState(() => _currentRoute = 'login'),
          onBack: () => setState(() => _currentRoute = 'login'),
        );
      case 'prof_home':
        switch (_teacherSubSection) {
          case 1:
            return TeacherPlanningScreen(onBack: () => setState(() => _teacherSubSection = 0));
          case 2:
            return TeacherClassesScreen(onBack: () => setState(() => _teacherSubSection = 0));
          case 3:
            return TeacherCoursesScreen(onBack: () => setState(() => _teacherSubSection = 0));
          case 4:
            return TeacherGradebookScreen(onBack: () => setState(() => _teacherSubSection = 0));
          case 5:
            return TeacherEmergencyAlertScreen(onBack: () => setState(() => _teacherSubSection = 0));
          case 6:
            return TeacherBulletinPreviewScreen(onBack: () => setState(() => _teacherSubSection = 0));
          case 7:
            return TeacherAttendanceScreen(onBack: () => setState(() => _teacherSubSection = 0));
          case 8:
            return TeacherMessagesScreen(onBack: () => setState(() => _teacherSubSection = 0));
          case 9:
            return TeacherAbsenceDeclarationScreen(onBack: () => setState(() => _teacherSubSection = 0));
          case 10:
            return TeacherProfileScreen(onBack: () => setState(() => _teacherSubSection = 0));
          default:
            return TeacherHomeScreen(
              onNavigateToSection: (sec) => setState(() => _teacherSubSection = sec),
            );
        }
      case 'parent_home':
        switch (_parentSubSection) {
          case 1:
            return ParentChildDetailScreen(
              onBack: () => setState(() => _parentSubSection = 0));
          case 2:
            return ParentScheduleScreen(
              onBack: () => setState(() => _parentSubSection = 0));
          case 3:
            return ParentBulletinScreen(
              onBack: () => setState(() => _parentSubSection = 0));
          case 4:
            return ParentCoursesScreen(
              onBack: () => setState(() => _parentSubSection = 0));
          case 5:
            return ParentGpsTrackingScreen(
              onBack: () => setState(() => _parentSubSection = 0));
          case 6:
            return ParentTeachersListScreen(
              onBack: () => setState(() => _parentSubSection = 0),
              onMessageTeacher: (name) => setState(() => _parentSubSection = 7),
            );
          case 7:
            return ParentMessagesScreen(
              onBack: () => setState(() => _parentSubSection = 0));
          case 8:
            return ParentCalendarScreen(
              onBack: () => setState(() => _parentSubSection = 0));
          case 9:
            return ParentProfileScreen(
              onBack: () => setState(() => _parentSubSection = 0),
              onLogout: () => setState(() => _currentRoute = 'login'),
            );
          case 10:
            return ParentInscriptionScreen(
              onBack: () => setState(() => _parentSubSection = 0));
          default:
            return ParentHomeScreen(
              onNavigate: (section) => setState(() => _parentSubSection = section),
            );
        }
      default:
        return SplashScreen(onFinish: () => setState(() => _currentRoute = 'login'));
    }
  }
}
