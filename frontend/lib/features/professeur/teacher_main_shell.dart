import 'package:flutter/material.dart';
import '../../shared/widgets/custom_bottom_nav.dart';
import '../../shared/widgets/kids_icon.dart';
import '../../shared/widgets/mon_ecole_app_bar.dart';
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

/// Maps each nav tab index → the primary section index it displays.
const List<int> _navTabToSection = [0, 1, 8, 2, 10];

/// Maps a section index → which nav tab should be highlighted.
int _sectionToNavTab(int section) {
  switch (section) {
    case 1:  return 1; // Planning
    case 8:  return 2; // Messages
    case 2:
    case 3:  return 3; // Classes / Cours
    case 10: return 4; // Profil
    default: return 0; // Accueil (and all sub-screens)
  }
}

/// Maps section index → AppBar title string.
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
    default: return 'Mon École 🏫'; // Accueil
  }
}

/// TeacherMainShell — wraps all teacher screens under a single persistent
/// AppBar + kids-themed bottom navigation bar. Navigation is fully internal:
/// tapping a tab calls setState to update [_currentSection]; AnimatedSwitcher
/// fades between widgets. No Navigator.push is ever used.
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

  /// Central navigation method — the single source of truth.
  void _navigateTo(int section) {
    if (_currentSection == section) return;
    setState(() => _currentSection = section);
  }

  /// Whether the current section has a "back to home" action.
  bool get _canGoBack => _currentSection != 0;

  /// Builds the correct screen content for the current section index.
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
        );
      case 0:
      default:
        return TeacherHomeScreen(onNavigateToSection: _navigateTo);
    }
  }

  @override
  Widget build(BuildContext context) {
    final int navTab = _sectionToNavTab(_currentSection);

    return Scaffold(
      // ── Single shared AppBar — title changes, design stays identical ──
      appBar: MonEcoleAppBar(
        title: _titleForSection(_currentSection),
        onBack: _canGoBack ? () => _navigateTo(0) : null,
      ),

      // ── Single global bottom nav — always present, never pushed ──
      bottomNavigationBar: CustomBottomNav(
        currentIndex: navTab,
        onTap: (tabIndex) {
          setState(() => _currentSection = _navTabToSection[tabIndex]);
        },
        onFabTap: () => _navigateTo(8),
        fabLabel: 'Chat',
        fabIcon: Icons.chat_bubble_rounded,
        items: const [
          CustomNavItem(
            icon: Icons.home_rounded,
            label: 'Accueil',
            colorTheme: KidsIconTheme.purple,
          ),
          CustomNavItem(
            icon: Icons.calendar_month_rounded,
            label: 'Planning',
            colorTheme: KidsIconTheme.orange,
          ),
          CustomNavItem(
            icon: Icons.groups_rounded,
            label: 'Classes',
            colorTheme: KidsIconTheme.blue,
          ),
          CustomNavItem(
            icon: Icons.person_rounded,
            label: 'Profil',
            colorTheme: KidsIconTheme.green,
          ),
        ],
      ),

      // ── Smooth fade transition between screens — no route push ──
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
