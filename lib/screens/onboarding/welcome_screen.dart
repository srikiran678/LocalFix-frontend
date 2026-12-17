import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.state});

  final LocalFixState state;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _slide = 0;

  static const _slides = [
    (
      title: 'Trusted help, right nearby.',
      body: 'Discover skilled local professionals, carefully reviewed for quality.',
    ),
    (
      title: 'Book in a few simple taps.',
      body: 'Tell us what you need, choose a time and stay updated throughout.',
    ),
    (
      title: 'Get it done with confidence.',
      body: 'Clear communication, real ratings and support when you need it.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final current = _slides[_slide];
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Column(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Flexible(child: LocalFixLogo(compact: true)),
                    TextButton(
                      onPressed: () => widget.state.go(AppScreen.role),
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.slate500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final artSize = math.min(
                      280.0,
                      math.min(
                        constraints.maxWidth * 0.72,
                        math.max(150.0, constraints.maxHeight * 0.44),
                      ),
                    );
                    return Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: artSize,
                              height: artSize,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: _slide == 0
                                        ? const [
                                            AppColors.tealSoft,
                                            AppColors.tealMint,
                                          ]
                                        : _slide == 1
                                        ? const [
                                            AppColors.blue50,
                                            AppColors.indigoSoft,
                                          ]
                                        : const [
                                            AppColors.emerald50,
                                            AppColors.amber50,
                                          ],
                                  ),
                                  borderRadius: BorderRadius.circular(38),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Positioned(
                                      right: -38,
                                      top: -38,
                                      child: Container(
                                        width: artSize * 0.54,
                                        height: artSize * 0.54,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white.withValues(
                                              alpha: 0.55,
                                            ),
                                            width: 24,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: artSize * 0.56,
                                      height: artSize * 0.56,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.tealDeep
                                                .withValues(alpha: 0.1),
                                            blurRadius: 28,
                                            offset: const Offset(0, 12),
                                          ),
                                        ],
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: AnimatedSwitcher(
                                          duration: const Duration(
                                            milliseconds: 250,
                                          ),
                                          child: _buildSlideArtwork(_slide),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              current.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w700,
                                height: 1.15,
                                letterSpacing: -0.5,
                                color: AppColors.slate900,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 310),
                              child: Text(
                                current.body,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.55,
                                  color: AppColors.slate500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  final active = i == _slide;
                  return GestureDetector(
                    onTap: () => setState(() => _slide = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: active ? 28 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.tealPrimary
                            : AppColors.slate200,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              LocalFixButton(
                label: _slide < 2 ? 'Continue' : 'Get started',
                trailingIcon: Icons.arrow_forward_rounded,
                onPressed: () {
                  if (_slide < 2) {
                    setState(() => _slide++);
                  } else {
                    widget.state.go(AppScreen.role);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSlideArtwork(int slide) {
    if (slide == 0) {
      return Container(
        key: const ValueKey(0),
        width: 156,
        height: 140,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.splashCream,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.slate900.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const LocalFixLogo(),
      );
    }
    if (slide == 1) {
      return Container(
        key: const ValueKey(1),
        width: 112,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.slate900.withValues(alpha: 0.1),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 64,
              height: 12,
              decoration: BoxDecoration(
                color: AppColors.tealMint,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.slate100,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 8),
            FractionallySizedBox(
              widthFactor: 0.75,
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.slate100,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              height: 30,
              decoration: BoxDecoration(
                color: AppColors.tealPrimary,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      key: const ValueKey(2),
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        color: AppColors.tealPrimary,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.tealDeep.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Icon(Icons.check_rounded, size: 48, color: Colors.white),
    );
  }
}
