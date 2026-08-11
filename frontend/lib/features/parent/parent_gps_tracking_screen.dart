import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/kids_icon.dart';

/// Clé publique Mapbox — configurable via variable d'environnement ou valeur par défaut.
const _kMapboxToken = String.fromEnvironment(
  'MAPBOX_TOKEN',
  defaultValue: 'YOUR_MAPBOX_ACCESS_TOKEN',
);

/// Position de l'école (coordonnées demo).
const _kSchoolLng = 10.1815;
const _kSchoolLat = 36.8189;

/// Écran D6 : Suivi GPS Bus & Géofencing — carte Mapbox intégrée.
class ParentGpsTrackingScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const ParentGpsTrackingScreen({super.key, this.onBack});

  @override
  State<ParentGpsTrackingScreen> createState() =>
      _ParentGpsTrackingScreenState();
}

class _ParentGpsTrackingScreenState extends State<ParentGpsTrackingScreen> {
  MapboxMap? _mapboxMap;

  // Simulated bus position (slightly west of school)
  final Position _busPosition = Position(_kSchoolLng - 0.008, _kSchoolLat + 0.004);
  final Position _schoolPosition = Position(_kSchoolLng, _kSchoolLat);

  @override
  void initState() {
    super.initState();
    MapboxOptions.setAccessToken(_kMapboxToken);
  }

  Future<void> _onMapCreated(MapboxMap mapboxMap) async {
    _mapboxMap = mapboxMap;
    await _addBusMarker(mapboxMap);
    await _addSchoolMarker(mapboxMap);
    await _addGeofenceCircle(mapboxMap);
  }

  Future<void> _addBusMarker(MapboxMap map) async {
    final annotationManager =
        await map.annotations.createPointAnnotationManager();
    await annotationManager.create(PointAnnotationOptions(
      geometry: Point(coordinates: _busPosition),
      textField: '🚌',
      textSize: 28,
      textOffset: [0, 0],
    ));
  }

  Future<void> _addSchoolMarker(MapboxMap map) async {
    final annotationManager =
        await map.annotations.createPointAnnotationManager();
    await annotationManager.create(PointAnnotationOptions(
      geometry: Point(coordinates: _schoolPosition),
      textField: '🏫',
      textSize: 28,
    ));
  }

  Future<void> _addGeofenceCircle(MapboxMap map) async {
    // Draw geofence circle using a fill layer around school
    await map.style.addSource(GeoJsonSource(
      id: 'geofence-source',
      data: '{"type":"Feature","geometry":{"type":"Point","coordinates":[${_schoolPosition.lng},${_schoolPosition.lat}]},"properties":{}}',
    ));

    await map.style.addLayer(CircleLayer(
      id: 'geofence-layer',
      sourceId: 'geofence-source',
      circleRadius: 80,
      circleColor: const Color(0x3027AE60).value,
      circleStrokeWidth: 2.5,
      circleStrokeColor: const Color(0xFF27AE60).value,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Mapbox Map fills the screen ───────────────────────────
          MapWidget(
            key: const ValueKey('gps-mapbox'),
            onMapCreated: _onMapCreated,
            cameraOptions: CameraOptions(
              center: Point(
                coordinates: Position(
                  (_busPosition.lng + _schoolPosition.lng) / 2,
                  (_busPosition.lat + _schoolPosition.lat) / 2,
                ),
              ),
              zoom: 14.5,
            ),
          ),

          // ── Top header bar ────────────────────────────────────────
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
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [AppColors.cardShadow],
                      border:
                          Border.all(color: const Color(0xFFE7E3F7), width: 1.5),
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
                              Text('Bus Scolaire #04 🚌',
                                  style: AppTextStyles.bodyMedium
                                      .copyWith(fontWeight: FontWeight.bold)),
                              Text('Arrivée estimée : 07:55 🟢',
                                  style: AppTextStyles.caption.copyWith(
                                      color: AppColors.statusSuccess,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        // Live pulse indicator
                        _LivePulse(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Bottom info panel ─────────────────────────────────────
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
                      offset: Offset(0, -4))
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag handle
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
                      Text('Historique GPS 📍', style: AppTextStyles.h3),
                      const StatusBadge(
                          label: 'Zone 200m Active 🛡️',
                          type: StatusBadgeType.success),
                    ],
                  ),
                 

                  // Bus location row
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
                                'Bus en approche — 800m',
                                style: AppTextStyles.bodyMedium
                                    .copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Dernière mise à jour il y a 30 sec',
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            await _mapboxMap?.flyTo(
                              CameraOptions(
                                center: Point(coordinates: _busPosition),
                                zoom: 16,
                              ),
                              MapAnimationOptions(duration: 1200),
                            );
                          },
                          child: const Text('Centrer'),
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

/// Animated red dot indicating live GPS signal.
class _LivePulse extends StatefulWidget {
  @override
  State<_LivePulse> createState() => _LivePulseState();
}

class _LivePulseState extends State<_LivePulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.8, end: 1.3).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          color: AppColors.statusSuccess,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
