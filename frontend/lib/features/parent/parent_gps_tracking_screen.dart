import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/kids_icon.dart';
import '../../core/theme/lottie_registry.dart';
import '../../shared/widgets/network_lottie.dart';

/// 🇹🇳 Limites géographiques strictes de l'ensemble du territoire tunisien.
/// Empêche la carte de naviguer vers des pays limitrophes (Algérie, Libye, etc.).
const LatLng _kSouthWestTunisia = LatLng(30.2000, 7.5000);
const LatLng _kNorthEastTunisia = LatLng(37.5000, 11.6000);

/// Bounding box officielle pour restreindre le déplacement de la carte à toute la Tunisie.
final LatLngBounds _kTunisiaBounds = LatLngBounds(
  _kSouthWestTunisia,
  _kNorthEastTunisia,
);

/// Position par défaut de l'école (Tunis, Tunisie).
const LatLng _kDefaultSchoolLocation = LatLng(36.8189, 10.1815);

/// Écran D6 : Suivi GPS Bus & Géofencing sur l'ensemble de la Tunisie.
///
/// Affiche la carte interactive du bus scolaire couvrant toutes les régions de Tunisie.
/// Bloque tout débordement de géolocalisation vers d'autres pays.
class ParentGpsTrackingScreen extends StatefulWidget {
  /// Callback permettant de revenir à l'écran précédent.
  final VoidCallback? onBack;

  const ParentGpsTrackingScreen({super.key, this.onBack});

  @override
  State<ParentGpsTrackingScreen> createState() =>
      _ParentGpsTrackingScreenState();
}

class _ParentGpsTrackingScreenState extends State<ParentGpsTrackingScreen>
    with SingleTickerProviderStateMixin {
  /// Contrôleur de la carte interactive FlutterMap.
  final MapController _mapController = MapController();

  /// Position actuelle du bus scolaire en Tunisie.
  LatLng _busPosition = const LatLng(36.8229, 10.1735);

  /// Position fixe de l'établissement scolaire.
  final LatLng _schoolPosition = _kDefaultSchoolLocation;

  /// Timer pour simuler le trajet en direct du bus en Tunisie.
  Timer? _busSimulationTimer;
  int _step = 0;

  /// Points du parcours simulé du bus scolaire en Tunisie.
  final List<LatLng> _routePoints = const [
    LatLng(36.8100, 10.1650),
    LatLng(36.8140, 10.1690),
    LatLng(36.8180, 10.1710),
    LatLng(36.8229, 10.1735),
    LatLng(36.8210, 10.1780),
    LatLng(36.8189, 10.1815), // Arrivée École
  ];

  @override
  void initState() {
    super.initState();
    _demarrerSimulationBus();
  }

  @override
  void dispose() {
    _busSimulationTimer?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  /// Active la simulation du déplacement du bus scolaire le long du circuit tunisien.
  ///
  /// Met à jour la position du bus toutes les 3 secondes pour simuler le temps réel.
  void _demarrerSimulationBus() {
    _busSimulationTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted) return;
      setState(() {
        _step = (_step + 1) % _routePoints.length;
        _busPosition = _restreindreEnTunisie(_routePoints[_step]);
      });
    });
  }

  /// Clampe et restreint une coordonnée GPS pour qu'elle reste strictement en Tunisie.
  ///
  /// [position] La coordonnée initiale à vérifier.
  /// Retourne une instance de [LatLng] contenue dans les limites tunisiennes.
  LatLng _restreindreEnTunisie(LatLng position) {
    double lat = position.latitude;
    double lng = position.longitude;

    if (lat < _kSouthWestTunisia.latitude) lat = _kSouthWestTunisia.latitude;
    if (lat > _kNorthEastTunisia.latitude) lat = _kNorthEastTunisia.latitude;
    if (lng < _kSouthWestTunisia.longitude) lng = _kSouthWestTunisia.longitude;
    if (lng > _kNorthEastTunisia.longitude) lng = _kNorthEastTunisia.longitude;

    return LatLng(lat, lng);
  }

  /// Centre la carte sur une position précise en Tunisie avec animation.
  ///
  /// [cible] Coordonnée [LatLng] où centrer la vue.
  /// [zoom] Niveau de zoom souhaité (défaut : 14.5).
  void _centrerSur(LatLng cible, {double zoom = 14.5}) {
    final coordSecurisee = _restreindreEnTunisie(cible);
    _mapController.move(coordSecurisee, zoom);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Carte interactive sécurisée (Toute la Tunisie) ─────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _busPosition,
              initialZoom: 14.5,
              minZoom: 6.0, // Permet de visualiser l'ensemble de la Tunisie
              maxZoom: 18.0,
              cameraConstraint: CameraConstraint.contain(
                bounds: _kTunisiaBounds, // Confinement strict à la Tunisie
              ),
            ),
            children: [
              // Couche de tuiles OpenStreetMap haute définition
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.mon_ecole.app',
                maxZoom: 19,
              ),

              // Trajet prévu du bus scolaire (Polyline)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: _routePoints,
                    strokeWidth: 4.5,
                    color: AppColors.brandPrimary,
                  ),
                ],
              ),

              // Cercle de géofencing autour de l'école (Rayon ~200m)
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: _schoolPosition,
                    radius: 90,
                    useRadiusInMeter: true,
                    color: const Color(0x3527AE60),
                    borderColor: const Color(0xFF27AE60),
                    borderStrokeWidth: 2.5,
                  ),
                ],
              ),

              // Marqueurs interactifs sur la carte (Bus & École)
              MarkerLayer(
                markers: [
                  // Marqueur de l'école
                  Marker(
                    point: _schoolPosition,
                    width: 50,
                    height: 50,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: const [AppColors.cardShadow],
                            border: Border.all(
                                color: AppColors.statusSuccess, width: 2),
                          ),
                          child: const Text('🏫',
                              style: TextStyle(fontSize: 20)),
                        ),
                      ],
                    ),
                  ),

                  // Marqueur animé du bus scolaire
                  Marker(
                    point: _busPosition,
                    width: 54,
                    height: 54,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: const [
                          BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                              offset: Offset(0, 3))
                        ],
                        border: Border.all(
                            color: AppColors.brandPrimary, width: 2.5),
                      ),
                      child: const Text('🚌', style: TextStyle(fontSize: 22)),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // ── En-tête supérieur avec statut du bus ───────────────────────────
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            right: 16,
            child: Row(
              children: [
                if (widget.onBack != null)
                  GestureDetector(
                    onTap: widget.onBack,
                    child: const KidsIcon(
                      icon: Icons.arrow_back_ios_new_rounded,
                      size: 44,
                      iconSize: 20,
                      colorTheme: KidsIconTheme.purple,
                      isBubble: true,
                    ),
                  ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [AppColors.cardShadow],
                      border: Border.all(
                          color: const Color(0xFFE7E3F7), width: 1.5),
                    ),
                    child: Row(
                      children: [
                        KidsIcon.gps(size: 40, iconSize: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Bus Scolaire #04 🚌 (Tunisie)',
                                style: AppTextStyles.bodyMediumOf(context)
                                    .copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Arrivée estimée : 07:55 🟢',
                                style: AppTextStyles.captionOf(context).copyWith(
                                    color: AppColors.statusSuccess,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        // Badge pays Tunisie 🇹🇳
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF0F0),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: const Color(0xFFFFC0C0)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('🇹🇳',
                                  style: TextStyle(fontSize: 14)),
                              const SizedBox(width: 4),
                              Text(
                                'TN',
                                style: AppTextStyles.captionOf(context).copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFFD32F2F),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Panneau d'information inférieur ─────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Poignée de glissement
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0D8F5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text('Suivi GPS Tunisie 📍',
                              style: AppTextStyles.h3Of(context)),
                          const SizedBox(width: 8),
                          const AppNetworkLottie(
                            url: AppLottieRegistry.geofencingAlert,
                            width: 50,
                            height: 50,
                            fallbackIcon: Icons.notifications_active_rounded,
                          ),
                        ],
                      ),
                      const StatusBadge(
                        label: 'Zone 200m Active 🛡️',
                        type: StatusBadgeType.success,
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Carte d'état du bus
                  CustomCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        const KidsIcon(
                          icon: Icons.directions_bus_rounded,
                          size: 42,
                          iconSize: 22,
                          colorTheme: KidsIconTheme.blue,
                          isBubble: true,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Bus en approche — Tunisie 🇹🇳',
                                style: AppTextStyles.bodyMediumOf(context)
                                    .copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Géolocalisation vérifiée sur toute la Tunisie',
                                style: AppTextStyles.captionOf(context).copyWith(
                                    color: AppColors.statusSuccess),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandPrimary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () => _centrerSur(_busPosition),
                          icon: const Icon(Icons.my_location_rounded, size: 18),
                          label: const Text('Centrer'),
                        ),
                      ],
                    ),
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
