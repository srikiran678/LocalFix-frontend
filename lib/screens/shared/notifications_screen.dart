import 'package:flutter/material.dart';

import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, required this.state});

  final LocalFixState state;

  @override
  Widget build(BuildContext context) {
    final items = state.activeNotifications;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LocalFixHeader(
              title: 'Notifications',
              right: TextButton(
                onPressed: () {
                  if (items.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('No notifications to mark read'),
                      ),
                    );
                    return;
                  }
                  state.markAllNotificationsRead();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('All notifications marked as read'),
                    ),
                  );
                },
                child: const Text(
                  'Mark all read',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.tealPrimary,
                  ),
                ),
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? const Center(
                      child: EmptyState(
                        icon: Icons.notifications_none_rounded,
                        title: 'No notifications yet',
                        body:
                            'Booking updates, technician responses, and verification notices will appear here.',
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        const Text(
                          'RECENT',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                            color: AppColors.slate400,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...items.map(
                    (n) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => state.markNotificationRead(n.id),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: _bgFor(n.tone),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _iconFor(n.tone),
                                    size: 19,
                                    color: _fgFor(n.tone),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        n.title,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.slate900,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        n.body,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          height: 1.45,
                                          color: AppColors.slate500,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        n.timeAgo,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: AppColors.slate400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (!n.isRead)
                                  Container(
                                    margin: const EdgeInsets.only(top: 4),
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.tealPrimary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            LocalFixBottomNav(
              active: AppScreen.notifications,
              isTech: state.isTech,
              onSelect: (s) => state.go(s),
              requestsBadgeCount: state.pendingRequestsCount,
              unreadAlertsCount: state.unreadNotificationCount,
            ),
          ],
        ),
      ),
    );
  }

  Color _bgFor(BadgeTone tone) {
    switch (tone) {
      case BadgeTone.green:
        return AppColors.green50;
      case BadgeTone.amber:
        return AppColors.amber50;
      default:
        return AppColors.tealSoft;
    }
  }

  Color _fgFor(BadgeTone tone) {
    switch (tone) {
      case BadgeTone.green:
        return AppColors.green600;
      case BadgeTone.amber:
        return AppColors.amber600;
      default:
        return AppColors.tealPrimary;
    }
  }

  IconData _iconFor(BadgeTone tone) {
    switch (tone) {
      case BadgeTone.green:
        return Icons.check_rounded;
      case BadgeTone.amber:
        return Icons.star_rounded;
      default:
        return Icons.notifications_none_rounded;
    }
  }
}
