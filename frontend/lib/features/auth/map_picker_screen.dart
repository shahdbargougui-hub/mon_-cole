import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/primary_button.dart';

/// 🇹🇳 Limites géographiques strictes de la Tunisie.
final LatLngBounds _kTunisiaBounds = LatLngBounds(
  const LatLng(30.2000, 7.5000), // Sud-Ouest
  const LatLng(37.5000, 11.6000), // Nord-Est
);

/// Écran A8 : MapPickerScreen (Espace Parent uniquement).
/// Interface de carte interactive permettant de définir la géolocalisation du domicile en Tunisie.
class MapPickerScreen extends StatefulWidget {
  /// Callback appelé lors de la confirmation de l'adresse choisie en Tunisie.
  final Function(String address) onAddressConfirmed;

  /// Callback de retour vers l'écran précédent.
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
  /// Contrôleur de la carte.
  final MapController _mapController = MapController();

  /// Adresse sélectionnée sous forme de texte.
  String _selectedAddress = "12 Rue des Oliviers, Tunis, Tunisie 🇹🇳";

  /// Coordonnée centrale sélectionnée (Tunis, Tunisie).
  LatLng _selectedPosition = const LatLng(36.8189, 10.1815);

  /// Contrôleur du champ de recherche d'adresse.
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  /// Clampe une coordonnée GPS aux limites géographiques de la Tunisie.
  ///
  /// [coord] Coordonnée à vérifier.
  /// Retourne un objet [LatLng] garanti à l'intérieur de la Tunisie.
  LatLng _limiterEnTunisie(LatLng coord) {
    double lat = coord.latitude;
    double lng = coord.longitude;

    if (lat < 30.2000) lat = 30.2000;
    if (lat > 37.5000) lat = 37.5000;
    if (lng < 7.5000) lng = 7.5000;
    if (lng > 11.6000) lng = 11.6000;

    return LatLng(lat, lng);
  }

  /// Met à jour la position centrale choisie par le parent sur la carte.
  ///
  /// [camera] Paramètres de la caméra de la carte.
  /// [hasGesture] Indique si le mouvement provient d'un geste utilisateur.
  void _surChangementPosition(MapCamera camera, bool hasGesture) {
    if (hasGesture) {
      final securise = _limiterEnTunisie(camera.center);
      setState(() {
        _selectedPosition = securise;
        _selectedAddress =
            "Position (${securise.latitude.toStringAsFixed(4)}, ${securise.longitude.toStringAsFixed(4)}), Tunisie 🇹🇳";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// Carte interactive limitée à la Tunisie
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedPosition,
              initialZoom: 14.0,
              minZoom: 6.5,
              maxZoom: 18.0,
              cameraConstraint: CameraConstraint.contain(
                bounds: _kTunisiaBounds, // Restricteur strict Tunisie
              ),
              onPositionChanged: _surChangementPosition,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.mon_ecole.app',
              ),
            ],
          ),

          /// Marqueur central fixe indiquant le point sélectionné du domicile
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.brandPrimaryDark,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [AppColors.cardShadow],
                  ),
                  child: Text(
                    'Domicile (Tunisie 🇹🇳)',
                    style: AppTextStyles.captionOf(context).copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Icon(
                  Icons.location_on_rounded,
                  size: 48,
                  color: AppColors.brandPrimary,
                ),
                const SizedBox(height: 24),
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
                    boxShadow: [AppColors.cardShadow],
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: AppColors.brandPrimaryDark),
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
                      boxShadow: const [AppColors.cardShadow],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search_rounded,
                            color: AppColors.textSecondary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            decoration: const InputDecoration(
                              hintText: 'Rechercher une adresse en Tunisie...',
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
                      const Icon(Icons.place_rounded,
                          color: AppColors.brandPrimary, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Adresse sélectionnée (Tunisie)',
                                style: AppTextStyles.captionOf(context)),
                            Text(
                              _selectedAddress,
                              style: AppTextStyles.bodyMediumOf(context)
                                  .copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: 'Confirmer l\'adresse',
                    onPressed: () =>
                        widget.onAddressConfirmed(_selectedAddress),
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
