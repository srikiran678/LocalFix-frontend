import 'package:flutter/material.dart';

import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key, required this.state});

  final LocalFixState state;

  @override
  Widget build(BuildContext context) {
    final requests = state.jobRequests;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const LocalFixHeader(title: 'Booking requests'),
            Expanded(
              child: RefreshIndicator(
                onRefresh: state.refreshAllData,
                child: requests.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 48),
                          EmptyState(
                            icon: Icons.inbox_outlined,
                            title: 'No booking requests yet',
                            body:
                                'When customers request your service, incoming bookings will appear here.',
                          ),
                        ],
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(20),
                      itemCount: requests.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final req = requests[index];
                        final accepted = req.status == RequestStatus.accepted;
                        final rejected = req.status == RequestStatus.rejected;

                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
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
                                      text: accepted
                                          ? 'ACCEPTED'
                                          : rejected
                                          ? 'DECLINED'
                                          : 'NEW REQUEST',
                                      tone: accepted
                                          ? BadgeTone.green
                                          : rejected
                                          ? BadgeTone.red
                                          : BadgeTone.amber,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    req.createdAgo,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.slate400,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                req.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.slate900,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                req.description.isNotEmpty
                                    ? req.description
                                    : '${req.area} · ${req.preferredTime}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  height: 1.5,
                                  color: AppColors.slate500,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.slate50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  children: [
                                    ReviewRow(
                                      label: 'Customer',
                                      value: req.customerName,
                                    ),
                                    ReviewRow(label: 'Area', value: req.area),
                                    ReviewRow(
                                      label: 'Preferred time',
                                      value: req.preferredTime,
                                      isLast: true,
                                    ),
                                  ],
                                ),
                              ),
                              if (req.photoCount > 0) ...[
                                const SizedBox(height: 14),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: List.generate(
                                    req.photoCount,
                                    (_) => Container(
                                      width: 64,
                                      height: 64,
                                      decoration: BoxDecoration(
                                        color: AppColors.slate100,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt_outlined,
                                        color: AppColors.slate400,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 18),
                              if (req.status == RequestStatus.pending)
                                Row(
                                  children: [
                                    Expanded(
                                      child: LocalFixButton(
                                        label: 'Reject',
                                        variant: LocalFixButtonVariant.danger,
                                        onPressed: () async {
                                          await state.respondToRequest(
                                            req.id,
                                            RequestStatus.rejected,
                                          );
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Request declined',
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: LocalFixButton(
                                        label: 'Accept',
                                        onPressed: () async {
                                          await state.respondToRequest(
                                            req.id,
                                            RequestStatus.accepted,
                                          );
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Request accepted!',
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                )
                              else if (accepted)
                                LocalFixButton(
                                  label: 'View accepted job',
                                  icon: Icons.work_outline_rounded,
                                  onPressed: () {
                                    state.selectTechJob(req.id);
                                    state.go(AppScreen.jobs);
                                  },
                                ),
                            ],
                          ),
                        );
                      },
                    ),
              ),
            ),
            LocalFixBottomNav(
              active: AppScreen.requests,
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
