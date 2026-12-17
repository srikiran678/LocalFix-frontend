import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/config/app_config.dart';
import '../../core/location/location_service.dart';
import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';
import '../../widgets/location_prompt.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key, required this.state});

  final LocalFixState state;

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  final MapController _mapController = MapController();
  String _query = '';
  Timer? _debounce;
  List<PlaceSuggestion> _remotePlaces = const [];
  bool _searchingRemote = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  void _moveMap(LatLng target) {
    try {
      _mapController.move(target, 15.0);
    } catch (_) {}
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
    _debounce?.cancel();
    if (!AppConfig.hasMapTilerKey || value.trim().length < 2) {
      if (_remotePlaces.isNotEmpty || _searchingRemote) {
        setState(() {
          _remotePlaces = const [];
          _searchingRemote = false;
        });
      }
      return;
    }
    setState(() => _searchingRemote = true);
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      final results = await widget.state.searchMapTilerPlaces(value);
      if (!mounted) return;
      setState(() {
        _remotePlaces = results;
        _searchingRemote = false;
      });
    });
  }

  Future<void> _useCurrentGps() async {
    final ok = await widget.state.detectAndUseCurrentLocation();
    if (!mounted) return;
    if (ok) {
      widget.state.go(AppScreen.home);
      return;
    }
    if (!widget.state.isLiveMode) {
      widget.state.setLocation(
        city: 'Nellore, Andhra Pradesh',
        area: 'Magunta Layout',
        postalCode: '524003',
        coordinates: const LatLng(14.4378, 79.9850),
      );
      _moveMap(widget.state.userLocation);
      widget.state.go(AppScreen.home);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.state.locationError ??
              'Unable to detect GPS location. Enable GPS or tap on the map below.',
        ),
      ),
    );
  }

  static const _presetLocations = [
    (
      city: 'Nellore, Andhra Pradesh',
      area: 'Magunta Layout',
      postal: '524003',
      coords: LatLng(14.4378, 79.9850),
    ),
    (
      city: 'Nellore, Andhra Pradesh',
      area: 'Ramalingapuram',
      postal: '524003',
      coords: LatLng(14.4480, 79.9820),
    ),
    (
      city: 'Nellore, Andhra Pradesh',
      area: 'Mini Bypass Road',
      postal: '524004',
      coords: LatLng(14.4310, 79.9920),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final trimmed = _query.trim();
    final matches = _presetLocations.where((loc) {
      if (trimmed.isEmpty) return true;
      final q = trimmed.toLowerCase();
      return loc.area.toLowerCase().contains(q) ||
          loc.city.toLowerCase().contains(q) ||
          loc.postal.contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            LocalFixHeader(
              title: 'Set your location',
              onBack: () => widget.state.go(
                widget.state.isSignedIn ? AppScreen.home : AppScreen.login,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: Column(
                  children: [
                    Builder(
                      builder: (context) {
                        final mapHeight = math.min(
                          220.0,
                          math.max(
                            165.0,
                            MediaQuery.sizeOf(context).height * 0.27,
                          ),
                        );
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            height: mapHeight,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCE9DF),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.slate200),
                            ),
                            child: Stack(
                              children: [
                                FlutterMap(
                                  mapController: _mapController,
                                  options: MapOptions(
                                    initialCenter: widget.state.userLocation,
                                    initialZoom: 14.5,
                                    minZoom: 10,
                                    maxZoom: 18,
                                    onTap: (_, point) async {
                                      await widget.state.markPinOnMap(point);
                                      if (!mounted) return;
                                      _moveMap(point);
                                    },
                                  ),
                                  children: [
                                    TileLayer(
                                      urlTemplate: AppConfig.mapTileUrlTemplate,
                                      userAgentPackageName:
                                          'com.example.localfix',
                                      errorTileCallback:
                                          (tile, error, stackTrace) {},
                                    ),
                                    MarkerLayer(
                                      markers: [
                                        Marker(
                                          point: widget.state.userLocation,
                                          width: 112,
                                          height: 54,
                                          alignment: Alignment.topCenter,
                                          child: UserLocationPinMarker(
                                            label: widget.state.area,
                                            isLive: widget
                                                .state.trackingLiveLocation,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Positioned(
                                  left: 10,
                                  right: 10,
                                  bottom: 10,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.94),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.pin_drop_rounded,
                                          size: 16,
                                          color: AppColors.tealPrimary,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Tap map to mark: ${widget.state.locationSummary}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.slate800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Services near you',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slate900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: const Text(
                        'Enable GPS or tap anywhere on the map to mark your location in LocalFix.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: AppColors.slate500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    LocalFixButton(
                      label: widget.state.detectingLocation
                          ? 'Detecting live GPS...'
                          : 'Use my current location',
                      icon: Icons.my_location_rounded,
                      disabled: widget.state.detectingLocation,
                      onPressed: _useCurrentGps,
                    ),
                    if (widget.state.hasVerifiedLocation) ...[
                      const SizedBox(height: 10),
                      LocalFixButton(
                        label:
                            'Confirm & use ${widget.state.area}',
                        variant: LocalFixButtonVariant.soft,
                        icon: Icons.check_circle_outline_rounded,
                        onPressed: () => widget.state.go(AppScreen.home),
                      ),
                    ],
                    if (widget.state.lastGpsStatus ==
                            GpsFixStatus.serviceDisabled ||
                        widget.state.lastGpsStatus ==
                            GpsFixStatus.permissionDenied) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.amber50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.amber100),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.state.locationError ??
                                  'Location access is off on this device.',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.amber900,
                              ),
                            ),
                            const SizedBox(height: 8),
                            LocalFixButton(
                              label: widget.state.lastGpsStatus ==
                                      GpsFixStatus.serviceDisabled
                                  ? 'Open device GPS settings'
                                  : 'Open app permission settings',
                              variant: LocalFixButtonVariant.outline,
                              icon: Icons.settings_outlined,
                              onPressed: () async {
                                if (widget.state.lastGpsStatus ==
                                    GpsFixStatus.serviceDisabled) {
                                  await widget.state
                                      .openDeviceLocationSettings();
                                } else {
                                  await widget.state.openDeviceAppSettings();
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    const Row(
                      children: [
                        Expanded(child: Divider()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'or select manually',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.slate400,
                            ),
                          ),
                        ),
                        Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SearchInputBar(
                      placeholder: 'Search or enter any city / area',
                      value: _query,
                      onChanged: _onQueryChanged,
                    ),
                    const SizedBox(height: 16),
                    if (_searchingRemote)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 10),
                        child: LinearProgressIndicator(
                          color: AppColors.tealPrimary,
                          backgroundColor: AppColors.tealSoft,
                        ),
                      ),
                    ..._remotePlaces.map(
                      (place) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              widget.state.setLocation(
                                city: place.city,
                                area: place.area,
                                postalCode: place.postalCode,
                                coordinates: place.coordinates,
                              );
                              _moveMap(place.coordinates);
                              widget.state.go(AppScreen.home);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.tealBorder,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.map_outlined,
                                    color: AppColors.tealPrimary,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          place.title,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.slate900,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          place.subtitle,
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
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: AppColors.tealPrimary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (trimmed.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: AppColors.tealSoft,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              widget.state.setLocation(
                                city: trimmed,
                                area: trimmed,
                                postalCode: '524003',
                              );
                              widget.state.go(AppScreen.home);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.tealBorder),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.add_location_alt_outlined,
                                    color: AppColors.tealPrimary,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Use "$trimmed"',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.tealDark,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: AppColors.tealPrimary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ...matches.map(
                      (loc) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              widget.state.setLocation(
                                city: loc.city,
                                area: loc.area,
                                postalCode: loc.postal,
                                coordinates: loc.coords,
                              );
                              _moveMap(loc.coords);
                              widget.state.go(AppScreen.home);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.slate200),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: const BoxDecoration(
                                      color: AppColors.tealSoft,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.location_on_outlined,
                                      size: 20,
                                      color: AppColors.tealPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          loc.city,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.slate900,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${loc.area}, ${loc.postal}',
                                          style: const TextStyle(
                                            fontSize: 12,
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
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
