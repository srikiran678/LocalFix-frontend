import 'package:flutter/material.dart';

import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key, required this.state});

  final LocalFixState state;

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  BookingStatus _tab = BookingStatus.upcoming;

  static const _tabs = [
    (label: 'Upcoming', status: BookingStatus.upcoming),
    (label: 'In progress', status: BookingStatus.inProgress),
    (label: 'Completed', status: BookingStatus.completed),
    (label: 'Cancelled', status: BookingStatus.cancelled),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = widget.state.bookings
        .where((b) => b.status == _tab)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const LocalFixHeader(title: 'My bookings'),
            Container(
              decoration: BoxDecoration(
                color: AppColors.header(context),
                border: Border(
                  bottom: BorderSide(color: AppColors.dividerColor(context)),
                ),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: _tabs.map((t) {
                    final selected = t.status == _tab;
                    return Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: InkWell(
                        onTap: () => setState(() => _tab = t.status),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: selected
                                    ? AppColors.tealPrimary
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                          ),
                          child: Text(
                            t.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.tealPrimary
                                  : AppColors.slate400,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: widget.state.refreshAllData,
                child: filtered.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 48),
                          EmptyState(
                            title: _tab == BookingStatus.cancelled
                                ? 'No cancelled bookings'
                                : 'No ${_tabs.firstWhere((e) => e.status == _tab).label.toLowerCase()} bookings',
                            body: _tab == BookingStatus.cancelled
                                ? "That's a good thing. Any cancelled requests will appear here."
                                : 'Book a trusted local professional to see your requests here.',
                          ),
                        ],
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(20),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final booking = filtered[index];
                          Technician? matchedTech;
                          for (final t in widget.state.technicians) {
                            if (t.id == booking.technicianId) {
                              matchedTech = t;
                              break;
                            }
                          }
                          final contactName =
                              matchedTech?.name ?? booking.technicianName;
                          final contactPhone =
                              matchedTech?.phone ?? booking.technicianPhone;
                          final contactJob =
                              matchedTech?.job ?? booking.technicianJob;
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.card(context),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.slate900.withValues(
                                  alpha: 0.04,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: AppColors.amber50,
                                      borderRadius: BorderRadius.circular(12),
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
                                          booking.serviceName,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.ink(context),
                                          ),
                                        ),
                                        Text(
                                          'Booking ${booking.id}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.slate500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusBadge(
                                    text: _statusBadgeText(booking.status),
                                    tone: _statusBadgeTone(booking.status),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              const Divider(),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today_outlined,
                                    size: 16,
                                    color: AppColors.slate500,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      booking.scheduleLabel,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.slate600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.person_outline_rounded,
                                    size: 16,
                                    color: AppColors.slate500,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${booking.technicianName} · ${booking.technicianJob}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.slate600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              if (booking.status == BookingStatus.completed)
                                LocalFixButton(
                                  label: 'Rate your experience',
                                  variant: LocalFixButtonVariant.soft,
                                  onPressed: () {
                                    widget.state.startReviewForBooking(booking);
                                  },
                                )
                              else if (booking.status ==
                                  BookingStatus.cancelled)
                                LocalFixButton(
                                  label: 'Book again',
                                  variant: LocalFixButtonVariant.outline,
                                  onPressed: () {
                                    widget.state.selectTechnician(
                                      matchedTech?.id ?? booking.technicianId,
                                    );
                                    widget.state.startBooking();
                                  },
                                )
                              else ...[
                                Row(
                                  children: [
                                    Expanded(
                                      child: LocalFixButton(
                                        label: 'View details',
                                        variant: LocalFixButtonVariant.outline,
                                        onPressed: () =>
                                            _showBookingDetailsSheet(
                                              context,
                                              booking,
                                              contactName,
                                              contactJob,
                                              contactPhone,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: LocalFixButton(
                                        label: 'Contact',
                                        icon: Icons.phone_outlined,
                                        onPressed: () => showContactActionSheet(
                                          context,
                                          name: contactName,
                                          phone: contactPhone,
                                          subtitle: contactJob,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (booking.status ==
                                    BookingStatus.upcoming) ...[
                                  const SizedBox(height: 8),
                                  Center(
                                    child: TextButton(
                                      onPressed: () {
                                        widget.state.cancelBooking(booking.id);
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Cancelled booking ${booking.id}',
                                            ),
                                          ),
                                        );
                                      },
                                      child: const Text(
                                        'Cancel booking',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.red600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ],
                          ),
                        );
                      },
                    ),
              ),
            ),
            LocalFixBottomNav(
              active: AppScreen.bookings,
              isTech: widget.state.isTech,
              onSelect: (s) => widget.state.go(s),
              unreadAlertsCount: widget.state.unreadNotificationCount,
            ),
          ],
        ),
      ),
    );
  }

  String _statusBadgeText(BookingStatus status) {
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

  BadgeTone _statusBadgeTone(BookingStatus status) {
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

  void _showBookingDetailsSheet(
    BuildContext context,
    BookingItem booking,
    String techName,
    String techJob,
    String techPhone,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.viewInsetsOf(sheetCtx).bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BOOKING ${booking.id}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate400,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        booking.serviceName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate900,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  text: _statusBadgeText(booking.status),
                  tone: _statusBadgeTone(booking.status),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ReviewRow(
              label: 'Professional',
              value: '$techName · $techJob',
            ),
            ReviewRow(label: 'Schedule', value: booking.scheduleLabel),
            ReviewRow(label: 'Address', value: booking.address),
            ReviewRow(
              label: 'Issue',
              value: booking.issueDescription.isNotEmpty
                  ? booking.issueDescription
                  : booking.serviceName,
            ),
            ReviewRow(
              label: 'Estimate',
              value: booking.estimateLabel,
              isLast: true,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: LocalFixButton(
                    label: 'Track on map',
                    variant: LocalFixButtonVariant.outline,
                    icon: Icons.location_on_outlined,
                    onPressed: () {
                      Navigator.pop(sheetCtx);
                      widget.state.startTrackingBooking(booking);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: LocalFixButton(
                    label: 'Call $techName'.split(' ').take(2).join(' '),
                    icon: Icons.phone_outlined,
                    onPressed: () {
                      Navigator.pop(sheetCtx);
                      showContactActionSheet(
                        context,
                        name: techName,
                        phone: techPhone,
                        subtitle: techJob,
                      );
                    },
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
  }
}
