import 'package:flutter/material.dart';
import '../../shared/widgets/custom_bottom_nav.dart';
import '../../shared/widgets/kids_icon.dart';
import '../../shared/widgets/mon_ecole_app_bar.dart';
import '../../shared/widgets/chatbot_bubble.dart';
import '../chatbot/chatbot_screen.dart';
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

/// Retourne le titre officiel affiché dans l'AppBar unifiée selon l'index de section active.
/// 
/// @param section L'index de la section sélectionnée.
/// @return String Le titre de la page accompagné d'un émoji explicatif.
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
    case 11: return 'Assistant Chatbot IA 🤖';
    default: return 'Mon École 🏫';
  }
}

/// Conteneur principal Shell pour l'espace Parent.
/// Gère la barre de navigation inférieure et l'accès rapide aux fonctionalités principales.
class ParentMainShell extends StatefulWidget {
  /// Index de la section initiale affichée (0 par défaut pour l'accueil).
  final int initialSection;

  /// Callback lors de la déconnexion de l'utilisateur.
  final VoidCallback? onLogout;

  /// Crée un conteneur principal ParentMainShell.
  const ParentMainShell({
    super.key,
    this.initialSection = 0,
    this.onLogout,
  });

  @override
  State<ParentMainShell> createState() => _ParentMainShellState();
}

/// État du conteneur Shell de l'espace Parent.
class _ParentMainShellState extends State<ParentMainShell> {
  /// Index de la sous-section parent courante.
  late int _parentSubSection;

  @override
  void initState() {
    super.initState();
    _parentSubSection = widget.initialSection;
  }

  /// Change la section active de l'espace parent.
  /// 
  /// @param section L'index de la section cible.
  /// @return void
  /// @sideEffects Déclenche la reconstruction du composant avec le nouvel écran.
  void _navigateToSection(int section) {
    setState(() => _parentSubSection = section);
  }

  /// Indique si la flèche de retour doit figurer dans l'AppBar.
  /// 
  /// @return bool True si l'utilisateur est dans une sous-section (autre que l'accueil).
  bool get _canGoBack => _parentSubSection != 0;

  /// Convertit un index de section interne en index d'onglet de navigation bas.
  /// 
  /// @param section L'index de la section interne.
  /// @return int L'index de l'onglet actif.
  int _getNavIndex(int section) {
    switch (section) {
      case 0:  return 0; // Accueil
      case 2:
      case 8:  return 1; // Agenda
      case 11: return 2; // Chatbot IA
      case 7:  return 3; // Messages
      case 4:  return 4; // Cours
      case 9:  return 5; // Profil
      default: return 0;
    }
  }

  /// Réagit au clic sur un onglet de la barre de navigation inférieure.
  /// 
  /// @param navIndex L'index de l'onglet cliqué.
  /// @return void
  void _onBottomNavTap(int navIndex) {
    switch (navIndex) {
      case 0: _navigateToSection(0); break;
      case 1: _navigateToSection(2); break;
      case 2: _navigateToSection(11); break;
      case 3: _navigateToSection(7); break;
      case 4: _navigateToSection(4); break;
      case 5: _navigateToSection(9); break;
    }
  }

  /// Instancie et retourne le widget d'écran pour la section active.
  /// 
  /// @return Widget Le composant d'écran interne.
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
          onNavigateToChatbot: () => _navigateToSection(11),
          onNavigateToInscription: () => _navigateToSection(10),
        );
      case 10:
        return ParentInscriptionScreen(
          onBack: () => _navigateToSection(0),
        );
      case 11:
        return ChatbotScreen(
          onBack: () => _navigateToSection(0),
        );
      case 0:
      default:
        return ParentHomeScreen(
          onNavigate: (section) => _navigateToSection(section),
        );
    }
  }

  /// Construit la structure globale de l'espace parent.
  /// 
  /// @param context Le contexte de construction Flutter.
  /// @return Widget La structure Scaffold complète.
  @override
  Widget build(BuildContext context) {
    final navIndex = _getNavIndex(_parentSubSection);
    final bool isGps = _parentSubSection == 5;
    final bool isChatbot = _parentSubSection == 11;

    return Scaffold(
      appBar: (isGps || isChatbot)
          ? null
          : MonEcoleAppBar(
              title: _titleForSection(_parentSubSection),
              onBack: _canGoBack ? () => _navigateToSection(0) : null,
            ),
      extendBodyBehindAppBar: isGps,

      body: Stack(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: KeyedSubtree(
              key: ValueKey<int>(_parentSubSection),
              child: _buildChildWidget(),
            ),
          ),

          // Bulle flottante style Messenger au premier plan absolu
          if (!isChatbot)
            ChatbotBubble(
              onTap: () => _navigateToSection(11),
            ),
        ],
      ),

      bottomNavigationBar: CustomBottomNav(
        currentIndex: navIndex,
        onTap: _onBottomNavTap,
        items: const [
          CustomNavItem(
            icon: Icons.home_rounded,
            svgAsset: 'assets/icons/home.svg',
            label: 'Accueil',
            colorTheme: KidsIconTheme.purple,
          ),
          CustomNavItem(
            icon: Icons.table_chart_rounded,
            svgAsset: 'assets/icons/calendar.svg',
            label: 'Agenda',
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
            icon: Icons.menu_book_rounded,
            svgAsset: 'assets/icons/book.svg',
            label: 'Cours',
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
    );
  }
}
