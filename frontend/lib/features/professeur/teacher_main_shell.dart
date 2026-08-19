import 'package:flutter/material.dart';
import '../../shared/widgets/custom_bottom_nav.dart';
import '../../shared/widgets/kids_icon.dart';
import '../../shared/widgets/mon_ecole_app_bar.dart';
import '../chatbot/chatbot_screen.dart';
import 'teacher_home_screen.dart';
import 'teacher_planning_screen.dart';
import 'teacher_classes_screen.dart';
import 'teacher_courses_screen.dart';
import 'teacher_gradebook_screen.dart';
import 'teacher_bulletin_preview_screen.dart';
import 'teacher_attendance_screen.dart';
import 'teacher_emergency_alert_screen.dart';
import 'teacher_messages_screen.dart';
import 'teacher_absence_declaration_screen.dart';
import 'teacher_profile_screen.dart';

/// Mappe l'index de chaque onglet de navigation bas vers l'index de la section correspondante.
const List<int> _navTabToSection = [0, 1, 11, 8, 2, 10];

/// Mappe l'index de section vers l'onglet actif dans la barre inférieure.
/// 
/// @param section L'index de la section courante.
/// @return int L'index de l'onglet à surligner.
int _sectionToNavTab(int section) {
  switch (section) {
    case 1:  return 1; // Planning
    case 11: return 2; // Chatbot IA
    case 8:  return 3; // Messages
    case 2:
    case 3:  return 4; // Classes / Cours
    case 10: return 5; // Profil
    default: return 0; // Accueil
  }
}

/// Retourne le titre affiché dans l'AppBar unifiée selon la section active.
/// 
/// @param section L'index de la section.
/// @return String Le titre avec émoji.
String _titleForSection(int section) {
  switch (section) {
    case 1:  return 'Mon Emploi du Temps 📅';
    case 2:  return 'Mes Classes 🏫';
    case 3:  return 'Gestion des Cours 🧪';
    case 4:  return 'Carnet de Notes 📝';
    case 5:  return 'Alerte d\'Urgence 🚨';
    case 6:  return 'Aperçu du Bulletin ⭐';
    case 7:  return 'Saisie des Absences ✅';
    case 8:  return 'Messagerie Parents 💬';
    case 9:  return 'Déclarer une Absence 📝';
    case 10: return 'Mon Profil Enseignant 👩‍🏫';
    case 11: return 'Assistant Chatbot IA 🤖';
    default: return 'Mon École 🏫';
  }
}

/// Conteneur principal Shell pour l'espace Enseignant.
/// Gère l'AppBar unifiée et la navigation inférieure incluant le Chatbot IA.
class TeacherMainShell extends StatefulWidget {
  final int initialSection;
  final VoidCallback? onLogout;

  const TeacherMainShell({
    super.key,
    this.initialSection = 0,
    this.onLogout,
  });

  @override
  State<TeacherMainShell> createState() => _TeacherMainShellState();
}

class _TeacherMainShellState extends State<TeacherMainShell> {
  late int _currentSection;

  @override
  void initState() {
    super.initState();
    _currentSection = widget.initialSection;
  }

  /// Redirige l'utilisateur vers une section spécifique de l'espace enseignant.
  /// 
  /// @param section L'index de la section cible.
  /// @return void
  /// @sideEffects Met à jour l'état visuel et affiche le composant adéquat.
  void _navigateTo(int section) {
    if (_currentSection == section) return;
    setState(() => _currentSection = section);
  }

  /// Vérifie si le bouton de retour doit être affiché dans l'AppBar.
  /// 
  /// @return bool True si l'utilisateur n'est pas sur la page d'accueil.
  bool get _canGoBack => _currentSection != 0;

  /// Retourne le widget correspondant à la section active.
  /// 
  /// @return Widget Le composant d'écran interne.
  Widget _buildScreen() {
    switch (_currentSection) {
      case 1:
        return TeacherPlanningScreen(onBack: () => _navigateTo(0));
      case 2:
        return TeacherClassesScreen(onBack: () => _navigateTo(0));
      case 3:
        return TeacherCoursesScreen(onBack: () => _navigateTo(0));
      case 4:
        return TeacherGradebookScreen(onBack: () => _navigateTo(0));
      case 5:
        return TeacherEmergencyAlertScreen(onBack: () => _navigateTo(0));
      case 6:
        return TeacherBulletinPreviewScreen(onBack: () => _navigateTo(0));
      case 7:
        return TeacherAttendanceScreen(onBack: () => _navigateTo(0));
      case 8:
        return TeacherMessagesScreen(onBack: () => _navigateTo(0));
      case 9:
        return TeacherAbsenceDeclarationScreen(onBack: () => _navigateTo(0));
      case 10:
        return TeacherProfileScreen(
          onBack: () => _navigateTo(0),
          onLogout: widget.onLogout,
          onNavigateToChatbot: () => _navigateTo(11),
        );
      case 11:
        return ChatbotScreen(
          onBack: () => _navigateTo(0),
        );
      case 0:
      default:
        return TeacherHomeScreen(onNavigateToSection: _navigateTo);
    }
  }

  /// Construit la structure globale de l'espace enseignant avec l'AppBar unifiée et la barre de navigation.
  /// 
  /// @param context Le contexte de construction Flutter.
  /// @return Widget La structure Scaffold complète.
  @override
  Widget build(BuildContext context) {
    final int navTab = _sectionToNavTab(_currentSection);
    final bool isStandaloneSection = _currentSection == 11 || _currentSection == 7 || _currentSection == 4;

    return Scaffold(
      appBar: isStandaloneSection
          ? null
          : MonEcoleAppBar(
              title: _titleForSection(_currentSection),
              onBack: _canGoBack ? () => _navigateTo(0) : null,
            ),

      bottomNavigationBar: CustomBottomNav(
        currentIndex: navTab,
        onTap: (tabIndex) {
          setState(() => _currentSection = _navTabToSection[tabIndex]);
        },
        onFabTap: () => _navigateTo(11),
        fabLabel: 'Chatbot',
        fabIcon: Icons.smart_toy_rounded,
        items: const [
          CustomNavItem(
            icon: Icons.home_rounded,
            svgAsset: 'assets/icons/home.svg',
            label: 'Accueil',
            colorTheme: KidsIconTheme.purple,
          ),
          CustomNavItem(
            icon: Icons.calendar_month_rounded,
            svgAsset: 'assets/icons/calendar.svg',
            label: 'Planning',
            colorTheme: KidsIconTheme.orange,
          ),
          CustomNavItem(
            icon: Icons.smart_toy_rounded,
            svgAsset: 'assets/icons/robot.svg',
            label: 'Chatbot',
            colorTheme: KidsIconTheme.purple,
          ),
          CustomNavItem(
            icon: Icons.chat_bubble_rounded,
            svgAsset: 'assets/icons/chat.svg',
            label: 'Messages',
            colorTheme: KidsIconTheme.pink,
          ),
          CustomNavItem(
            icon: Icons.groups_rounded,
            svgAsset: 'assets/icons/groups.svg',
            label: 'Classes',
            colorTheme: KidsIconTheme.blue,
          ),
          CustomNavItem(
            icon: Icons.person_rounded,
            svgAsset: 'assets/icons/profile.svg',
            label: 'Profil',
            colorTheme: KidsIconTheme.green,
          ),
        ],
      ),

      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) =>
            FadeTransition(opacity: animation, child: child),
        child: KeyedSubtree(
          key: ValueKey<int>(_currentSection),
          child: _buildScreen(),
        ),
      ),
    );
  }
}
