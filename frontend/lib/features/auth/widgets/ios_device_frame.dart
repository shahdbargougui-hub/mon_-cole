import 'package:flutter/material.dart';

/// Rôle : Widget composant la maquette physique d'un iPhone (portrait) avec barre de statut et fond dégradé diffus.
/// Paramètres : 
///   - [child] : Le contenu interne affiché sur l'écran du téléphone.
///   - [showFrame] : Si vrai, affiche la maquette de téléphone complète ; si faux, affiche en plein écran.
///   - [onToggleFrame] : Callback optionnel pour basculer entre mode maquette et plein écran.
/// Retour : Un widget [Widget] structuré avec fond dégradé et cadre iOS haute fidélité.
/// Cas d'erreur / Effets de bord : Aucun. S'adapte à la taille de l'écran parent.
class IosDeviceFrame extends StatelessWidget {
  final Widget child;
  final bool showFrame;
  final VoidCallback? onToggleFrame;

  const IosDeviceFrame({
    super.key,
    required this.child,
    this.showFrame = true,
    this.onToggleFrame,
  });

  @override
  Widget build(BuildContext context) {
    if (!showFrame) {
      return child;
    }

    final screenSize = MediaQuery.of(context).size;
    final frameWidth = screenSize.width > 450 ? 380.0 : screenSize.width * 0.92;
    final frameHeight = screenSize.height > 850 ? 790.0 : screenSize.height * 0.94;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        // Fond dégradé diffus de violet désaturé vers lavande clair
        gradient: LinearGradient(
          colors: [
            Color(0xFFE2DCF8),
            Color(0xFFECE7FA),
            Color(0xFFF6F4FE),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Effet de halo lumineux d'arrière-plan haut droit
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFC9B8F5).withOpacity(0.35),
                    blurRadius: 90,
                  ),
                ],
              ),
            ),
          ),
          // Effet de halo lumineux bas gauche
          Positioned(
            bottom: -50,
            left: -30,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFB899).withOpacity(0.25),
                    blurRadius: 80,
                  ),
                ],
              ),
            ),
          ),

          // Maquette du Téléphone iOS (Cadre central)
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Container(
                width: frameWidth,
                height: frameHeight,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(46),
                  border: Border.all(
                    color: const Color(0xFFE6E2F3),
                    width: 3.5,
                  ),
                  // Ombre Neumorphique douce d'arrière-plan du téléphone
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x3B4A3E7D),
                      blurRadius: 40,
                      spreadRadius: 2,
                      offset: Offset(0, 18),
                    ),
                    BoxShadow(
                      color: Color(0x1F6C5CE7),
                      blurRadius: 15,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(42),
                  child: Column(
                    children: [
                      // ── En-tête Barre de Statut iOS (9:41, Réseau, Wi-Fi, Batterie) ──
                      _buildIosStatusBar(),

                      // ── Contenu principal de l'écran ──
                      Expanded(
                        child: child,
                      ),

                      // ── Barre d'accueil iOS en bas ──
                      _buildIosHomeIndicator(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Rôle : Rendre la barre de statut iOS supérieure avec l'heure 9:41 et les icônes de signal/batterie.
  /// Paramètres : Aucun.
  /// Retour : Un widget [Widget] contenant la barre de statut fixe.
  /// Cas d'erreur / Effets de bord : Aucun.
  Widget _buildIosStatusBar() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      color: Colors.transparent,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Heure 9:41 exacte selon les spécifications
          const Text(
            '9:41',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F1A3A),
              letterSpacing: -0.3,
            ),
          ),

          // Dynamic Island / Encoche centrale
          Container(
            width: 86,
            height: 18,
            decoration: BoxDecoration(
              color: const Color(0xFF100E19),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1D263B),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),

          // Icônes de signal cellulaire, Wi-Fi et batterie
          const Row(
            children: [
              Icon(Icons.signal_cellular_alt_rounded, size: 16, color: Color(0xFF1F1A3A)),
              SizedBox(width: 4),
              Icon(Icons.wifi_rounded, size: 16, color: Color(0xFF1F1A3A)),
              SizedBox(width: 6),
              Icon(Icons.battery_full_rounded, size: 20, color: Color(0xFF1F1A3A)),
            ],
          ),
        ],
      ),
    );
  }

  /// Rôle : Afficher la barre horizontale d'accueil iOS au bas de la maquette.
  /// Paramètres : Aucun.
  /// Retour : Un widget [Widget] décoratif pour l'indicateur d'accueil.
  /// Cas d'erreur / Effets de bord : Aucun.
  Widget _buildIosHomeIndicator() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      color: Colors.transparent,
      child: Center(
        child: Container(
          width: 134,
          height: 5,
          decoration: BoxDecoration(
            color: const Color(0xFF1F1A3A).withOpacity(0.85),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}
