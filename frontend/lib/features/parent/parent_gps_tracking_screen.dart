import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';
import '../../shared/widgets/status_badge.dart';

/// Écran D6 : Suivi GPS Bus & Géofencing (Suivi GPS / Carte 200m).
/// Suivi en temps réel de la géolocalisation du bus scolaire et de l'enfant avec périmètre de sécurité 200m.
class ParentGpsTrackingScreen extends StatelessWidget {
  final VoidCallback? onBack;

  const ParentGpsTrackingScreen({super.key, this.onBack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// Carte GPS simulée (Canvas Custom Painter)
          Container(
            color: const Color(0xFFE5E9F0),
            child: CustomPaint(
              size: Size.infinite,
              painter: _GpsMapPainter(),
            ),
          ),

          /// En-tête supérieur
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            right: 16,
            child: Row(
              children: [
                if (onBack != null)
                  Container(
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.brandPrimaryDark),
                      onPressed: onBack,
                    ),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [AppColors.cardShadow],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.directions_bus_rounded, color: AppColors.statusSuccess),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Bus Scolaire #04 — Youssef', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                            Text('Arrivée estimée à l\'école : 07:55', style: AppTextStyles.caption.copyWith(color: AppColors.statusSuccess)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          /// Panneau d'historique des déplacements inférieur
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -4))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Historique des Entrées / Sorties 📍', style: AppTextStyles.h3),
                      const StatusBadge(label: 'Zone 200m Active', type: StatusBadgeType.success),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CustomCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(Icons.login_rounded, color: AppColors.statusSuccess),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Entrée dans le périmètre scolaire', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                              Text('Aujourd\'hui à 07:54 (Distance : 40m de l\'entrée)', style: AppTextStyles.caption),
                            ],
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
    );
  }
}

/// Peintre personnalisé dessinant la carte, les routes et le cercle de sécurité 200m
class _GpsMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.45);

    // Rues simulées
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(0, size.height * 0.45), Offset(size.width, size.height * 0.45), roadPaint);

    // Périmètre de sécurité Géofence (Rayon 200m vert transparent)
    final fencePaint = Paint()
      ..color = AppColors.statusSuccess.withOpacity(0.18)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 120, fencePaint);

    final fenceBorder = Paint()
      ..color = AppColors.statusSuccess
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, 120, fenceBorder);

    // Marqueur École au centre
    final schoolPaint = Paint()..color = AppColors.brandPrimary;
    canvas.drawCircle(center, 14, schoolPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
