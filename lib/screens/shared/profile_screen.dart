import 'package:flutter/material.dart';

import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.state});

  final LocalFixState state;

  static const _customerMenu = [
    'Saved professionals',
    'Saved addresses',
    'My reviews',
    'Payment methods',
    'Notification preferences',
    'Safety center',
    'Help & support',
    'Privacy & security',
  ];

  static const _techMenu = [
    'Edit professional profile',
    'Availability & service areas',
    'Verification documents',
    'Notification preferences',
    'Safety center',
    'Help & support',
    'Privacy & security',
  ];

  @override
  Widget build(BuildContext context) {
    final isTech = state.isTech;
    final menu = isTech ? _techMenu : _customerMenu;
    final isDark = state.isDarkMode;

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const LocalFixHeader(title: 'Profile & Settings'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  Container(
                    color: AppColors.card(context),
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(28),
                          onTap: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            final ok = await state.pickAndUploadAvatar();
                            if (!context.mounted) return;
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok
                                      ? 'Profile photo updated'
                                      : 'Sign in first or choose a photo to update your avatar.',
                                ),
                              ),
                            );
                          },
                          child: TechAvatar(
                            initials: isTech
                                ? state.techInitials
                                : state.customerInitials,
                            large: true,
                            avatarUrl: state.currentAvatarUrl,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isTech
                                    ? state.techName
                                    : state.customerDisplayName,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink(context),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isTech ? state.techPhone : state.customerPhone,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted(context),
                                ),
                              ),
                              if (isTech) ...[
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () => state.openProfileDetail(
                                    'Verification documents',
                                  ),
                                  child: StatusBadge(
                                    text: state.verificationStatus == 'approved'
                                        ? 'LocalFix approved'
                                        : state.verificationStatus == 'rejected'
                                        ? 'Action needed'
                                        : 'Verification pending',
                                    tone: state.verificationStatus == 'approved'
                                        ? BadgeTone.teal
                                        : state.verificationStatus == 'rejected'
                                        ? BadgeTone.red
                                        : BadgeTone.amber,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    color: AppColors.card(context),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    child: Column(
                      children: [
                        ToggleRow(
                          title: 'Dark mode',
                          body: isDark
                              ? 'Dark appearance is active across the app'
                              : 'Switch between light and dark theme',
                          value: isDark,
                          onChanged: (v) => state.setThemeMode(
                            v ? ThemeMode.dark : ThemeMode.light,
                          ),
                        ),
                        InkWell(
                          onTap: () async {
                            if (state.notificationPermissionGranted) {
                              await state.openSystemNotificationSettings();
                            } else {
                              await state.requestNotificationPermission();
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: state.notificationPermissionGranted
                                        ? AppColors.green50
                                        : AppColors.amber50,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    state.notificationPermissionGranted
                                        ? Icons.notifications_active_outlined
                                        : Icons.notifications_off_outlined,
                                    size: 18,
                                    color: state.notificationPermissionGranted
                                        ? AppColors.green600
                                        : AppColors.amber700,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Notification alerts',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.ink(context),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        state.notificationPermissionGranted
                                            ? 'Allowed · Receive booking & arrival alerts'
                                            : 'Tap to allow notification permission',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.muted(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                StatusBadge(
                                  text: state.notificationPermissionGranted
                                      ? 'ALLOWED'
                                      : 'ENABLE',
                                  tone: state.notificationPermissionGranted
                                      ? BadgeTone.green
                                      : BadgeTone.amber,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    color: AppColors.card(context),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: List.generate(menu.length, (i) {
                        final item = menu[i];
                        return InkWell(
                          onTap: () {
                            if (item == 'Safety center') {
                              state.go(AppScreen.safety);
                            } else {
                              state.openProfileDetail(item);
                            }
                          },
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 56),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              border: i < menu.length - 1
                                  ? Border(
                                      bottom: BorderSide(
                                        color: AppColors.dividerColor(context),
                                      ),
                                    )
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: AppColors.cardSoft(context),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    _iconForMenu(item, i),
                                    size: 18,
                                    color: AppColors.muted(context),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.ink(context),
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 18,
                                  color: AppColors.muted(context),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: LocalFixButton(
                      label: isTech
                          ? 'Switch to Customer view'
                          : 'Switch to Technician view',
                      variant: LocalFixButtonVariant.soft,
                      icon: Icons.swap_horiz_rounded,
                      onPressed: () {
                        if (isTech) {
                          state.setRole(UserRole.customer);
                          state.go(AppScreen.home);
                        } else {
                          state.setRole(UserRole.tech);
                          if (state.isLiveMode && !state.isSignedIn) {
                            state.go(AppScreen.login);
                          } else {
                            state.go(AppScreen.techDashboard);
                          }
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: LocalFixButton(
                      label: 'Log out',
                      variant: LocalFixButtonVariant.danger,
                      onPressed: () {
                        state.signOut();
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'LocalFix v1.0.0',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 10, color: AppColors.slate400),
                  ),
                ],
              ),
            ),
            LocalFixBottomNav(
              active: AppScreen.profile,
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

  IconData _iconForMenu(String item, int index) {
    if (item == 'Safety center') return Icons.verified_user_outlined;
    if (index == 0) return Icons.person_outline_rounded;
    if (index == 1) return Icons.location_on_outlined;
    return Icons.menu_rounded;
  }
}
