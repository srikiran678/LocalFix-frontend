import 'package:flutter/material.dart';

import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';

class BookingScreen extends StatelessWidget {
  const BookingScreen({super.key, required this.state});

  final LocalFixState state;

  static const _stepLabels = ['Service', 'Details', 'Schedule', 'Review'];

  @override
  Widget build(BuildContext context) {
    final tech = state.selectedTechnician;
    final step = state.bookingStep;
    final firstName = tech.name.split(' ').first;
    final addresses = state.savedAddresses;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LocalFixHeader(
              title: 'Book a service',
              onBack: () {
                if (step > 1) {
                  state.setBookingStep(step - 1);
                } else {
                  state.go(AppScreen.technician);
                }
              },
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: List.generate(_stepLabels.length, (i) {
                  final active = (i + 1) <= step;
                  final completed = (i + 1) < step;
                  return Expanded(
                    flex: i == 3 ? 0 : 1,
                    child: Row(
                      children: [
                        Column(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.tealPrimary
                                    : AppColors.slate100,
                                shape: BoxShape.circle,
                              ),
                              child: completed
                                  ? const Icon(
                                      Icons.check_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    )
                                  : Text(
                                      '${i + 1}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: active
                                            ? Colors.white
                                            : AppColors.slate400,
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _stepLabels[i],
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: active
                                    ? AppColors.tealPrimary
                                    : AppColors.slate400,
                              ),
                            ),
                          ],
                        ),
                        if (i < 3)
                          Expanded(
                            child: Container(
                              height: 2,
                              margin: const EdgeInsets.only(bottom: 16),
                              color: completed
                                  ? AppColors.tealPrimary
                                  : AppColors.slate100,
                            ),
                          ),
                      ],
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (step == 1) ...[
                      const Text(
                        'What can we help with?',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Choose the service you need from $firstName.',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.slate500,
                        ),
                      ),
                      const SizedBox(height: 22),
                      ...tech.servicesOffered.map((service) {
                        final selected = state.draftService == service;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Material(
                            color: selected ? AppColors.tealSoft : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => state.setDraftService(service),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.tealPrimary
                                        : AppColors.slate200,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      selected
                                          ? Icons.radio_button_checked_rounded
                                          : Icons.radio_button_off_rounded,
                                      size: 20,
                                      color: selected
                                          ? AppColors.tealPrimary
                                          : AppColors.slate400,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        service,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.slate900,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                    if (step == 2) ...[
                      const Text(
                        'Tell us what happened',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'A little detail helps $firstName arrive prepared.',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.slate500,
                        ),
                      ),
                      FormInputField(
                        label: 'Describe the issue',
                        initialValue: state.draftIssue,
                        maxLines: 5,
                        onChanged: state.setDraftIssue,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Add photos (optional)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.slate700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: state.addDraftPhoto,
                            child: Container(
                              width: 92,
                              height: 92,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.slate300,
                                  style: BorderStyle.solid,
                                ),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.camera_alt_outlined,
                                    color: AppColors.slate400,
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Add photo',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: AppColors.slate500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          ...List.generate(
                            state.draftPhotoCount,
                            (idx) => Container(
                              width: 72,
                              height: 92,
                              decoration: BoxDecoration(
                                color: AppColors.tealSoft,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.tealBorder,
                                ),
                              ),
                              child: const Icon(
                                Icons.image_outlined,
                                color: AppColors.tealPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (step == 3) ...[
                      const Text(
                        'Choose a convenient time',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$firstName will confirm or suggest another slot.',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.slate500,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Flexible(
                            child: Text(
                              'Service location',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.slate700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 28),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () =>
                                state.openProfileDetail('Saved addresses'),
                            child: const Text(
                              'Manage addresses',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.tealPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (addresses.isNotEmpty)
                        Column(
                          children: List.generate(addresses.length, (i) {
                            final addr = addresses[i];
                            final selected = state.selectedAddressIndex == i;
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: i < addresses.length - 1 ? 8 : 0,
                              ),
                              child: Material(
                                color: selected
                                    ? AppColors.tealSoft
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () => state.setSelectedAddressIndex(i),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.tealPrimary
                                            : AppColors.slate200,
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          selected
                                              ? Icons.radio_button_checked
                                              : Icons.radio_button_off,
                                          size: 18,
                                          color: selected
                                              ? AppColors.tealPrimary
                                              : AppColors.slate400,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                addr.label,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.slate900,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                addr.address,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  height: 1.45,
                                                  color: AppColors.slate500,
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
                            );
                          }),
                        )
                      else
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.slate200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Current service area',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.slate900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                state.activeDraftAddress,
                                style: const TextStyle(
                                  fontSize: 12,
                                  height: 1.45,
                                  color: AppColors.slate500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 20),
                      const Text(
                        'Preferred date',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.slate700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: List.generate(
                          LocalFixState.dateOptions.length,
                          (i) {
                            final selected = state.draftDateIndex == i;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(right: i < 2 ? 8 : 0),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () => state.setDraftDateIndex(i),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? AppColors.tealSoft
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.tealPrimary
                                            : AppColors.slate200,
                                      ),
                                    ),
                                    child: Text(
                                      LocalFixState.dateOptions[i],
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        height: 1.45,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: selected
                                            ? AppColors.tealDark
                                            : AppColors.slate500,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Preferred time',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.slate700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 500 ? 4 : 3;
                          final textScale = MediaQuery.textScalerOf(context)
                              .scale(1.0)
                              .clamp(1.0, 2.0);
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: LocalFixState.timeOptions.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: cols,
                                  mainAxisSpacing: 8,
                                  crossAxisSpacing: 8,
                                  mainAxisExtent: 28 + (18 * textScale),
                                ),
                            itemBuilder: (context, i) {
                              final selected = state.draftTimeIndex == i;
                              return InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => state.setDraftTimeIndex(i),
                                child: Container(
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppColors.tealSoft
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: selected
                                          ? AppColors.tealPrimary
                                          : AppColors.slate200,
                                    ),
                                  ),
                                  child: Text(
                                    LocalFixState.timeOptions[i],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: selected
                                          ? AppColors.tealDark
                                          : AppColors.slate700,
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                    if (step == 4) ...[
                      const Text(
                        'Review your request',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Check the details before sending it to $firstName.',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.slate500,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                TechAvatar(initials: tech.initials),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tech.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.slate900,
                                        ),
                                      ),
                                      Text(
                                        '${tech.job} · ${tech.rating} ★',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.slate500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            const Divider(),
                            ReviewRow(
                              label: 'Service',
                              value: state.draftService,
                            ),
                            ReviewRow(
                              label: 'When',
                              value: state.formattedDraftSchedule,
                            ),
                            ReviewRow(
                              label: 'Address',
                              value: state.activeDraftAddress,
                            ),
                            ReviewRow(
                              label: 'Visit estimate',
                              value: tech.price == 'On inspection'
                                  ? 'On inspection'
                                  : 'Starts at ${tech.price}',
                              isLast: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.blue50,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text.rich(
                          TextSpan(
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.5,
                              color: AppColors.blue800,
                            ),
                            children: [
                              TextSpan(
                                text: 'Good to know\n',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              TextSpan(
                                text: "This sends a booking request. You won't be charged until you agree on the final estimate.",
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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
                child: LocalFixButton(
                  label: step < 4
                      ? 'Continue'
                      : (state.bookingBusy
                          ? 'Submitting request…'
                          : 'Submit booking request'),
                  disabled: step == 4 && state.bookingBusy,
                  onPressed: () async {
                    if (step < 4) {
                      state.setBookingStep(step + 1);
                    } else {
                      final ok = await state.submitBooking();
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              state.authError ??
                                  'Unable to submit booking. Please check your connection and try again.',
                            ),
                          ),
                        );
                      }
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
