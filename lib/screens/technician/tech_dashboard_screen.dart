import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';

class TechDashboardScreen extends StatelessWidget {
  const TechDashboardScreen({super.key, required this.state});

  final LocalFixState state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg(context),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: state.refreshAllData,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.tealDeep,
                          AppColors.tealPrimary,
                        ],
                      ),
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(28),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: SvgPicture.asset(
                                      'assets/images/localfix-icon.svg',
                                      width: 36,
                                      height: 40,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Good morning,',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.tealLightText,
                                          ),
                                        ),
                                        Text(
                                          state.techName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () =>
                                  state.go(AppScreen.notifications),
                              icon: const Icon(
                                Icons.notifications_none_rounded,
                                color: Colors.white,
                              ),
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Your availability',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.tealLightText,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      state.techAvailable
                                          ? (state.trackingLiveLocation
                                              ? 'Available · Live GPS active'
                                              : 'Available for requests')
                                          : 'Currently unavailable',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Update live GPS location',
                                onPressed: () async {
                                  final messenger = ScaffoldMessenger.of(
                                    context,
                                  );
                                  final ok = await state
                                      .detectAndUseCurrentLocation();
                                  if (!context.mounted) return;
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        ok
                                            ? 'Live GPS updated (${state.area})'
                                            : (state.locationError ??
                                                'Could not read GPS location'),
                                      ),
                                    ),
                                  );
                                },
                                icon: Icon(
                                  Icons.my_location_rounded,
                                  color: state.trackingLiveLocation
                                      ? AppColors.green500
                                      : Colors.white,
                                ),
                              ),
                              Switch(
                                value: state.techAvailable,
                                onChanged: (_) => state.toggleTechAvailable(),
                                activeThumbColor: AppColors.tealPrimary,
                                activeTrackColor: Colors.white,
                                inactiveThumbColor: Colors.white,
                                inactiveTrackColor: Colors.white.withValues(
                                  alpha: 0.3,
                                ),
                                trackOutlineColor: WidgetStateProperty.all(
                                  Colors.transparent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Builder(
                          builder: (context) {
                            final vStatus = state.verificationStatus;
                            final isApproved = vStatus == 'approved';
                            final isRejected = vStatus == 'rejected';
                            final bannerTitle = isApproved
                                ? 'Profile approved'
                                : isRejected
                                    ? 'Verification action needed'
                                    : 'Verification pending';
                            final bannerSubtitle = isApproved
                                ? 'Your profile is visible to customers.'
                                : isRejected
                                    ? 'Tap to inspect notes and re-upload your documents.'
                                    : 'Upload verification documents so admins can approve your profile.';
                            final badgeText = isApproved
                                ? 'APPROVED'
                                : isRejected
                                    ? 'REJECTED'
                                    : 'PENDING';
                            final bg = isApproved
                                ? AppColors.tealSoft
                                : isRejected
                                    ? AppColors.red50
                                    : AppColors.amber50;
                            final border = isApproved
                                ? AppColors.tealMint
                                : isRejected
                                    ? AppColors.red600.withValues(alpha: 0.25)
                                    : AppColors.amber100;
                            final titleColor = isApproved
                                ? AppColors.tealDeep
                                : isRejected
                                    ? AppColors.red700
                                    : AppColors.amber900;
                            final subColor = isApproved
                                ? AppColors.tealPrimary
                                : isRejected
                                    ? AppColors.red600
                                    : AppColors.amber700;
                            return Material(
                              color: bg,
                              borderRadius: BorderRadius.circular(16),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: isApproved
                                    ? null
                                    : () => state.go(AppScreen.verification),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: border),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.verified_user_outlined,
                                                  size: 18,
                                                  color: subColor,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    bannerTitle,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: titleColor,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              bannerSubtitle,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: subColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      StatusBadge(
                                        text: badgeText,
                                        tone: isApproved
                                            ? BadgeTone.teal
                                            : isRejected
                                                ? BadgeTone.red
                                                : BadgeTone.amber,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 18),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final cards = [
                              _DashStatCard(
                                icon: Icons.notifications_none_rounded,
                                value: '${state.pendingRequestsCount}',
                                label: 'New requests',
                                bgColor: AppColors.amber50,
                                fgColor: AppColors.amber600,
                                onTap: () => state.go(AppScreen.requests),
                              ),
                              _DashStatCard(
                                icon: Icons.calendar_today_outlined,
                                value: '${state.activeJobsCount}',
                                label: "Today's jobs",
                                bgColor: AppColors.tealSoft,
                                fgColor: AppColors.tealPrimary,
                                onTap: () => state.go(AppScreen.jobs),
                              ),
                              _DashStatCard(
                                icon: Icons.check_rounded,
                                value: '${state.techCompletedJobsCount}',
                                label: 'Jobs completed',
                                bgColor: AppColors.green50,
                                fgColor: AppColors.green600,
                              ),
                              _DashStatCard(
                                icon: Icons.star_rounded,
                                value: state.techRatingDisplay,
                                label: 'Customer rating',
                                bgColor: AppColors.amber50,
                                fgColor: AppColors.amber600,
                              ),
                            ];

                            if (constraints.maxWidth >= 600) {
                              return IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    for (var i = 0; i < cards.length; i++) ...[
                                      Expanded(child: cards[i]),
                                      if (i < cards.length - 1)
                                        const SizedBox(width: 12),
                                    ],
                                  ],
                                ),
                              );
                            }

                            return Column(
                              children: [
                                IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(child: cards[0]),
                                      const SizedBox(width: 12),
                                      Expanded(child: cards[1]),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(child: cards[2]),
                                      const SizedBox(width: 12),
                                      Expanded(child: cards[3]),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                        SectionTitle(
                          title: "Today's schedule",
                          action: 'View all',
                          onAction: () => state.go(AppScreen.jobs),
                        ),
                        const SizedBox(height: 12),
                        Builder(
                          builder: (context) {
                            final activeJob = state.activeTechJob;
                            if (activeJob == null) {
                              return Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.card(context),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'No scheduled jobs yet',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.ink(context),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Accepted booking requests will appear here ready for dispatch.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.muted(context),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.card(context),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: StatusBadge(
                                          text: activeJob.preferredTime,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        activeJob.bookingId,
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: AppColors.muted(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    activeJob.title,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink(context),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${activeJob.customerName} · ${activeJob.area}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.muted(context),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: LocalFixButton(
                                          label: 'Contact',
                                          variant: LocalFixButtonVariant.outline,
                                          icon: Icons.phone_outlined,
                                          onPressed: () =>
                                              showContactActionSheet(
                                            context,
                                            name: activeJob.customerName,
                                            phone: activeJob.customerPhone,
                                            subtitle:
                                                'Customer · ${activeJob.area}',
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: LocalFixButton(
                                          label: 'View job',
                                          onPressed: () {
                                            state.selectTechJob(activeJob.id);
                                            state.go(AppScreen.jobs);
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                        const SectionTitle(title: 'Quick actions'),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _QuickActionCard(
                                icon: Icons.calendar_today_outlined,
                                label: 'Availability',
                                onTap: () => state.openProfileDetail(
                                  'Availability & service areas',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _QuickActionCard(
                                icon: Icons.person_outline_rounded,
                                label: 'Edit profile',
                                onTap: () => state.openProfileDetail(
                                  'Edit professional profile',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _QuickActionCard(
                                icon: Icons.work_outline_rounded,
                                label: 'Services',
                                onTap: () => state.openProfileDetail(
                                  'Verification documents',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              ),
            ),
            LocalFixBottomNav(
              active: AppScreen.techDashboard,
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
}

class _DashStatCard extends StatelessWidget {
  const _DashStatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.bgColor,
    required this.fgColor,
    this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color bgColor;
  final Color fgColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: fgColor),
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink(context),
                    ),
                  ),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.muted(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.softTealBg(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 19,
                  color: AppColors.accentTeal(context),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
