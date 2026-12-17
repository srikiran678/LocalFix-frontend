import 'package:flutter/material.dart';

import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';

class VerificationScreen extends StatelessWidget {
  const VerificationScreen({super.key, required this.state});

  final LocalFixState state;

  @override
  Widget build(BuildContext context) {
    if (state.verificationSubmitted) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const LocalFixLogo(compact: true),
                        const SizedBox(height: 24),
                        Container(
                          width: 88,
                          height: 88,
                          decoration: const BoxDecoration(
                            color: AppColors.amber50,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.access_time_rounded,
                            size: 40,
                            color: AppColors.amber600,
                          ),
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'Your profile is under review',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate900,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          "We usually complete reviews within 2–3 business days. We'll notify you if more information is needed.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.55,
                            color: AppColors.slate500,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.slate50,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Column(
                            children: [
                              ReviewRow(
                                label: 'Profile details',
                                value: 'Submitted',
                              ),
                              ReviewRow(
                                label: 'Identity check',
                                value: 'Under review',
                              ),
                              ReviewRow(
                                label: 'Address check',
                                value: 'Under review',
                              ),
                              ReviewRow(
                                label: 'Police verification',
                                value: 'Not submitted',
                                isLast: true,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.blue50,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Text(
                            'Identity verification confirms document validity. It does not represent criminal-record or police clearance.',
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.5,
                              color: AppColors.blue800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                LocalFixButton(
                  label: 'View dashboard preview',
                  onPressed: () => state.go(AppScreen.techDashboard),
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () => showContactActionSheet(
                    context,
                    name: 'Partner Support',
                    phone: '+91 800 123 4567',
                  ),
                  child: const Text(
                    'Contact support',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.tealPrimary,
                    ),
                  ),
                ),
              ],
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
              title: 'Verification',
              onBack: () => state.go(AppScreen.techRegister),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.tealDark,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 30,
                          color: Colors.white,
                        ),
                        SizedBox(height: 14),
                        Text(
                          'Build trust with customers',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'We securely review your information before displaying an approved badge.',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: AppColors.tealLightText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'REQUIRED CHECKS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: AppColors.slate400,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...state.verificationChecks.map(
                    (check) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            state.uploadVerificationCheck(check.id);
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  behavior: SnackBarBehavior.floating,
                                  margin: const EdgeInsets.fromLTRB(
                                    16,
                                    0,
                                    16,
                                    88,
                                  ),
                                  duration: const Duration(seconds: 2),
                                  content: Text('${check.title} uploaded'),
                                ),
                              );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.slate50,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.verified_user_outlined,
                                    size: 19,
                                    color: AppColors.slate500,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        check.title,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.slate900,
                                        ),
                                      ),
                                      Text(
                                        check.subtitle,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.slate500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 112),
                                  child: StatusBadge(
                                    text: check.statusLabel,
                                    tone: check.tone,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 18,
                                  color: AppColors.slate300,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.slate200),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: state.verificationConsent,
                          activeColor: AppColors.tealPrimary,
                          onChanged: (v) =>
                              state.setVerificationConsent(v ?? false),
                        ),
                        const Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Text(
                              'I consent to LocalFix securely processing these documents for verification.',
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.5,
                                color: AppColors.slate600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              color: Colors.white,
              child: SafeArea(
                top: false,
                child: LocalFixButton(
                  label: 'Submit for review',
                  disabled: !state.verificationConsent,
                  onPressed: () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    state.submitVerification();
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
