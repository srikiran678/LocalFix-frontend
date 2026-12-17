import 'package:flutter/material.dart';

import '../core/location/location_service.dart';
import '../models/localfix_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'localfix_components.dart';

/// Shared map marker showing the user's detected or manually pinned location.
class UserLocationPinMarker extends StatelessWidget {
  const UserLocationPinMarker({
    super.key,
    required this.label,
    this.isLive = false,
  });

  final String label;
  final bool isLive;

  @override
  Widget build(BuildContext context) {
    final color = isLive ? AppColors.tealPrimary : AppColors.blue600;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.slate900,
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: AppColors.slate900.withValues(alpha: 0.22),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 3),
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.22),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.slate900.withValues(alpha: 0.25),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Prompts the user to enable Android Location Services / grant GPS permission
/// and automatically marks their coordinates in [LocalFixState].
Future<void> showLocationServiceDialog(
  BuildContext context,
  LocalFixState state,
) async {
  state.markLocationPromptShown();
  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogCtx) {
      return ListenableBuilder(
        listenable: state,
        builder: (_, _) {
          final status = state.lastGpsStatus;
          final blockedByService = status == GpsFixStatus.serviceDisabled;
          final blockedByPerm = status == GpsFixStatus.permissionDenied;

          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: AppColors.tealSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      blockedByService || blockedByPerm
                          ? Icons.location_off_outlined
                          : Icons.my_location_rounded,
                      size: 28,
                      color: AppColors.tealPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Turn on location service',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.locationError ??
                        'Allow LocalFix to detect your GPS location so we can mark you on the map and show exact technician distances nearby.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.slate500,
                    ),
                  ),
                  const SizedBox(height: 18),
                  LocalFixButton(
                    label: state.detectingLocation
                        ? 'Detecting & marking GPS…'
                        : 'Allow & mark my location',
                    icon: Icons.my_location_rounded,
                    disabled: state.detectingLocation,
                    onPressed: () async {
                      final ok = await state.detectAndUseCurrentLocation();
                      if (ok && dialogCtx.mounted) {
                        Navigator.of(dialogCtx).pop();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Location marked: ${state.locationSummary}',
                              ),
                            ),
                          );
                        }
                      }
                    },
                  ),
                  if (blockedByService || blockedByPerm) ...[
                    const SizedBox(height: 10),
                    LocalFixButton(
                      label: blockedByService
                          ? 'Open device GPS settings'
                          : 'Open app permission settings',
                      variant: LocalFixButtonVariant.soft,
                      icon: Icons.settings_outlined,
                      onPressed: () async {
                        if (blockedByService) {
                          await state.openDeviceLocationSettings();
                        } else {
                          await state.openDeviceAppSettings();
                        }
                      },
                    ),
                  ],
                  const SizedBox(height: 10),
                  LocalFixButton(
                    label: 'Pick or pin on map',
                    variant: LocalFixButtonVariant.outline,
                    icon: Icons.edit_location_alt_outlined,
                    onPressed: () {
                      Navigator.of(dialogCtx).pop();
                      state.go(AppScreen.location);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
