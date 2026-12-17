import 'package:flutter/material.dart';

import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';

class TechnicianProfileScreen extends StatelessWidget {
  const TechnicianProfileScreen({super.key, required this.state});

  final LocalFixState state;

  @override
  Widget build(BuildContext context) {
    final tech = state.selectedTechnician;
    final saved = state.savedTechnicianIds.contains(tech.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LocalFixHeader(
              title: 'Professional profile',
              onBack: () => state.goBack(AppScreen.technicians),
              right: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'View on live map',
                    onPressed: () => state.viewTechnicianOnMap(tech.id),
                    icon: const Icon(
                      Icons.map_outlined,
                      color: AppColors.tealPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      state.toggleSaveTechnician(tech.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            saved
                                ? 'Removed ${tech.name} from saved'
                                : 'Saved ${tech.name} to favorites',
                          ),
                        ),
                      );
                    },
                    icon: Icon(
                      saved
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: saved ? AppColors.rose600 : AppColors.slate700,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: saved
                          ? AppColors.rose50
                          : Colors.transparent,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  TechAvatar(
                                    initials: tech.initials,
                                    large: true,
                                    avatarUrl: tech.avatarUrl,
                                  ),
                                  Positioned(
                                    right: -4,
                                    bottom: -4,
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: AppColors.tealPrimary,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 3,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.check_rounded,
                                        size: 15,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tech.name,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.slate900,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${tech.job} · ${tech.experience}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColors.slate500,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        RatingDisplay(value: tech.rating),
                                        Text(
                                          '${tech.reviewsCount} reviews',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.slate400,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    const StatusBadge(
                                      text: 'LocalFix approved',
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.slate50,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                _StatCell(
                                  value: '${tech.jobsDone}',
                                  label: 'Jobs done',
                                ),
                                Container(
                                  width: 1,
                                  height: 28,
                                  color: AppColors.slate200,
                                ),
                                _StatCell(
                                  value: tech.distance,
                                  label: 'Distance',
                                ),
                                Container(
                                  width: 1,
                                  height: 28,
                                  color: AppColors.slate200,
                                ),
                                _StatCell(
                                  value: tech.onTimeRate,
                                  label: 'On time',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                      child: Column(
                        children: [
                          InfoCard(
                            title: 'About',
                            child: Text(
                              tech.about,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.55,
                                color: AppColors.slate600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          InfoCard(
                            title: 'Services offered',
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: tech.servicesOffered
                                  .map(
                                    (s) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                        border: Border.all(
                                          color: AppColors.slate200,
                                        ),
                                      ),
                                      child: Text(
                                        s,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.slate600,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          InfoCard(
                            title: 'Availability & pricing',
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        tech.available
                                            ? '● Available today'
                                            : '○ Available tomorrow',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: tech.available
                                              ? AppColors.green600
                                              : AppColors.slate500,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      tech.price == 'On inspection'
                                          ? tech.price
                                          : 'From ${tech.price}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.slate900,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Final estimate shared after inspection.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.slate500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          InfoCard(
                            title: 'Recent work',
                            child: Row(
                              children: [
                                _RecentWorkTile(color: AppColors.amber100),
                                const SizedBox(width: 8),
                                _RecentWorkTile(color: AppColors.slate200),
                                const SizedBox(width: 8),
                                _RecentWorkTile(color: AppColors.tealMint),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          InfoCard(
                            title: 'Customer reviews',
                            child: state.selectedTechnicianReviews.isEmpty
                                ? const Text(
                                    'No customer reviews yet for this technician.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.slate500,
                                    ),
                                  )
                                : Column(
                                    children: state.selectedTechnicianReviews
                                        .take(3)
                                        .map(
                                          (r) => Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 12,
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            r.author,
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style:
                                                                const TextStyle(
                                                                  fontSize: 14,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                  color: AppColors
                                                                      .slate900,
                                                                ),
                                                          ),
                                                          const SizedBox(
                                                            height: 2,
                                                          ),
                                                          RatingDisplay(
                                                            value:
                                                                '${r.rating}.0',
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      r.dateLabel,
                                                      style: const TextStyle(
                                                        fontSize: 10,
                                                        color:
                                                            AppColors.slate400,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                if (r.comment.isNotEmpty) ...[
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    r.comment,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      height: 1.5,
                                                      color: AppColors.slate600,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.slate100)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: LocalFixButton(
                        label: 'Call',
                        variant: LocalFixButtonVariant.outline,
                        icon: Icons.phone_outlined,
                        onPressed: () => showContactActionSheet(
                          context,
                          name: tech.name,
                          phone: tech.phone,
                          subtitle: tech.job,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: LocalFixButton(
                        label: 'Book service',
                        icon: Icons.calendar_today_outlined,
                        onPressed: () {
                          if (state.isLiveMode && !state.isSignedIn) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please sign in to book a technician.',
                                ),
                              ),
                            );
                            state.go(AppScreen.login, triggerOverlay: false);
                            return;
                          }
                          state.startBooking();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: AppColors.slate500),
          ),
        ],
      ),
    );
  }
}

class _RecentWorkTile extends StatelessWidget {
  const _RecentWorkTile({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.handyman_outlined, color: AppColors.slate500),
        ),
      ),
    );
  }
}
