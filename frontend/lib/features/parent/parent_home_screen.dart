import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/child_avatar_switcher.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/kids_icon.dart';
import '../../core/theme/lottie_registry.dart';
import '../../shared/widgets/network_lottie.dart';

/// Écran D1 : Accueil Parent — contenu uniquement, sans Scaffold ni nav.
/// Le ParentMainShell fournit le Scaffold et la bottom nav globale.
class ParentHomeScreen extends StatefulWidget {
  final Function(int index) onNavigate;

  const ParentHomeScreen({super.key, required this.onNavigate});

  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends State<ParentHomeScreen> {
  int _selectedChildIndex = 0;

  final List<ChildAvatarItem> _children = const [
    ChildAvatarItem(id: '1', name: 'Youssef', classe: '5ème A', avatarUrl: ''),
    //ChildAvatarItem(id: '2', name: 'Amina', classe: '3ème B', avatarUrl: ''),
  ];

  @override
  Widget build(BuildContext context) {
    final selectedChild = _children[_selectedChildIndex];

    return Container(
      decoration: BoxDecoration(gradient: AppColors.getBackgroundGradient(context)),
      child: SafeArea(
        child: ListView(
          // bottom padding leaves room for the shell's bottom nav bar
          padding: const EdgeInsets.only(bottom: 20),
          children: [
            const SizedBox(height: 12),

            // ── En-tête profil parent ─────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const KidsIcon(
                    icon: Icons.family_restroom_rounded,
                    size: 52,
                    iconSize: 28,
                    colorTheme: KidsIconTheme.purple,
                    isBubble: true,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Espace Famille 👨‍👩‍👧✨',
                            style: AppTextStyles.caption
                                .copyWith(fontWeight: FontWeight.bold)),
                        Text('Famille Ben Ammar',
                            style: AppTextStyles.h2
                                .copyWith(color: AppColors.brandPrimaryDark)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Bannière Lottie hero ──────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8E44AD), Color(0xFFA55AEA)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x408E44AD),
                        blurRadius: 18,
                        offset: Offset(0, 6)),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text('École Primaire 🎈',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 8),
                          Text('Bienvenue à l\'école !',
                              style: AppTextStyles.h2.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('Découvre toutes tes activités du jour 🚀',
                              style: AppTextStyles.caption.copyWith(
                                  color: Colors.white.withOpacity(0.9))),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 100,
                      height: 100,
                      child: Image.asset(
                        AppLottieRegistry.familyHeader,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // ── Carrousel enfants ─────────────────────────────────────
            ChildAvatarSwitcher(
              children: _children,
              selectedIndex: _selectedChildIndex,
              onChildSelected: (index) =>
                  setState(() => _selectedChildIndex = index),
            ),
            const SizedBox(height: 12),

            // ── Carte progression avec kids_study.json ────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: CustomCard(
                accentColor: AppColors.brandPrimary,
                child: Row(
                  children: [
                    Expanded(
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
                                  Text('Classe : ${selectedChild.classe}',
                                      style: AppTextStyles.caption),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.brandPrimary.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text('Moyenne : 16.5/20 ⭐',
                                    style: AppTextStyles.caption.copyWith(
                                        color: AppColors.brandPrimary,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const KidsIcon(
                                icon: Icons.check_circle_rounded,
                                size: 24,
                                iconSize: 14,
                                colorTheme: KidsIconTheme.green,
                                isBubble: true,
                              ),
                              const SizedBox(width: 8),
                              Text('Présent aujourd\'hui à 07:55 🟢',
                                  style: AppTextStyles.caption.copyWith(
                                      color: AppColors.statusSuccess,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const AppNetworkLottie(
                      url: AppLottieRegistry.kidsStudy,
                      width: 80,
                      height: 80,
                      fallbackIcon: Icons.auto_stories_rounded,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Carte Récompenses & Réussite avec happy_kids.json ────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF9E6),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFFFEAA7), width: 1.5),
                ),
                child: Row(
                  children: [
                    AppNetworkLottie(
                      url: AppLottieRegistry.happyKids,
                      width: 70,
                      height: 70,
                      fallbackIcon: Icons.emoji_events_rounded,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Félicitations ! 🎉',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFD63031),
                                  fontSize: 14)),
                          SizedBox(height: 2),
                          Text('Badge assiduité et comportement brillant débloqué ce mois-ci !',
                              style: TextStyle(
                                  fontSize: 12, color: Color(0xFF636E72))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── Grille d'actions rapides ──────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('Navigation & Modules 🚀',
                  style: AppTextStyles.h2
                      .copyWith(color: AppColors.brandPrimaryDark)),
            ),
            const SizedBox(height: 14),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.count(
                // FIXED: shrinkWrap + NeverScrollableScrollPhysics inside
                // a ListView. No Spacer() used here — fixed height cards.
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.25,
                children: [
                  _buildGridCard(
                    icon: Icons.table_chart_rounded,
                    title: 'Emploi du Temps',
                    theme: KidsIconTheme.orange,
                    onTap: () => widget.onNavigate(2),
                  ),
                  _buildGridCard(
                    icon: Icons.grade_rounded,
                    title: 'Bulletin & Notes',
                    theme: KidsIconTheme.yellow,
                    onTap: () => widget.onNavigate(3),
                  ),
                  _buildGridCard(
                    icon: Icons.menu_book_rounded,
                    title: 'Bibliothèque Cours',
                    theme: KidsIconTheme.blue,
                    onTap: () => widget.onNavigate(4),
                  ),
                  _buildGridCard(
                    icon: Icons.pin_drop_rounded,
                    title: 'Suivi GPS Bus',
                    theme: KidsIconTheme.green,
                    onTap: () => widget.onNavigate(5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridCard({
    required IconData icon,
    required String title,
    required KidsIconTheme theme,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            AppColors.isDark(context)
                ? BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10)
                : AppColors.cardShadow
          ],
          border: Border.all(color: AppColors.getBorder(context), width: 1.2),
        ),
        // FIXED: Use Column without Spacer in a fixed-height container
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            KidsIcon(icon: icon, size: 44, iconSize: 22, colorTheme: theme),
            const SizedBox(height: 10),
            Text(
              title,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: AppColors.brandPrimaryDark,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
