import 'package:flutter/material.dart';

import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';

class TechRegisterScreen extends StatefulWidget {
  const TechRegisterScreen({super.key, required this.state});

  final LocalFixState state;

  @override
  State<TechRegisterScreen> createState() => _TechRegisterScreenState();
}

class _TechRegisterScreenState extends State<TechRegisterScreen> {
  int _step = 1;
  bool _photoUploaded = false;
  bool _workPhotosUploaded = false;

  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _serviceCtrl;
  late final TextEditingController _expCtrl;
  late final TextEditingController _skillsCtrl;
  late final TextEditingController _bioCtrl;
  late final TextEditingController _areaCtrl;
  late final TextEditingController _hoursCtrl;
  late final TextEditingController _priceCtrl;

  @override
  void initState() {
    super.initState();
    final s = widget.state;
    _nameCtrl = TextEditingController(text: s.techName);
    _phoneCtrl = TextEditingController(text: s.techPhone);
    _emailCtrl = TextEditingController(text: s.techEmail);
    _serviceCtrl = TextEditingController(text: s.techPrimaryService);
    _expCtrl = TextEditingController(text: s.techExperience);
    _skillsCtrl = TextEditingController(text: s.techSkills);
    _bioCtrl = TextEditingController(text: s.techBio);
    _areaCtrl = TextEditingController(text: s.techArea);
    _hoursCtrl = TextEditingController(text: s.techHours);
    _priceCtrl = TextEditingController(text: s.techVisitPrice);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _serviceCtrl.dispose();
    _expCtrl.dispose();
    _skillsCtrl.dispose();
    _bioCtrl.dispose();
    _areaCtrl.dispose();
    _hoursCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveDraft() {
    return widget.state.updateTechProfile(
      name: _nameCtrl.text,
      phone: _phoneCtrl.text,
      email: _emailCtrl.text,
      service: _serviceCtrl.text,
      experience: _expCtrl.text,
      skills: _skillsCtrl.text,
      bio: _bioCtrl.text,
      area: _areaCtrl.text,
      hours: _hoursCtrl.text,
      price: _priceCtrl.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LocalFixHeader(
              title: _step == 1
                  ? 'Create professional profile'
                  : 'Professional details',
              onBack: () {
                if (_step == 2) {
                  setState(() => _step = 1);
                } else {
                  widget.state.go(AppScreen.role);
                }
              },
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'STEP $_step OF 2',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.tealPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _step == 1
                          ? 'Tell us about yourself'
                          : 'Show customers your expertise',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slate900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _step == 1
                          ? 'Use accurate details so we can review your profile.'
                          : 'These details help customers understand your services.',
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: AppColors.slate500,
                      ),
                    ),
                    if (_step == 1) ...[
                      const SizedBox(height: 20),
                      const Text(
                        'Profile photo',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.slate700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () async {
                          final ok = await widget.state
                              .pickAndUploadTechAvatar();
                          if (ok && mounted) {
                            setState(() => _photoUploaded = true);
                          }
                        },
                        child: Row(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: _photoUploaded
                                    ? AppColors.tealSoft
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: _photoUploaded
                                      ? AppColors.tealPrimary
                                      : AppColors.slate300,
                                ),
                              ),
                              child: Icon(
                                _photoUploaded
                                    ? Icons.check_rounded
                                    : Icons.camera_alt_outlined,
                                color: _photoUploaded
                                    ? AppColors.tealPrimary
                                    : AppColors.slate400,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _photoUploaded
                                        ? 'Profile photo selected'
                                        : 'Upload a clear photo',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.tealPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  const Text(
                                    'JPG or PNG, max 5 MB',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.slate400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      FormInputField(label: 'Full name', controller: _nameCtrl),
                      FormInputField(
                        label: 'Phone number',
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                      ),
                      FormInputField(
                        label: 'Email (optional)',
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      FormInputField(
                        label: 'Primary service',
                        controller: _serviceCtrl,
                      ),
                      FormInputField(
                        label: 'Years of experience',
                        controller: _expCtrl,
                      ),
                    ] else ...[
                      FormInputField(label: 'Skills', controller: _skillsCtrl),
                      FormInputField(
                        label: 'Service description',
                        controller: _bioCtrl,
                        maxLines: 4,
                      ),
                      FormInputField(
                        label: 'Service area',
                        controller: _areaCtrl,
                      ),
                      const SizedBox(height: 10),
                      LocalFixButton(
                        label: widget.state.detectingLocation
                            ? 'Detecting & marking GPS…'
                            : 'Pin my current GPS location',
                        variant: LocalFixButtonVariant.soft,
                        icon: Icons.my_location_rounded,
                        disabled: widget.state.detectingLocation,
                        onPressed: () async {
                          final ok = await widget.state
                              .detectAndUseCurrentLocation();
                          if (!context.mounted) return;
                          if (ok) {
                            _areaCtrl.text = widget.state.area;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Marked service location: ${widget.state.locationSummary}',
                                ),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  widget.state.locationError ??
                                      'Enable device location or type your area above.',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                      FormInputField(
                        label: 'Working hours',
                        controller: _hoursCtrl,
                      ),
                      FormInputField(
                        label: 'Visit price preference',
                        controller: _priceCtrl,
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Previous work photos',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.slate700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          final ok = await widget.state
                              .pickAndUploadTechWorkPhotos();
                          if (ok && mounted) {
                            setState(() => _workPhotosUploaded = true);
                          } else if (mounted) {
                            messenger.showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Work photo not selected or upload skipped.',
                                ),
                              ),
                            );
                          }
                        },
                        child: Container(
                          height: 80,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: _workPhotosUploaded
                                ? AppColors.tealSoft
                                : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: _workPhotosUploaded
                                  ? AppColors.tealPrimary
                                  : AppColors.slate300,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _workPhotosUploaded
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.camera_alt_outlined,
                                size: 18,
                                color: AppColors.tealPrimary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _workPhotosUploaded
                                    ? '2 work photos attached'
                                    : 'Upload work photos',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.tealPrimary,
                                ),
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
                  label: _step == 1 ? 'Continue' : 'Continue to verification',
                  onPressed: () async {
                    if (_step == 1) {
                      setState(() => _step = 2);
                    } else {
                      await _saveDraft();
                      if (mounted) {
                        widget.state.go(AppScreen.verification);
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
