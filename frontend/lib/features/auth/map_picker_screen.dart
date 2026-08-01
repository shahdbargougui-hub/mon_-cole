import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';

/// Écran A8 : MapPickerScreen (Espace Parent uniquement).
/// Interface de carte interactive permettant de définir la géolocalisation du domicile du parent.
class MapPickerScreen extends StatefulWidget {
  /// Callback appelé lors de la confirmation de l'adresse choisie
  final Function(String address) onAddressConfirmed;

  /// Callback retour
  final VoidCallback onBack;

  /// Crée une instance de [MapPickerScreen].
  const MapPickerScreen({
    super.key,
    required this.onAddressConfirmed,
    required this.onBack,
  });

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  String _selectedAddress = "12 Rue des Oliviers, Tunis, Tunisie";
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// Carte interactive simulée (Fond carte stylisée)
          Container(
            color: const Color(0xFFE8ECEF),
            child: CustomPaint(
              size: Size.infinite,
              painter: _MapGridPainter(),
            ),
          ),

          /// Repère de l'école (Pin vert fixe)
          Positioned(
            top: 240,
            left: 120,
            child: Column(
              children: [
                Icon(Icons.school_rounded, color: AppColors.statusSuccess, size: 36),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                  child: Text('École Mon École', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),

          /// Marqueur central glissant (Draggable Pin)
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.brandPrimaryDark,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Votre domicile',
                    style: AppTextStyles.caption.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const Icon(
                  Icons.location_on_rounded,
                  size: 48,
                  color: AppColors.brandPrimary,
                ),
                const SizedBox(height: 24), // Offset pour que la pointe pointe le centre exact
              ],
            ),
          ),

          /// Barre de recherche supérieure avec bouton retour
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            right: 16,
            child: Row(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.brandPrimaryDark),
                    onPressed: widget.onBack,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [AppColors.cardShadow],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            decoration: const InputDecoration(
                              hintText: 'Rechercher une adresse...',
                              border: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              enabledBorder: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          /// Panneau inférieur de confirmation d'adresse
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 20,
                    offset: Offset(0, -4),
                  )
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.place_rounded, color: AppColors.brandPrimary, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Adresse sélectionnée', style: AppTextStyles.caption),
                            Text(
                              _selectedAddress,
                              style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: 'Confirmer l\'adresse',
                    onPressed: () => widget.onAddressConfirmed(_selectedAddress),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Peintre personnalisé pour simuler le quadrillage d'une carte de géolocalisation
class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD0D7DE)
      ..strokeWidth = 1.5;

    // Rues fictives principales
    canvas.drawLine(Offset(0, size.height * 0.4), Offset(size.width, size.height * 0.45), paint);
    canvas.drawLine(Offset(size.width * 0.3, 0), Offset(size.width * 0.35, size.height), paint);
    canvas.drawLine(Offset(size.width * 0.7, 0), Offset(size.width * 0.65, size.height), paint);

    // Rivière / zone verte fictive
    final greenPaint = Paint()..color = const Color(0xFFD4EDDA);
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.2), 90, greenPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
