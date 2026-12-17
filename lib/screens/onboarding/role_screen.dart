import 'package:flutter/material.dart';

import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';

class RoleScreen extends StatelessWidget {
  const RoleScreen({super.key, required this.state});

  final LocalFixState state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.card(context),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 48).clamp(0.0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const LocalFixLogo(compact: true),
                        const SizedBox(height: 32),
                        const Text(
                          'LET’S GET STARTED',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                            color: AppColors.tealPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'How will you use\nLocalFix?',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            height: 1.18,
                            letterSpacing: -0.5,
                            color: AppColors.slate900,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Choose your role. You can change this later from your profile.',
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.55,
                            color: AppColors.slate500,
                          ),
                        ),
                        const SizedBox(height: 28),
                        _RoleOptionCard(
                          icon: Icons.person_outline_rounded,
                          iconBg: AppColors.tealMint,
                          iconFg: AppColors.tealPrimary,
                          accentBorder: AppColors.tealBorder.withValues(
                            alpha: 0.65,
                          ),
                          title: 'Continue as Customer',
                          subtitle:
                              'Find, compare and book trusted local professionals.',
                          onTap: () {
                            state.setRole(UserRole.customer);
                            state.go(AppScreen.login);
                          },
                        ),
                        const SizedBox(height: 16),
                        _RoleOptionCard(
                          icon: Icons.handyman_outlined,
                          iconBg: AppColors.orange50,
                          iconFg: AppColors.coralPrimary,
                          accentBorder: const Color(0xFFFDBA74),
                          title: 'Join as Technician',
                          subtitle:
                              'Grow your business and manage service requests.',
                          onTap: () {
                            state.setRole(UserRole.tech);
                            if (state.isLiveMode && !state.isSignedIn) {
                              state.go(AppScreen.login);
                            } else {
                              state.go(AppScreen.techRegister);
                            }
                          },
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.slate50,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            size: 17,
                            color: AppColors.tealPrimary,
                          ),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Your information is private and protected.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.slate500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RoleOptionCard extends StatelessWidget {
  const _RoleOptionCard({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.accentBorder,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final Color accentBorder;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: accentBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, size: 28, color: iconFg),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slate900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: AppColors.slate500,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.slate300,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
