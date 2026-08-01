import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/child_avatar_switcher.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/custom_bottom_nav.dart';
import '../../shared/widgets/chatbot_bubble.dart';

/// Écran D1 : Accueil Parent (ParentHomeScreen).
/// Tableau de bord principal parent avec niveau/progression, sélecteur d'enfant, actions rapides et navigation.
class ParentHomeScreen extends StatefulWidget {
  final Function(int index) onNavigate;

  const ParentHomeScreen({super.key, required this.onNavigate});

  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends State<ParentHomeScreen> {
  int _selectedChildIndex = 0;
  int _currentNavIndex = 0;

  final List<ChildAvatarItem> _children = const [
    ChildAvatarItem(id: '1', name: 'Youssef', classe: '5ème A', avatarUrl: ''),
    ChildAvatarItem(id: '2', name: 'Amina', classe: '3ème B', avatarUrl: ''),
  ];

  @override
  Widget build(BuildContext context) {
    final selectedChild = _children[_selectedChildIndex];

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.backgroundGradient,
            ),
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 100),
                children: [
                  const SizedBox(height: 16),

                  /// En-tête profil parent & notification
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.brandPrimary.withOpacity(0.15),
                          child: const Icon(Icons.family_restroom_rounded, color: AppColors.brandPrimary, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Espace Parent 👨‍👩‍👧', style: AppTextStyles.caption),
                              Text('Famille Ben Ammar', style: AppTextStyles.h2.copyWith(color: AppColors.brandPrimaryDark)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.notifications_active_rounded, color: AppColors.brandPrimaryDark),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  /// Carrousel de sélection d'enfant (Child Switcher)
                  ChildAvatarSwitcher(
                    children: _children,
                    selectedIndex: _selectedChildIndex,
                    onChildSelected: (index) {
                      setState(() => _selectedChildIndex = index);
                    },
                  ),
                  const SizedBox(height: 12),

                  /// Carte de progression et moyenne
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: CustomCard(
                      accentColor: AppColors.brandPrimary,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(selectedChild.name, style: AppTextStyles.h2),
                                  Text('Classe : ${selectedChild.classe}', style: AppTextStyles.caption),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.brandPrimary.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text('Moyenne : 16.5/20', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.brandPrimary, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Icon(Icons.check_circle_rounded, color: AppColors.statusSuccess, size: 20),
                              const SizedBox(width: 6),
                              Text('Présent aujourd\'hui à 07:55', style: AppTextStyles.caption.copyWith(color: AppColors.statusSuccess)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  /// Grille d'actions rapides
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text('Navigation & Modules 🚀', style: AppTextStyles.h2.copyWith(color: AppColors.brandPrimaryDark)),
                  ),
                  const SizedBox(height: 14),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 1.3,
                      children: [
                        _buildGridCard(
                          icon: Icons.table_chart_rounded,
                          title: 'Emploi du Temps',
                          color: AppColors.roleTeacher,
                          onTap: () => widget.onNavigate(1),
                        ),
                        _buildGridCard(
                          icon: Icons.grade_rounded,
                          title: 'Bulletin & Notes',
                          color: AppColors.brandPrimary,
                          onTap: () => widget.onNavigate(2),
                        ),
                        _buildGridCard(
                          icon: Icons.menu_book_rounded,
                          title: 'Bibliothèque Cours',
                          color: AppColors.statusWarning,
                          onTap: () => widget.onNavigate(3),
                        ),
                        _buildGridCard(
                          icon: Icons.pin_drop_rounded,
                          title: 'Suivi GPS Bus',
                          color: AppColors.statusSuccess,
                          onTap: () => widget.onNavigate(4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// Chatbot floating bubble
          const Positioned(
            bottom: 90,
            right: 20,
            child: ChatbotBubble(),
          ),

          /// Floating Bottom Navigation Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CustomBottomNav(
              currentIndex: _currentNavIndex,
              onTap: (index) {
                setState(() => _currentNavIndex = index);
                widget.onNavigate(index + 1);
              },
              onFabTap: () => widget.onNavigate(5), // Discussion avec profs
              fabLabel: 'Chat',
              fabIcon: Icons.chat_bubble_rounded,
              items: const [
                CustomNavItem(icon: Icons.home_rounded, label: 'Accueil'),
                CustomNavItem(icon: Icons.calendar_month_rounded, label: 'Agenda'),
                CustomNavItem(icon: Icons.school_rounded, label: 'Cours'),
                CustomNavItem(icon: Icons.person_rounded, label: 'Profil'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [AppColors.cardShadow],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const Spacer(),
            Text(title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
