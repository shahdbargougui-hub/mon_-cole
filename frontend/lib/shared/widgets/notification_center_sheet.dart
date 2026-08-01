import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../shared/widgets/custom_card.dart';

/// Item de notification dans le centre de notifications.
class NotificationItem {
  final String id;
  final String title;
  final String body;
  final String time;
  final IconData icon;
  final Color color;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
    required this.color,
    this.isRead = false,
  });
}

/// Composant E3 : Centre de Notifications (Feuille modale / Notification Center Drawer).
/// Liste chronologique des notifications reçues avec indicateur non lu et glissement pour archiver.
class NotificationCenterSheet extends StatefulWidget {
  const NotificationCenterSheet({super.key});

  /// Méthode statique pour ouvrir facilement le centre de notifications
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const NotificationCenterSheet(),
    );
  }

  @override
  State<NotificationCenterSheet> createState() => _NotificationCenterSheetState();
}

class _NotificationCenterSheetState extends State<NotificationCenterSheet> {
  final List<NotificationItem> _notifications = [
    NotificationItem(
      id: '1',
      title: 'Conseil de Classe du 1er Trimestre 📢',
      body: 'La réunion aura lieu ce vendredi à 14:00 en salle des professeurs.',
      time: 'Il y a 10 min',
      icon: Icons.campaign_rounded,
      color: AppColors.statusWarning,
      isRead: false,
    ),
    NotificationItem(
      id: '2',
      title: 'Nouvelle Note Publiée 📊',
      body: 'La note de Mathématiques de Youssef a été saisie : 16.5/20.',
      time: 'Hier à 16:30',
      icon: Icons.grade_rounded,
      color: AppColors.brandPrimary,
      isRead: false,
    ),
    NotificationItem(
      id: '3',
      title: 'Suivi GPS Bus #04 🚌',
      body: 'Le bus est entré dans le périmètre de sécurité de 200m.',
      time: 'Ce matin à 07:54',
      icon: Icons.directions_bus_rounded,
      color: AppColors.statusSuccess,
      isRead: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Icon(Icons.notifications_active_rounded, color: AppColors.brandPrimaryDark, size: 28),
                const SizedBox(width: 12),
                Text('Centre de Notifications', style: AppTextStyles.h2),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final item = _notifications[index];
                return Dismissible(
                  key: Key(item.id),
                  onDismissed: (direction) {
                    setState(() => _notifications.removeAt(index));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Notification archivée.')),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CustomCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: item.color.withOpacity(0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(item.icon, color: item.color, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.title,
                                        style: AppTextStyles.bodyMedium.copyWith(
                                          fontWeight: item.isRead ? FontWeight.normal : FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    if (!item.isRead)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppColors.brandPrimary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(item.body, style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
                                const SizedBox(height: 6),
                                Text(item.time, style: AppTextStyles.caption.copyWith(fontSize: 10, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
