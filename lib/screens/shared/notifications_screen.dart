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
      backgroundColor: AppColors.bg(context),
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
                child: Text(
                  'Mark all read',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accentTeal(context),
                  ),
                ),
              ),
            ),
            if (!state.notificationPermissionGranted)
              Container(
                margin: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.softTealBg(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.tealBorder.withValues(alpha: 0.6),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.notifications_active_outlined,
                          size: 18,
                          color: AppColors.accentTeal(context),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Turn on booking & job alerts',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Allow notifications so you immediately know when technicians respond, arrive, or finish a job.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: AppColors.muted(context),
                      ),
                    ),
                    const SizedBox(height: 10),
                    LocalFixButton(
                      label: 'Allow notifications',
                      icon: Icons.notifications_none_rounded,
                      onPressed: () async {
                        final granted =
                            await state.requestNotificationPermission();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              granted
                                  ? 'Notification alerts enabled!'
                                  : 'Tap Notification preferences in Profile to allow alerts.',
                            ),
                          ),
                        );
                      },
                    ),
                  ],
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
                        Text(
                          'RECENT',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                            color: AppColors.muted(context),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...items.map(
                    (n) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Material(
                        color: AppColors.card(context),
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
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.ink(context),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        n.body,
                                        style: TextStyle(
                                          fontSize: 12,
                                          height: 1.45,
                                          color: AppColors.muted(context),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        n.timeAgo,
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: AppColors.muted(context),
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
