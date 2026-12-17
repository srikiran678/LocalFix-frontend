import 'package:flutter/material.dart';

import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.state});

  final LocalFixState state;

  @override
  Widget build(BuildContext context) {
    final latestBooking = state.bookings.isNotEmpty
        ? state.bookings.first
        : null;
    final topTechs = state.technicians.take(3).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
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
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(28),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const LocalFixLogo(compact: true),
                              Stack(
                                children: [
                                  IconButton(
                                    onPressed: () =>
                                        state.go(AppScreen.notifications),
                                    icon: const Icon(
                                      Icons.notifications_none_rounded,
                                      color: AppColors.slate700,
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
                                            color: Colors.white,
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
                          const Text(
                            'Good morning,',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.slate500,
                            ),
                          ),
                          Text(
                            '${state.customerFirstName} 👋',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.slate900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: () => state.go(AppScreen.location),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 15,
                                    color: AppColors.tealPrimary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    state.locationSummary,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.tealPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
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
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: state.categories.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 5,
                                  mainAxisSpacing: 16,
                                  crossAxisSpacing: 8,
                                  childAspectRatio: 0.78,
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
                                      width: 48,
                                      height: 48,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: cat.bgColor,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Icon(
                                        cat.iconData,
                                        size: 22,
                                        color: cat.fgColor,
                                      ),
                                    ),
                                    const SizedBox(height: 7),
                                    Text(
                                      cat.name,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        height: 1.15,
                                        color: AppColors.slate600,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 26),
                          Material(
                            color: AppColors.tealDark,
                            borderRadius: BorderRadius.circular(20),
                            clipBehavior: Clip.antiAlias,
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
                                      decoration: const BoxDecoration(
                                        color: AppColors.tealPrimary,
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
                          const SizedBox(height: 26),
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
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.slate100),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'No verified professionals nearby yet',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.slate900,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Approved technicians in ${state.area} will appear here as soon as they pass verification.',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      height: 1.45,
                                      color: AppColors.slate500,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            SizedBox(
                              height: 136,
                              child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: topTechs.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (context, index) {
                                final tech = topTechs[index];
                                return SizedBox(
                                  width: 248,
                                  child: Material(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(16),
                                      onTap: () {
                                        state.selectTechnician(tech.id);
                                        state.go(AppScreen.technician);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          border: Border.all(
                                            color: AppColors.slate100,
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            Row(
                                              children: [
                                                TechAvatar(
                                                  initials: tech.initials,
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
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: AppColors
                                                              .slate900,
                                                        ),
                                                      ),
                                                      Text(
                                                        '${tech.job} · ${tech.experience}',
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                          color: AppColors
                                                              .slate500,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      RatingDisplay(
                                                        value: tech.rating,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const Spacer(),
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
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: tech.available
                                                          ? AppColors.green600
                                                          : AppColors.slate400,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  tech.distance,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: AppColors.slate500,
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
                                },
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
                              color: Colors.white,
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
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.slate900,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              latestBooking.scheduleLabel,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.slate500,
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
