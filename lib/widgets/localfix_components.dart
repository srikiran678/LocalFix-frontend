import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/localfix_models.dart';
import '../theme/app_theme.dart';

enum LocalFixButtonVariant { primary, outline, soft, danger }

class LocalFixLogo extends StatelessWidget {
  const LocalFixLogo({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (!compact) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SvgPicture.asset(
          'assets/images/localfix-lockup.svg',
          width: 144,
          height: 112,
          fit: BoxFit.contain,
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SvgPicture.asset(
            'assets/images/localfix-icon.svg',
            width: 36,
            height: 40,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 10),
        const Flexible(
          child: Text(
            'LocalFix',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: AppColors.slate900,
            ),
          ),
        ),
      ],
    );
  }
}

class LocalFixHeader extends StatelessWidget {
  const LocalFixHeader({
    super.key,
    required this.title,
    this.onBack,
    this.right,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? right;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.slate100)),
      ),
      child: Row(
        children: [
          if (onBack != null)
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.chevron_left_rounded, size: 26),
              color: AppColors.slate700,
              tooltip: 'Go back',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
              style: IconButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            )
          else if (title.isNotEmpty)
            const Padding(
              padding: EdgeInsets.only(right: 10),
              child: LocalFixLogo(compact: true),
            ),
          if (onBack != null && title.isNotEmpty) ...[
            const SizedBox(width: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SvgPicture.asset(
                'assets/images/localfix-icon.svg',
                width: 24,
                height: 28,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: title.isNotEmpty
                ? Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate900,
                    ),
                  )
                : const Align(
                    alignment: Alignment.centerLeft,
                    child: LocalFixLogo(compact: true),
                  ),
          ),
          ?right,
        ],
      ),
    );
  }
}

class LocalFixButton extends StatelessWidget {
  const LocalFixButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = LocalFixButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.disabled = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final LocalFixButtonVariant variant;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = !disabled && onPressed != null;

    Color bg;
    Color fg;
    BorderSide side = BorderSide.none;

    switch (variant) {
      case LocalFixButtonVariant.primary:
        bg = AppColors.tealPrimary;
        fg = Colors.white;
      case LocalFixButtonVariant.outline:
        bg = Colors.white;
        fg = AppColors.slate800;
        side = const BorderSide(color: AppColors.slate200);
      case LocalFixButtonVariant.soft:
        bg = AppColors.tealSoft;
        fg = AppColors.tealDark;
      case LocalFixButtonVariant.danger:
        bg = AppColors.red50;
        fg = AppColors.red700;
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: double.infinity, minHeight: 48),
      child: Opacity(
        opacity: isEnabled ? 1 : 0.5,
        child: Material(
          color: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: side,
          ),
          elevation: variant == LocalFixButtonVariant.primary && isEnabled
              ? 1
              : 0,
          shadowColor: AppColors.tealDeep.withValues(alpha: 0.25),
          child: InkWell(
            onTap: isEnabled ? onPressed : null,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 19, color: fg),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                  ),
                  if (trailingIcon != null) ...[
                    const SizedBox(width: 8),
                    Icon(trailingIcon, size: 18, color: fg),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LocalFixBottomNav extends StatelessWidget {
  const LocalFixBottomNav({
    super.key,
    required this.active,
    required this.isTech,
    required this.onSelect,
    this.requestsBadgeCount = 0,
    this.unreadAlertsCount = 0,
  });

  final AppScreen active;
  final bool isTech;
  final ValueChanged<AppScreen> onSelect;
  final int requestsBadgeCount;
  final int unreadAlertsCount;

  @override
  Widget build(BuildContext context) {
    final items = isTech
        ? const [
            (
              label: 'Dashboard',
              icon: Icons.home_outlined,
              screen: AppScreen.techDashboard,
            ),
            (
              label: 'Requests',
              icon: Icons.notifications_none_rounded,
              screen: AppScreen.requests,
            ),
            (
              label: 'My Jobs',
              icon: Icons.work_outline_rounded,
              screen: AppScreen.jobs,
            ),
            (
              label: 'Alerts',
              icon: Icons.mail_outline_rounded,
              screen: AppScreen.notifications,
            ),
            (
              label: 'Profile',
              icon: Icons.person_outline_rounded,
              screen: AppScreen.profile,
            ),
          ]
        : const [
            (label: 'Home', icon: Icons.home_outlined, screen: AppScreen.home),
            (
              label: 'Services',
              icon: Icons.search_rounded,
              screen: AppScreen.services,
            ),
            (
              label: 'Bookings',
              icon: Icons.calendar_today_outlined,
              screen: AppScreen.bookings,
            ),
            (
              label: 'Alerts',
              icon: Icons.notifications_none_rounded,
              screen: AppScreen.notifications,
            ),
            (
              label: 'Profile',
              icon: Icons.person_outline_rounded,
              screen: AppScreen.profile,
            ),
          ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.slate900.withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 68),
          child: Row(
            children: items.map((item) {
              final bool isSelected = active == item.screen;
              final bool showDot =
                  (item.label == 'Requests' && requestsBadgeCount > 0) ||
                  (item.label == 'Alerts' && unreadAlertsCount > 0);
              return Expanded(
                child: InkWell(
                  onTap: () => onSelect(item.screen),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.tealSoft
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                item.icon,
                                size: 21,
                                color: isSelected
                                    ? AppColors.tealPrimary
                                    : AppColors.slate400,
                              ),
                            ),
                            if (showDot)
                              Positioned(
                                right: 2,
                                top: 0,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: AppColors.red600,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? AppColors.tealPrimary
                                : AppColors.slate400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class TechAvatar extends StatelessWidget {
  const TechAvatar({
    super.key,
    required this.initials,
    this.large = false,
    this.avatarUrl,
  });

  final String initials;
  final bool large;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final double size = large ? 96 : 48;
    final radius = BorderRadius.circular(large ? 28 : 16);
    final url = avatarUrl?.trim() ?? '';
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.tealMint, Color(0xFFECFEFF)],
        ),
      ),
      child: url.isNotEmpty
          ? Image.network(
              url,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Text(
                initials,
                style: TextStyle(
                  fontSize: large ? 25 : 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.tealDark,
                ),
              ),
            )
          : Text(
              initials,
              style: TextStyle(
                fontSize: large ? 25 : 14,
                fontWeight: FontWeight.w800,
                color: AppColors.tealDark,
              ),
            ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.text,
    this.tone = BadgeTone.teal,
  });

  final String text;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (tone) {
      case BadgeTone.teal:
        bg = AppColors.tealSoft;
        fg = AppColors.tealPrimary;
      case BadgeTone.green:
        bg = AppColors.green50;
        fg = AppColors.green700;
      case BadgeTone.amber:
        bg = AppColors.amber50;
        fg = AppColors.amber700;
      case BadgeTone.red:
        bg = AppColors.red50;
        fg = AppColors.red700;
      case BadgeTone.slate:
        bg = AppColors.slate100;
        fg = AppColors.slate600;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

class RatingDisplay extends StatelessWidget {
  const RatingDisplay({super.key, required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 15, color: AppColors.amber400),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.slate700,
          ),
        ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.slate900,
            ),
          ),
        ),
        if (action != null && onAction != null) ...[
          const SizedBox(width: 8),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              action!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.tealPrimary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class SearchBarButton extends StatelessWidget {
  const SearchBarButton({
    super.key,
    required this.placeholder,
    required this.onTap,
  });

  final String placeholder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.slate200),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.search_rounded,
                size: 20,
                color: AppColors.slate400,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  placeholder,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.slate400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SearchInputBar extends StatelessWidget {
  const SearchInputBar({
    super.key,
    required this.placeholder,
    required this.value,
    required this.onChanged,
  });

  final String placeholder;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 20, color: AppColors.slate400),
          const SizedBox(width: 10),
          Expanded(
            child: TextFormField(
              initialValue: value,
              onChanged: onChanged,
              style: const TextStyle(fontSize: 14, color: AppColors.slate900),
              decoration: InputDecoration(
                hintText: placeholder,
                hintStyle: const TextStyle(
                  fontSize: 14,
                  color: AppColors.slate400,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.slate900.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class ReviewRow extends StatelessWidget {
  const ReviewRow({
    super.key,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: 12, bottom: isLast ? 0 : 12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: AppColors.slate100)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.slate500),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.slate800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FormInputField extends StatelessWidget {
  const FormInputField({
    super.key,
    required this.label,
    this.initialValue,
    this.controller,
    this.hint,
    this.keyboardType,
    this.onChanged,
    this.maxLines = 1,
  });

  final String label;
  final String? initialValue;
  final TextEditingController? controller;
  final String? hint;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 18),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.slate700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: maxLines > 1 ? 12 : 4,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.slate200),
          ),
          child: TextFormField(
            controller: controller,
            initialValue: controller == null ? initialValue : null,
            keyboardType: keyboardType,
            maxLines: maxLines,
            onChanged: onChanged,
            style: const TextStyle(fontSize: 14, color: AppColors.slate900),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontSize: 14,
                color: AppColors.slate400,
              ),
              border: InputBorder.none,
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }
}

class ToggleRow extends StatelessWidget {
  const ToggleRow({
    super.key,
    required this.title,
    required this.body,
    required this.value,
    required this.onChanged,
    this.showBorder = true,
  });

  final String title;
  final String body;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: showBorder
            ? const Border(bottom: BorderSide(color: AppColors.slate100))
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: AppColors.slate500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.tealPrimary,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: AppColors.slate200,
            trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
          ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.body,
    this.icon = Icons.calendar_today_outlined,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.slate100,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: AppColors.slate400),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.slate900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                height: 1.5,
                color: AppColors.slate500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SplashLoader extends StatefulWidget {
  const SplashLoader({super.key});

  @override
  State<SplashLoader> createState() => _SplashLoaderState();
}

class _SplashLoaderState extends State<SplashLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppColors.splashCream,
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final double scale = 0.85 + (_controller.value * 0.35);
              final double opacity = (1.0 - _controller.value).clamp(0.0, 0.65);
              return Stack(
                alignment: Alignment.center,
                children: [
                  Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 176,
                      height: 176,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(38),
                        border: Border.all(
                          color: AppColors.tealPrimary.withValues(
                            alpha: opacity,
                          ),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  child!,
                ],
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: SvgPicture.asset(
                'assets/images/localfix-logo.svg',
                width: 176,
                height: 176,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'RELIABLE HELP, CLOSE TO HOME',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 2.2,
              color: AppColors.slate500,
            ),
          ),
          const SizedBox(height: 36),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  final phase = (_controller.value - index * 0.16) % 1.0;
                  final dy = phase < 0.5
                      ? -4 * (1 - (phase * 2 - 0.5).abs() * 2)
                      : 0.0;
                  return Transform.translate(
                    offset: Offset(0, dy.clamp(-5.0, 0.0)),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: AppColors.tealPrimary.withValues(
                          alpha: phase < 0.5 ? 1.0 : 0.4,
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                }),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background.withValues(alpha: 0.85),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: AppColors.slate900.withValues(alpha: 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SvgPicture.asset(
                'assets/images/localfix-icon.svg',
                width: 36,
                height: 40,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Finding the best match…',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.slate600,
            ),
          ),
        ],
      ),
    );
  }
}

void showContactActionSheet(
  BuildContext context, {
  required String name,
  required String phone,
  String subtitle = 'LocalFix verified contact',
}) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      final cleanPhone = phone.trim();
      final hasPhone = cleanPhone.isNotEmpty;
      return SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.slate200,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Contact $name',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slate900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                hasPhone
                    ? '$subtitle · $cleanPhone'
                    : '$subtitle · Phone not shared yet',
                style: const TextStyle(fontSize: 12, color: AppColors.slate500),
              ),
              const SizedBox(height: 18),
              LocalFixButton(
                label: hasPhone ? 'Call $cleanPhone' : 'Phone unavailable',
                icon: Icons.phone_outlined,
                disabled: !hasPhone,
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Calling $name ($cleanPhone)…')),
                  );
                },
              ),
              if (hasPhone) ...[
                const SizedBox(height: 10),
                LocalFixButton(
                  label: 'Copy phone number',
                  variant: LocalFixButtonVariant.outline,
                  icon: Icons.copy_rounded,
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: cleanPhone));
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Copied $cleanPhone to clipboard'),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
        ),
      );
    },
  );
}
