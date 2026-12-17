import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';
import '../../widgets/location_prompt.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state});

  final LocalFixState state;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.state.isLiveMode &&
          !widget.state.hasVerifiedLocation &&
          !widget.state.locationPromptShownThisSession) {
        showLocationServiceDialog(context, widget.state);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final latestBooking = state.bookings.isNotEmpty
        ? state.bookings.first
        : null;
    final topTechs = state.technicians.take(3).toList();
    final cardWidth = math.min(256.0, MediaQuery.sizeOf(context).width * 0.72);

    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: state.refreshAllData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isDark
                              ? const [
                                  Color(0xFF0E292B),
                                  Color(0xFF101D2F),
                                  Color(0xFF10192A),
                                ]
                              : const [
                                  Color(0xFFE6FAF5),
                                  Color(0xFFF6FCFA),
                                  Colors.white,
                                ],
                        ),
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(28),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Flexible(child: LocalFixLogo(compact: true)),
                              Stack(
                                children: [
                                  IconButton(
                                    onPressed: () =>
                                        state.go(AppScreen.notifications),
                                    icon: Icon(
                                      Icons.notifications_none_rounded,
                                      color: AppColors.ink(context),
                                    ),
                                  ),
                                  if (state.unreadNotificationCount > 0)
                                    Positioned(
                                      right: 10,
                                      top: 10,
                                      child: Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: AppColors.red600,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.header(context),
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Good morning,',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.muted(context),
                            ),
                          ),
                          Text(
                            '${state.customerFirstName} 👋',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink(context),
                            ),
                          ),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: () {
                              if (state.hasVerifiedLocation) {
                                state.go(AppScreen.location);
                              } else {
                                showLocationServiceDialog(context, state);
                              }
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Icon(
                                    state.trackingLiveLocation
                                        ? Icons.my_location_rounded
                                        : Icons.location_on_outlined,
                                    size: 15,
                                    color: AppColors.tealPrimary,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      state.hasVerifiedLocation
                                          ? state.locationSummary
                                          : 'Enable GPS · ${state.locationSummary}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.tealPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  if (!state.hasVerifiedLocation)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.tealSoft,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: const Text(
                                        'Mark GPS',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.tealDark,
                                        ),
                                      ),
                                    )
                                  else
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 15,
                                      color: AppColors.tealPrimary,
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SearchBarButton(
                            placeholder: 'What service do you need?',
                            onTap: () => state.go(AppScreen.services),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionTitle(
                            title: 'What do you need?',
                            action: 'See all',
                            onAction: () => state.go(AppScreen.services),
                          ),
                          const SizedBox(height: 16),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final width = constraints.maxWidth;
                              final cols = width >= 600
                                  ? 8
                                  : width >= 360
                                      ? 5
                                      : 4;
                              final textScale = MediaQuery.textScalerOf(context)
                                  .scale(1.0)
                                  .clamp(1.0, 2.2);
                              final tileExtent = 64 + (28 * textScale);

                              return GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: state.categories.length,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: cols,
                                      mainAxisSpacing: 12,
                                      crossAxisSpacing: 8,
                                      mainAxisExtent: tileExtent,
                                    ),
                                itemBuilder: (context, index) {
                                  final cat = state.categories[index];
                                  return InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: () {
                                      state.selectCategory(
                                        cat.name == 'Other' ? 'All' : cat.name,
                                      );
                                      state.go(AppScreen.technicians);
                                    },
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 46,
                                          height: 46,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: cat.bgColor,
                                            borderRadius: BorderRadius.circular(
                                              15,
                                            ),
                                            border: Border.all(
                                              color: cat.fgColor.withValues(
                                                alpha: 0.16,
                                              ),
                                            ),
                                          ),
                                          child: Icon(
                                            cat.iconData,
                                            size: 21,
                                            color: cat.fgColor,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Expanded(
                                          child: Text(
                                            cat.name,
                                            textAlign: TextAlign.center,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              height: 1.15,
                                              color: AppColors.secondaryText(
                                                context,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                          if (state.isLiveMode &&
                              !state.notificationPermissionGranted &&
                              !state.notificationPromptShownThisSession) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.card(context),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.tealBorder.withValues(
                                    alpha: 0.55,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: AppColors.softTealBg(context),
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: Icon(
                                      Icons.notifications_active_outlined,
                                      size: 20,
                                      color: AppColors.accentTeal(context),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Stay updated on bookings',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.ink(context),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Allow notifications to see technician replies & arrival updates.',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: AppColors.muted(context),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton(
                                    onPressed: () async {
                                      await state
                                          .requestNotificationPermission();
                                    },
                                    child: Text(
                                      'Allow',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.accentTeal(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.tealDeep,
                                  AppColors.tealPrimary,
                                  AppColors.tealBright,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.tealPrimary.withValues(
                                    alpha: 0.24,
                                  ),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () {
                                  state.selectCategory('All');
                                  state.go(AppScreen.map);
                                },
                                child: Stack(
                                  children: [
                                    Positioned(
                                      right: -20,
                                      bottom: -32,
                                      child: Container(
                                        width: 128,
                                        height: 128,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.12,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  Positioned(
                                    right: 18,
                                    bottom: 18,
                                    child: Icon(
                                      Icons.location_on_outlined,
                                      size: 46,
                                      color: Colors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      20,
                                      20,
                                      80,
                                      20,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(
                                              alpha: 0.16,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: const Text(
                                            'LIVE NEARBY',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        const Text(
                                          'Scan for professionals near you',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Explore available technicians near ${state.area}.',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            height: 1.45,
                                            color: AppColors.tealLightText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (state.isLiveMode &&
                              !state.notificationPermissionGranted &&
                              !state.notificationPromptShownThisSession) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.card(context),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.tealBorder.withValues(
                                    alpha: 0.55,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: AppColors.softTealBg(context),
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: Icon(
                                      Icons.notifications_active_outlined,
                                      size: 20,
                                      color: AppColors.accentTeal(context),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Stay updated on bookings',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.ink(context),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Allow notifications to see technician replies & arrival updates.',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: AppColors.muted(context),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton(
                                    onPressed: () async {
                                      await state
                                          .requestNotificationPermission();
                                    },
                                    child: Text(
                                      'Allow',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.accentTeal(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          SectionTitle(
                            title: 'Top professionals nearby',
                            action: 'View all',
                            onAction: () {
                              state.selectCategory('All');
                              state.go(AppScreen.technicians);
                            },
                          ),
                          const SizedBox(height: 14),
                          if (topTechs.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.card(context),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.dividerColor(context),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'No verified professionals nearby yet',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink(context),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Approved technicians in ${state.area} will appear here as soon as they pass verification.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      height: 1.45,
                                      color: AppColors.muted(context),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: List.generate(topTechs.length, (
                                    index,
                                  ) {
                                    final tech = topTechs[index];
                                    return Container(
                                      width: cardWidth,
                                      margin: EdgeInsets.only(
                                        right: index < topTechs.length - 1
                                            ? 12
                                            : 0,
                                      ),
                                      child: Material(
                                        color: AppColors.card(context),
                                        borderRadius: BorderRadius.circular(16),
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          onTap: () {
                                            state.selectTechnician(tech.id);
                                            state.go(AppScreen.technician);
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(14),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              border: Border.all(
                                                color: AppColors.dividerColor(
                                                  context,
                                                ),
                                              ),
                                            ),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Row(
                                                  children: [
                                                    TechAvatar(
                                                      initials: tech.initials,
                                                      avatarUrl: tech.avatarUrl,
                                                    ),
                                                    const SizedBox(width: 12),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            tech.name,
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style:
                                                                TextStyle(
                                                              fontSize: 14,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              color: AppColors
                                                                  .ink(context),
                                                            ),
                                                          ),
                                                          Text(
                                                            '${tech.job} · ${tech.experience}',
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style:
                                                                TextStyle(
                                                              fontSize: 12,
                                                              color: AppColors
                                                                  .muted(
                                                                    context,
                                                                  ),
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            height: 2,
                                                          ),
                                                          RatingDisplay(
                                                            value: tech.rating,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 10),
                                                const Divider(),
                                                const SizedBox(height: 8),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        tech.available
                                                            ? '● Available today'
                                                            : '○ Tomorrow',
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: tech.available
                                                              ? AppColors
                                                                  .green600
                                                              : AppColors
                                                                  .slate400,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      tech.distance,
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color:
                                                            AppColors.slate500,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ),
                          if (latestBooking != null) ...[
                            const SizedBox(height: 24),
                            SectionTitle(
                              title: 'Recent booking',
                              action: 'Track',
                              onAction: () => state.go(AppScreen.bookings),
                            ),
                            const SizedBox(height: 12),
                            Material(
                              color: AppColors.card(context),
                              borderRadius: BorderRadius.circular(16),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () => state.go(AppScreen.bookings),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: AppColors.amber50,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.bolt_rounded,
                                          color: AppColors.amber700,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              latestBooking.serviceName,
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.ink(context),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              latestBooking.scheduleLabel,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: AppColors.muted(context),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      StatusBadge(
                                        text: _statusLabel(
                                          latestBooking.status,
                                        ),
                                        tone: _statusTone(latestBooking.status),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ),
            LocalFixBottomNav(
              active: AppScreen.home,
              isTech: state.isTech,
              onSelect: (s) => state.go(s),
              unreadAlertsCount: state.unreadNotificationCount,
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(BookingStatus status) {
    switch (status) {
      case BookingStatus.upcoming:
        return 'Accepted';
      case BookingStatus.inProgress:
        return 'In progress';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
    }
  }

  BadgeTone _statusTone(BookingStatus status) {
    switch (status) {
      case BookingStatus.upcoming:
      case BookingStatus.inProgress:
        return BadgeTone.green;
      case BookingStatus.completed:
        return BadgeTone.slate;
      case BookingStatus.cancelled:
        return BadgeTone.red;
    }
  }
}
