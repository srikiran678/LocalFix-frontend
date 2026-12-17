import 'package:flutter/material.dart';

import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';

class JobsScreen extends StatelessWidget {
  const JobsScreen({super.key, required this.state});

  final LocalFixState state;

  static const _statuses = [
    'Accepted',
    'On the way',
    'In progress',
    'Completed',
  ];

  @override
  Widget build(BuildContext context) {
    final job = state.activeTechJob;
    final statusIdx = state.techActiveJobStatus;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LocalFixHeader(
              title: 'Job details',
              onBack: () => state.go(AppScreen.techDashboard),
            ),
            Expanded(
              child: job == null
                  ? const Center(
                      child: EmptyState(
                        icon: Icons.work_outline_rounded,
                        title: 'No active job selected',
                        body:
                            'Accept a booking request from the Requests tab to manage job progress here.',
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Container(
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'BOOKING ${job.bookingId}',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: AppColors.slate400,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          job.title,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.slate900,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  StatusBadge(
                                    text: _statuses[statusIdx],
                                    tone: statusIdx == 3
                                        ? BadgeTone.green
                                        : BadgeTone.teal,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              const Divider(),
                              ReviewRow(
                                label: 'Customer',
                                value: job.customerName,
                              ),
                              ReviewRow(
                                label: 'Schedule',
                                value: job.preferredTime,
                              ),
                              ReviewRow(
                                label: 'Location',
                                value: job.area,
                                isLast: true,
                              ),
                            ],
                          ),
                        ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Job progress',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate900,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...List.generate(_statuses.length, (i) {
                          final doneOrCurrent = i <= statusIdx;
                          final lineActive = i < statusIdx;
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                children: [
                                  Container(
                                    width: 28,
                                    height: 28,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: doneOrCurrent
                                          ? AppColors.tealPrimary
                                          : AppColors.slate100,
                                      shape: BoxShape.circle,
                                    ),
                                    child: doneOrCurrent
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 14,
                                            color: Colors.white,
                                          )
                                        : Text(
                                            '${i + 1}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.slate400,
                                            ),
                                          ),
                                  ),
                                  if (i < 3)
                                    Container(
                                      width: 2,
                                      height: 30,
                                      color: lineActive
                                          ? AppColors.tealPrimary
                                          : AppColors.slate100,
                                    ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  _statuses[i],
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: doneOrCurrent
                                        ? AppColors.slate900
                                        : AppColors.slate400,
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: state.trackingLiveLocation
                          ? AppColors.green50
                          : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: state.trackingLiveLocation
                            ? AppColors.tealMint
                            : AppColors.slate200,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.my_location_rounded,
                          size: 18,
                          color: state.trackingLiveLocation
                              ? AppColors.green600
                              : AppColors.slate500,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            state.trackingLiveLocation
                                ? 'Live GPS location sharing with customer'
                                : 'Tap Update GPS to share your live arrival',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: state.trackingLiveLocation
                                  ? AppColors.green700
                                  : AppColors.slate600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            final ok = await state
                                .detectAndUseCurrentLocation();
                            if (!context.mounted) return;
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok
                                      ? 'Live GPS updated (${state.area})'
                                      : (state.locationError ??
                                          'Unable to read GPS signal'),
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            'Update GPS',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.tealPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: LocalFixButton(
                          label: 'Call customer',
                          variant: LocalFixButtonVariant.outline,
                          icon: Icons.phone_outlined,
                          onPressed: () => showContactActionSheet(
                            context,
                            name: job.customerName,
                            phone: job.customerPhone,
                            subtitle: 'Customer · ${job.area}',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: LocalFixButton(
                          label: 'WhatsApp',
                          variant: LocalFixButtonVariant.outline,
                          icon: Icons.chat_bubble_outline_rounded,
                          onPressed: () => ScaffoldMessenger.of(context)
                              .showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Opening WhatsApp chat with ${job.customerName}…',
                                  ),
                                ),
                              ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (job != null)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                color: Colors.white,
                child: LocalFixButton(
                  label: statusIdx == 3
                      ? 'Job completed'
                      : 'Mark as ${_statuses[statusIdx + 1]}',
                  disabled: statusIdx == 3,
                  onPressed: () async {
                    await state.advanceTechJobStatus();
                  },
                ),
              ),
            LocalFixBottomNav(
              active: AppScreen.jobs,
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
