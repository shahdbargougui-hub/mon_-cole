import 'package:flutter/material.dart';
import '../../shared/widgets/custom_bottom_nav.dart';
import '../../shared/widgets/kids_icon.dart';
import '../../shared/widgets/mon_ecole_app_bar.dart';
import 'parent_home_screen.dart';
import 'parent_child_detail_screen.dart';
import 'parent_schedule_screen.dart';
import 'parent_bulletin_screen.dart';
import 'parent_courses_screen.dart';
import 'parent_gps_tracking_screen.dart';
import 'parent_teachers_list_screen.dart';
import 'parent_messages_screen.dart';
import 'parent_calendar_screen.dart';
import 'parent_profile_screen.dart';
import 'parent_inscription_screen.dart';

/// Maps section index → AppBar title string.
String _titleForSection(int section) {
  switch (section) {
    case 1:  return 'Fiche Enfant 👧';
    case 2:  return 'Emploi du Temps 📅';
    case 3:  return 'Bulletin Scolaire ⭐';
    case 4:  return 'Bibliothèque de Cours 🧪';
    case 5:  return 'Suivi GPS Bus 📍';
    case 6:  return 'Mes Enseignants 🧑‍🏫';
    case 7:  return 'Messagerie 💬';
    case 8:  return 'Agenda Scolaire 📆';
    case 9:  return 'Mon Profil 👤';
    case 10: return 'Dossier d\'Inscription 🎒';
    default: return 'Mon École 🏫'; // Accueil
  }
}

/// Conteneur principal Shell pour la section Parent.
/// Owns the shared AppBar and the bottom nav — sub-screens return body only.
class ParentMainShell extends StatefulWidget {
  final int initialSection;
  final VoidCallback? onLogout;

  const ParentMainShell({
    super.key,
    this.initialSection = 0,
    this.onLogout,
  });

  @override
  State<ParentMainShell> createState() => _ParentMainShellState();
}

class _ParentMainShellState extends State<ParentMainShell> {
  late int _parentSubSection;

  @override
  void initState() {
    super.initState();
    _parentSubSection = widget.initialSection;
  }

  void _navigateToSection(int section) {
    setState(() => _parentSubSection = section);
  }

  bool get _canGoBack => _parentSubSection != 0;

  int _getNavIndex(int section) {
    switch (section) {
      case 0:  return 0; // Accueil
      case 2:
      case 8:  return 1; // Agenda / Emploi du temps
      case 7:  return 2; // Messages
      case 4:  return 3; // Cours
      case 9:  return 4; // Profil
      default: return 0;
    }
  }

  void _onBottomNavTap(int navIndex) {
    switch (navIndex) {
      case 0: _navigateToSection(0); break;
      case 1: _navigateToSection(2); break;
      case 2: _navigateToSection(7); break;
      case 3: _navigateToSection(4); break;
      case 4: _navigateToSection(9); break;
    }
  }

  Widget _buildChildWidget() {
    switch (_parentSubSection) {
      case 1:
        return ParentChildDetailScreen(
          onBack: () => _navigateToSection(0),
        );
      case 2:
        return ParentScheduleScreen(
          onBack: () => _navigateToSection(0),
        );
      case 3:
        return ParentBulletinScreen(
          onBack: () => _navigateToSection(0),
        );
      case 4:
        return ParentCoursesScreen(
          onBack: () => _navigateToSection(0),
        );
      case 5:
        // GPS has its own full-screen overlay; it uses extendBodyBehindAppBar
        return ParentGpsTrackingScreen(
          onBack: () => _navigateToSection(0),
        );
      case 6:
        return ParentTeachersListScreen(
          onBack: () => _navigateToSection(0),
          onMessageTeacher: (name) => _navigateToSection(7),
        );
      case 7:
        return ParentMessagesScreen(
          onBack: () => _navigateToSection(0),
        );
      case 8:
        return ParentCalendarScreen(
          onBack: () => _navigateToSection(0),
        );
      case 9:
        return ParentProfileScreen(
          onBack: () => _navigateToSection(0),
          onLogout: widget.onLogout,
        );
      case 10:
        return ParentInscriptionScreen(
          onBack: () => _navigateToSection(0),
        );
      case 0:
      default:
        return ParentHomeScreen(
          onNavigate: (section) => _navigateToSection(section),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final navIndex = _getNavIndex(_parentSubSection);
    // GPS is full-screen — hide our AppBar so the map fills the screen.
    final bool isGps = _parentSubSection == 5;

    return Scaffold(
      // ── Single shared AppBar — title changes, design stays identical ──
      appBar: isGps
          ? null
          : MonEcoleAppBar(
              title: _titleForSection(_parentSubSection),
              onBack: _canGoBack ? () => _navigateToSection(0) : null,
            ),
      extendBodyBehindAppBar: isGps,

      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(
          key: ValueKey<int>(_parentSubSection),
          child: _buildChildWidget(),
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: navIndex,
        onTap: _onBottomNavTap,
        items: const [
          CustomNavItem(
            icon: Icons.home_rounded,
            label: 'Accueil',
            colorTheme: KidsIconTheme.purple,
          ),
          CustomNavItem(
            icon: Icons.table_chart_rounded,
            label: 'Agenda',
            colorTheme: KidsIconTheme.orange,
          ),
          CustomNavItem(
            icon: Icons.chat_bubble_rounded,
            label: 'Messages',
            colorTheme: KidsIconTheme.pink,
          ),
          CustomNavItem(
            icon: Icons.menu_book_rounded,
            label: 'Cours',
            colorTheme: KidsIconTheme.blue,
          ),
          CustomNavItem(
            icon: Icons.person_rounded,
            label: 'Profil',
            colorTheme: KidsIconTheme.green,
          ),
        ],
      ),
    );
  }
}
