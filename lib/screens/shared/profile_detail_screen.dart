import 'package:flutter/material.dart';

import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';

class ProfileDetailScreen extends StatefulWidget {
  const ProfileDetailScreen({super.key, required this.state});

  final LocalFixState state;

  @override
  State<ProfileDetailScreen> createState() => _ProfileDetailScreenState();
}

class _ProfileDetailScreenState extends State<ProfileDetailScreen> {
  bool _addingAddress = false;
  final TextEditingController _labelCtrl = TextEditingController(text: 'Home');
  final TextEditingController _addrCtrl = TextEditingController();
  late final TextEditingController _addrCityCtrl;
  late final TextEditingController _addrPincodeCtrl;
  late final TextEditingController _upiCtrl;
  late final TextEditingController _techNameCtrl;
  late final TextEditingController _techServiceCtrl;
  late final TextEditingController _techExpCtrl;
  late final TextEditingController _techBioCtrl;
  late final TextEditingController _techAreaCtrl;

  @override
  void initState() {
    super.initState();
    final s = widget.state;
    _upiCtrl = TextEditingController(text: s.savedUpiId);
    _addrCityCtrl = TextEditingController(
      text: s.city.split(',').first.trim().isNotEmpty
          ? s.city.split(',').first.trim()
          : 'Nellore',
    );
    _addrPincodeCtrl = TextEditingController(text: s.postalCode);
    _techNameCtrl = TextEditingController(text: s.techName);
    _techServiceCtrl = TextEditingController(text: s.techPrimaryService);
    _techExpCtrl = TextEditingController(text: s.techExperience);
    _techBioCtrl = TextEditingController(text: s.techBio);
    _techAreaCtrl = TextEditingController(text: s.techArea);
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _addrCtrl.dispose();
    _addrCityCtrl.dispose();
    _addrPincodeCtrl.dispose();
    _upiCtrl.dispose();
    _techNameCtrl.dispose();
    _techServiceCtrl.dispose();
    _techExpCtrl.dispose();
    _techBioCtrl.dispose();
    _techAreaCtrl.dispose();
    super.dispose();
  }

  void _notify(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final section = widget.state.profileSection;
    return Scaffold(
      backgroundColor: AppColors.bg(context),
      body: SafeArea(
        child: Column(
          children: [
            LocalFixHeader(
              title: section,
              onBack: () => widget.state.go(AppScreen.profile),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _buildBody(section),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(String section) {
    switch (section) {
      case 'Saved professionals':
        final saved = widget.state.technicians
            .where((t) => widget.state.savedTechnicianIds.contains(t.id))
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Professionals you save appear here for faster booking.',
              style: TextStyle(fontSize: 12, color: AppColors.slate500),
            ),
            const SizedBox(height: 16),
            if (saved.isEmpty)
              const EmptyState(
                title: 'No saved professionals',
                body: 'Tap the heart icon on any technician profile to save them.',
                icon: Icons.favorite_border_rounded,
              )
            else
              ...saved.map(
                (t) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: AppColors.card(context),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        widget.state.selectTechnician(t.id);
                        widget.state.go(AppScreen.technician);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                TechAvatar(initials: t.initials),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t.name,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.slate900,
                                        ),
                                      ),
                                      Text(
                                        '${t.job} · ${t.rating} ★ · ${t.distance}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.slate500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.favorite_rounded,
                                  color: AppColors.rose500,
                                  size: 20,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Divider(),
                            const SizedBox(height: 10),
                            const Text(
                              'View profile and book again',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.tealPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );

      case 'Saved addresses':
        return Column(
          children: [
            if (widget.state.savedAddresses.isEmpty && !_addingAddress)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: EmptyState(
                  icon: Icons.location_off_outlined,
                  title: 'No saved addresses yet',
                  body:
                      'Add a home or work address so technicians know where to reach you.',
                ),
              ),
            ...widget.state.savedAddresses.map(
              (item) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card(context),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.tealSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: AppColors.tealPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.label,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.slate900,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.address,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.45,
                              color: AppColors.slate500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        widget.state.setLocation(
                          city: item.city,
                          area: item.label,
                          postalCode: item.pincode,
                        );
                        _notify('${item.label} selected');
                      },
                      child: const Text(
                        'Use',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.tealPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove address',
                      onPressed: () async {
                        await widget.state.deleteSavedAddress(item);
                        if (mounted) {
                          _notify('Removed ${item.label}');
                        }
                      },
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: AppColors.slate400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_addingAddress)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card(context),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    FormInputField(
                      label: 'Address label',
                      controller: _labelCtrl,
                      hint: 'e.g. Home, Work',
                    ),
                    FormInputField(
                      label: 'Full address',
                      controller: _addrCtrl,
                      hint: 'House/Flat no, street, landmark',
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: FormInputField(
                            label: 'City',
                            controller: _addrCityCtrl,
                            hint: 'Nellore',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FormInputField(
                            label: 'Pincode',
                            controller: _addrPincodeCtrl,
                            hint: '524003',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    LocalFixButton(
                      label: 'Save address',
                      onPressed: () async {
                        if (_labelCtrl.text.trim().isEmpty ||
                            _addrCtrl.text.trim().isEmpty) {
                          _notify('Enter an address label and street address.');
                          return;
                        }
                        await widget.state.addSavedAddress(
                          label: _labelCtrl.text.trim(),
                          address: _addrCtrl.text.trim(),
                          city: _addrCityCtrl.text.trim().isNotEmpty
                              ? _addrCityCtrl.text.trim()
                              : null,
                          pincode: _addrPincodeCtrl.text.trim().isNotEmpty
                              ? _addrPincodeCtrl.text.trim()
                              : null,
                        );
                        if (!mounted) return;
                        _addrCtrl.clear();
                        setState(() => _addingAddress = false);
                        _notify('Address saved');
                      },
                    ),
                  ],
                ),
              )
            else
              LocalFixButton(
                label: '+ Add new address',
                variant: LocalFixButtonVariant.outline,
                onPressed: () => setState(() => _addingAddress = true),
              ),
          ],
        );

      case 'My reviews':
        if (widget.state.reviews.isEmpty) {
          return const EmptyState(
            icon: Icons.star_outline_rounded,
            title: 'No reviews yet',
            body: 'Reviews you leave after completed bookings appear here.',
          );
        }
        return Column(
          children: widget.state.reviews
              .map(
                (r) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card(context),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          TechAvatar(initials: _initialsFor(r.technicianName)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.technicianName,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.slate900,
                                  ),
                                ),
                                Text(
                                  '${r.serviceName} · ${r.dateLabel}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.slate500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const StatusBadge(
                            text: 'COMPLETED',
                            tone: BadgeTone.green,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: List.generate(
                          r.rating,
                          (_) => const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: AppColors.amber400,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        r.comment,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: AppColors.slate600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () => widget.state.go(AppScreen.review),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Edit review',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.tealPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        );

      case 'Payment methods':
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card(context),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.blue50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      '₹',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.blue600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pay after service',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate900,
                          ),
                        ),
                        Text(
                          'Cash or UPI directly to the professional',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.slate500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const StatusBadge(text: 'DEFAULT'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card(context),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Add UPI ID',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slate700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: AppColors.slate200),
                    ),
                    child: TextField(
                      controller: _upiCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'name@bank',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  LocalFixButton(
                    label: 'Save UPI ID',
                    disabled: !_upiCtrl.text.contains('@'),
                    onPressed: () {
                      widget.state.saveUpiId(_upiCtrl.text);
                      _notify('UPI ID saved');
                    },
                  ),
                  if (widget.state.savedUpiId.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Center(
                      child: Text(
                        'Saved UPI: ${widget.state.savedUpiId}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.green600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );

      case 'Notification preferences':
        final notifGranted = widget.state.notificationPermissionGranted;
        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: notifGranted
                    ? AppColors.softTealBg(context)
                    : AppColors.card(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: notifGranted
                      ? AppColors.tealBorder
                      : AppColors.amber400.withValues(alpha: 0.6),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        notifGranted
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_paused_outlined,
                        color: notifGranted
                            ? AppColors.accentTeal(context)
                            : AppColors.amber600,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          notifGranted
                              ? 'Device notifications are enabled'
                              : 'Allow notification permission',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink(context),
                          ),
                        ),
                      ),
                      StatusBadge(
                        text: notifGranted ? 'ALLOWED' : 'ACTION NEEDED',
                        tone: notifGranted ? BadgeTone.green : BadgeTone.amber,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    notifGranted
                        ? 'You will receive timely updates for booking approvals, technician arrival ETA, and verification notices.'
                        : 'Enable notifications so LocalFix can alert you immediately when a technician accepts your request, heads your way, or completes a job.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: AppColors.muted(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  LocalFixButton(
                    label: notifGranted
                        ? 'Manage system notification settings'
                        : 'Allow notifications now',
                    icon: notifGranted
                        ? Icons.settings_outlined
                        : Icons.notifications_active_outlined,
                    variant: notifGranted
                        ? LocalFixButtonVariant.outline
                        : LocalFixButtonVariant.primary,
                    onPressed: () async {
                      if (notifGranted) {
                        await widget.state.openSystemNotificationSettings();
                      } else {
                        final granted =
                            await widget.state.requestNotificationPermission();
                        if (!mounted) return;
                        _notify(
                          granted
                              ? 'Notifications enabled!'
                              : 'Permission denied. Opening system settings may be required.',
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.card(context),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  ToggleRow(
                    title: 'Booking updates',
                    body: 'Requests, acceptance, arrival and completion',
                    value: widget.state.prefBookingUpdates,
                    onChanged: (_) => widget.state.togglePrefBookingUpdates(),
                  ),
                  ToggleRow(
                    title: 'Messages and calls',
                    body: 'Communication from your matched professional',
                    value: widget.state.prefMessages,
                    onChanged: (_) => widget.state.togglePrefMessages(),
                  ),
                  ToggleRow(
                    title: 'Offers and tips',
                    body: 'Helpful service reminders and local offers',
                    value: widget.state.prefOffers,
                    onChanged: (_) => widget.state.togglePrefOffers(),
                  ),
                  ToggleRow(
                    title: 'Account and security',
                    body: 'Important sign-in and privacy alerts',
                    value: widget.state.prefSecurity,
                    onChanged: (_) => widget.state.togglePrefSecurity(),
                    showBorder: false,
                  ),
                ],
              ),
            ),
          ],
        );

      case 'Help & support':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _SupportActionCard(
                    icon: Icons.phone_outlined,
                    label: 'Call support',
                    onTap: () => showContactActionSheet(
                      context,
                      name: 'LocalFix Support',
                      phone: '+91 800 123 4567',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SupportActionCard(
                    icon: Icons.mail_outline_rounded,
                    label: 'Message us',
                    onTap: () => _showSupportMessageSheet(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const SectionTitle(title: 'Frequently asked questions'),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: AppColors.card(context),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _FaqTile(
                    question: 'How do bookings work?',
                    answer:
                        'Select a verified technician, describe the problem, and choose a preferred slot. The technician accepts or proposes an update, and you pay only after agreeing on the final scope.',
                  ),
                  Divider(height: 1, color: AppColors.slate100),
                  _FaqTile(
                    question: 'How are professionals approved?',
                    answer:
                        'Technicians submit government ID, address proof, and trade credentials. Only admin-approved technicians appear in live search results.',
                  ),
                  Divider(height: 1, color: AppColors.slate100),
                  _FaqTile(
                    question: 'How do I cancel a booking?',
                    answer:
                        'Open My Bookings, pick your upcoming booking, and tap Cancel booking before the technician starts work.',
                  ),
                  Divider(height: 1, color: AppColors.slate100),
                  _FaqTile(
                    question: 'How do I report an issue?',
                    answer:
                        'Open Trust & Safety from your Profile or contact LocalFix Support above with your booking number.',
                  ),
                ],
              ),
            ),
          ],
        );

      case 'Privacy & security':
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.card(context),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  ToggleRow(
                    title: 'Location access',
                    body: 'Used only to show nearby services',
                    value: widget.state.privacyLocation,
                    onChanged: (_) => widget.state.togglePrivacyLocation(),
                  ),
                  ToggleRow(
                    title: 'Profile visibility',
                    body: widget.state.isTech
                        ? 'Show approved profile to customers'
                        : 'Share your name only after booking',
                    value: widget.state.privacyProfileVisibility,
                    onChanged: (_) => widget.state.togglePrivacyVisibility(),
                  ),
                  ToggleRow(
                    title: 'Personalized suggestions',
                    body: 'Use booking history for relevant services',
                    value: widget.state.privacyPersonalized,
                    onChanged: (_) => widget.state.togglePrivacyPersonalized(),
                    showBorder: false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            LocalFixButton(
              label: 'Download my data',
              variant: LocalFixButtonVariant.outline,
              onPressed: _showDataExportSheet,
            ),
            const SizedBox(height: 12),
            LocalFixButton(
              label: 'Request account deletion',
              variant: LocalFixButtonVariant.danger,
              onPressed: _confirmAccountDeletion,
            ),
          ],
        );

      case 'Edit professional profile':
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card(context),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              FormInputField(
                label: 'Professional name',
                controller: _techNameCtrl,
              ),
              FormInputField(
                label: 'Primary service',
                controller: _techServiceCtrl,
              ),
              FormInputField(label: 'Experience', controller: _techExpCtrl),
              FormInputField(
                label: 'Service description',
                controller: _techBioCtrl,
                maxLines: 3,
              ),
              const SizedBox(height: 18),
              LocalFixButton(
                label: 'Save changes',
                onPressed: () {
                  widget.state.updateTechProfile(
                    name: _techNameCtrl.text,
                    service: _techServiceCtrl.text,
                    experience: _techExpCtrl.text,
                    bio: _techBioCtrl.text,
                  );
                  _notify('Profile changes saved');
                },
              ),
            ],
          ),
        );

      case 'Availability & service areas':
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.card(context),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  ToggleRow(
                    title: 'Accept new requests',
                    body: 'Customers can send you booking requests',
                    value: widget.state.techAvailable,
                    onChanged: (_) => widget.state.toggleTechAvailable(),
                  ),
                  ToggleRow(
                    title: 'Monday – Saturday',
                    body: '8:00 AM to 7:00 PM',
                    value: widget.state.techWorkDaysMonSat,
                    onChanged: (_) => widget.state.toggleTechWorkDaysMonSat(),
                  ),
                  ToggleRow(
                    title: 'Sunday',
                    body: widget.state.techWorkDaySun
                        ? 'Available'
                        : 'Unavailable',
                    value: widget.state.techWorkDaySun,
                    onChanged: (_) => widget.state.toggleTechWorkDaySun(),
                    showBorder: false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card(context),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  FormInputField(
                    label: 'Primary service area',
                    controller: _techAreaCtrl,
                  ),
                  const SizedBox(height: 12),
                  LocalFixButton(
                    label: widget.state.detectingLocation
                        ? 'Detecting live GPS...'
                        : 'Pin my current GPS location',
                    variant: LocalFixButtonVariant.outline,
                    icon: Icons.my_location_rounded,
                    disabled: widget.state.detectingLocation,
                    onPressed: () async {
                      final ok =
                          await widget.state.detectAndUseCurrentLocation();
                      if (!mounted) return;
                      if (ok) {
                        _techAreaCtrl.text = widget.state.area;
                        _notify(
                          'Pinned live GPS (${widget.state.userLocation.latitude.toStringAsFixed(4)}, ${widget.state.userLocation.longitude.toStringAsFixed(4)})',
                        );
                      } else {
                        _notify(
                          widget.state.locationError ??
                              'Could not detect GPS location.',
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  LocalFixButton(
                    label: 'Update availability',
                    onPressed: () {
                      widget.state.updateTechProfile(area: _techAreaCtrl.text);
                      _notify('Availability updated');
                    },
                  ),
                ],
              ),
            ),
          ],
        );

      case 'Verification documents':
      default:
        final docs = widget.state.verificationChecks;
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.card(context),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: docs
                    .asMap()
                    .entries
                    .map(
                      (entry) => InkWell(
                        onTap: () async {
                          await widget.state.uploadVerificationCheck(
                            entry.value.id,
                          );
                          if (!mounted) return;
                          _notify(
                            widget.state.authError ??
                                'Updated ${entry.value.title}',
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            border: entry.key < docs.length - 1
                                ? const Border(
                                    bottom: BorderSide(
                                      color: AppColors.slate100,
                                    ),
                                  )
                                : null,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.value.title,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.slate900,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      entry.value.subtitle,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.slate400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              StatusBadge(
                                text: entry.value.statusLabel,
                                tone: entry.value.tone,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.blue50,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Approved identity details are locked. Tap any item or use the button below to upload a replacement document.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: AppColors.blue800,
                ),
              ),
            ),
            const SizedBox(height: 16),
            LocalFixButton(
              label: 'Upload requested document',
              variant: LocalFixButtonVariant.outline,
              onPressed: () async {
                final pending = docs.where(
                  (d) => d.statusLabel == 'Not Submitted',
                );
                final target =
                    pending.isNotEmpty ? pending.first : docs.first;
                await widget.state.uploadVerificationCheck(target.id);
                if (!mounted) return;
                _notify(
                  widget.state.authError ??
                      'Document submitted for ${target.title}',
                );
              },
            ),
          ],
        );
    }
  }

  void _showSupportMessageSheet() {
    final subjectCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card(context),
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
            const Text(
              'Message LocalFix Support',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.slate900,
              ),
            ),
            const SizedBox(height: 12),
            FormInputField(
              label: 'Topic',
              controller: subjectCtrl,
              hint: 'e.g. Booking update or account question',
            ),
            FormInputField(
              label: 'Message',
              controller: msgCtrl,
              hint: 'Describe how we can help...',
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            LocalFixButton(
              label: 'Send message',
              onPressed: () {
                if (msgCtrl.text.trim().isEmpty) {
                  _notify('Please enter your message first.');
                  return;
                }
                Navigator.pop(sheetCtx);
                _notify('Support message sent. We will respond shortly.');
              },
            ),
          ],
        ),
        ),
        ),
      ),
    ).whenComplete(() {
      subjectCtrl.dispose();
      msgCtrl.dispose();
    });
  }

  void _showDataExportSheet() {
    final s = widget.state;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            const Text(
              'Account data summary',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.slate900,
              ),
            ),
            const SizedBox(height: 12),
            ReviewRow(
              label: 'Name',
              value: s.isTech ? s.techName : s.customerDisplayName,
            ),
            ReviewRow(label: 'City / Area', value: '${s.area}, ${s.city}'),
            ReviewRow(
              label: 'Saved addresses',
              value: '${s.savedAddresses.length}',
            ),
            ReviewRow(
              label: 'Bookings',
              value: '${s.bookings.length}',
            ),
            ReviewRow(
              label: 'Notifications',
              value: '${s.activeNotifications.length}',
              isLast: true,
            ),
            const SizedBox(height: 16),
            LocalFixButton(
              label: 'Close',
              onPressed: () => Navigator.pop(sheetCtx),
            ),
          ],
        ),
        ),
        ),
      ),
    );
  }

  void _confirmAccountDeletion() {
    showDialog<void>(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: const Text('Request account deletion?'),
        content: const Text(
          'Your account deletion request will be queued and you will be signed out of this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dlgCtx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dlgCtx);
              await widget.state.signOut();
              if (mounted) {
                _notify('Deletion request recorded and signed out.');
              }
            },
            child: const Text(
              'Confirm',
              style: TextStyle(color: AppColors.red600),
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportActionCard extends StatelessWidget {
  const _SupportActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.softTealBg(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: AppColors.accentTeal(context)),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({
    required this.question,
    required this.answer,
  });

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        iconColor: AppColors.slate400,
        collapsedIconColor: AppColors.slate300,
        title: Text(
          question,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.ink(context),
          ),
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              answer,
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: AppColors.muted(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _initialsFor(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty || parts.first.isEmpty) return 'LF';
  if (parts.length == 1) {
    return parts.first
        .substring(0, parts.first.length.clamp(0, 2))
        .toUpperCase();
  }
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}
