import 'package:flutter/material.dart';

import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.state});

  final LocalFixState state;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  int _rating = 0;
  bool _submitted = false;
  final Set<String> _selectedTags = {};
  final TextEditingController _commentController = TextEditingController();

  static const _ratingLabels = [
    '',
    'Poor',
    'Fair',
    'Good',
    'Very good',
    'Excellent',
  ];

  static const _tags = [
    'Quality work',
    'On time',
    'Good communication',
    'Fair pricing',
  ];

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tech = widget.state.selectedTechnician;

    if (_submitted) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const LocalFixLogo(compact: true),
                  const SizedBox(height: 32),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      color: AppColors.green50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 38,
                      color: AppColors.green600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Thanks for your feedback',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Your review helps neighbors choose with confidence.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: AppColors.slate500,
                    ),
                  ),
                  const SizedBox(height: 32),
                  LocalFixButton(
                    label: 'Back to bookings',
                    onPressed: () => widget.state.go(AppScreen.bookings),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LocalFixHeader(
              title: 'Rate your service',
              onBack: () => widget.state.go(AppScreen.bookings),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          TechAvatar(
                            initials:
                                widget.state.reviewingBooking?.technicianInitials ??
                                    tech.initials,
                            large: true,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            widget.state.reviewingBooking?.technicianName ??
                                tech.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.slate900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${widget.state.reviewingBooking?.serviceName ?? widget.state.draftService} · Completed',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.slate500,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            alignment: WrapAlignment.center,
                            children: List.generate(5, (index) {
                              final star = index + 1;
                              final filled = star <= _rating;
                              return IconButton(
                                onPressed: () => setState(() => _rating = star),
                                padding: const EdgeInsets.all(6),
                                constraints: const BoxConstraints(
                                  minWidth: 42,
                                  minHeight: 42,
                                ),
                                icon: Icon(
                                  Icons.star_rounded,
                                  size: 34,
                                  color: filled
                                      ? AppColors.amber400
                                      : AppColors.slate200,
                                ),
                                tooltip: '$star stars',
                              );
                            }),
                          ),
                          Text(
                            _rating == 0
                                ? 'Tap to rate'
                                : _ratingLabels[_rating],
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.slate500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'What went well?',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _tags.map((tag) {
                        final active = _selectedTags.contains(tag);
                        return FilterChip(
                          label: Text(tag),
                          selected: active,
                          showCheckmark: false,
                          backgroundColor: Colors.white,
                          selectedColor: AppColors.tealSoft,
                          side: BorderSide(
                            color: active
                                ? AppColors.tealPrimary
                                : AppColors.slate200,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: active
                                ? AppColors.tealPrimary
                                : AppColors.slate600,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedTags.add(tag);
                              } else {
                                _selectedTags.remove(tag);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    FormInputField(
                      label: 'Write a review (optional)',
                      controller: _commentController,
                      hint: 'Share details without including private information.',
                      maxLines: 4,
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
                child: LocalFixButton(
                  label: 'Submit review',
                  disabled: _rating == 0,
                  onPressed: () {
                    widget.state.submitReview(
                      rating: _rating,
                      comment: _commentController.text,
                      tags: _selectedTags.toList(),
                    );
                    setState(() => _submitted = true);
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
