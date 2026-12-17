import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';

import '../../core/config/app_config.dart';
import '../../core/location/location_service.dart';
import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';
import '../../widgets/location_prompt.dart';

class MapDiscoveryScreen extends StatefulWidget {
  const MapDiscoveryScreen({super.key, required this.state});

  final LocalFixState state;

  @override
  State<MapDiscoveryScreen> createState() => _MapDiscoveryScreenState();
}

class _MapDiscoveryScreenState extends State<MapDiscoveryScreen> {
  final MapController _mapController = MapController();
  double _zoom = 14.0;
  int _selectedIndex = 0;
  bool _followUser = false;
  bool _pinMode = false;
  LatLng? _lastMovedUserPos;
  Timer? _searchDebounce;
  List<PlaceSuggestion> _placeSuggestions = const [];

  static const _serviceChips = [
    'All',
    'Electrician',
    'Plumber',
    'AC Repair',
    'Mechanic',
  ];

  @override
  void initState() {
    super.initState();
    _syncSelectedIndexFromState();
    widget.state.addListener(_onStateChanged);
    if (widget.state.isLiveMode && !widget.state.trackingLiveLocation) {
      Future.microtask(() {
        if (mounted) {
          unawaited(widget.state.startLiveLocationTracking());
        }
      });
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    widget.state.removeListener(_onStateChanged);
    _mapController.dispose();
    super.dispose();
  }

  void _syncSelectedIndexFromState() {
    final list = widget.state.mapFilteredTechnicians;
    final selectedId = widget.state.selectedTechnicianOrNull?.id;
    if (selectedId != null && list.isNotEmpty) {
      final idx = list.indexWhere((t) => t.id == selectedId);
      if (idx != -1) {
        _selectedIndex = idx;
      }
    }
  }

  void _onStateChanged() {
    if (!mounted) return;
    if (_followUser &&
        _lastMovedUserPos != widget.state.userLocation) {
      _lastMovedUserPos = widget.state.userLocation;
      try {
        _mapController.move(widget.state.userLocation, _zoom);
      } catch (_) {}
    }
    setState(() {});
  }

  void _setZoom(double nextZoom) {
    final clamped = nextZoom.clamp(11.0, 18.0);
    setState(() => _zoom = clamped);
    _mapController.move(_mapController.camera.center, clamped);
  }

  Future<void> _centerOnUser() async {
    setState(() => _followUser = true);
    final messenger = ScaffoldMessenger.of(context);
    final detected = await widget.state.detectAndUseCurrentLocation();
    if (!mounted) return;
    if (!detected &&
        (widget.state.lastGpsStatus == GpsFixStatus.serviceDisabled ||
            widget.state.lastGpsStatus == GpsFixStatus.permissionDenied)) {
      await showLocationServiceDialog(context, widget.state);
      return;
    }
    setState(() => _zoom = 15.5);
    _mapController.move(widget.state.userLocation, 15.5);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          detected
              ? 'Live GPS marked · ${widget.state.area}'
              : (widget.state.locationError ??
                  'Centered on ${widget.state.area}, ${widget.state.cityShort}'),
        ),
      ),
    );
  }

  void _focusTechnician(int index, Technician tech) {
    setState(() {
      _selectedIndex = index;
      _followUser = false;
    });
    widget.state.selectTechnician(tech.id);
    _mapController.move(tech.latLng, math.max(_zoom, 14.5));
  }

  void _onMapSearchChanged(String value) {
    widget.state.setMapSearchQuery(value);
    setState(() => _selectedIndex = 0);
    _searchDebounce?.cancel();
    if (!AppConfig.hasMapTilerKey || value.trim().length < 2) {
      if (_placeSuggestions.isNotEmpty) {
        setState(() => _placeSuggestions = const []);
      }
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 350), () async {
      final places = await widget.state.searchMapTilerPlaces(value);
      if (!mounted) return;
      setState(() => _placeSuggestions = places);
    });
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.state.mapFilteredTechnicians;
    final safeIndex = list.isEmpty
        ? 0
        : _selectedIndex.clamp(0, list.length - 1);
    final active = list.isNotEmpty ? list[safeIndex] : null;
    final isTracking = widget.state.trackedBookingId != null && active != null;
    final etaText = active != null
        ? LocationService.estimateEta(active.distanceKm)
        : '';

    return Scaffold(
      backgroundColor: const Color(0xFFDCE9DF),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: isTracking
                  ? active.latLng
                  : widget.state.userLocation,
              initialZoom: _zoom,
              minZoom: 11,
              maxZoom: 18,
              onPositionChanged: (_, hasGesture) {
                if (hasGesture && _followUser) {
                  setState(() => _followUser = false);
                }
              },
              onTap: (_, point) async {
                if (!_pinMode) return;
                final messenger = ScaffoldMessenger.of(context);
                setState(() {
                  _pinMode = false;
                  _followUser = false;
                });
                await widget.state.markPinOnMap(point);
                if (!mounted) return;
                _mapController.move(point, math.max(_zoom, 14.5));
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      'Marked location: ${widget.state.locationSummary}',
                    ),
                  ),
                );
              },
            ),
            children: [
              TileLayer(
                urlTemplate: AppConfig.mapTileUrlTemplate,
                userAgentPackageName: 'com.example.localfix',
                errorTileCallback: (tile, error, stackTrace) {},
              ),
              if (active != null)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: [widget.state.userLocation, active.latLng],
                      strokeWidth: isTracking ? 4.0 : 2.5,
                      color: AppColors.tealPrimary.withValues(
                        alpha: isTracking ? 0.9 : 0.45,
                      ),
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: widget.state.userLocation,
                    width: 118,
                    height: 54,
                    alignment: Alignment.topCenter,
                    child: UserLocationPinMarker(
                      label: widget.state.trackingLiveLocation
                          ? 'You · Live'
                          : 'You · ${widget.state.area}',
                      isLive: widget.state.trackingLiveLocation,
                    ),
                  ),
                  ...List.generate(list.length, (i) {
                    final tech = list[i];
                    final isSelected = i == safeIndex;
                    final size = isSelected ? 52.0 : 44.0;
                    return Marker(
                      point: tech.latLng,
                      width: size,
                      height: size,
                      alignment: Alignment.topCenter,
                      child: GestureDetector(
                        onTap: () => _focusTechnician(i, tech),
                        child: _MapTechnicianPin(
                          initials: tech.initials,
                          available: tech.available,
                          selected: isSelected,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),

          // Top floating search & service filter bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        elevation: 4,
                        shadowColor: AppColors.slate900.withValues(alpha: 0.14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            widget.state.clearTrackedBooking();
                            widget.state.go(AppScreen.technicians);
                          },
                          child: const SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(
                              Icons.chevron_left_rounded,
                              color: AppColors.slate700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          elevation: 4,
                          shadowColor: AppColors.slate900.withValues(
                            alpha: 0.14,
                          ),
                          child: SizedBox(
                            height: 48,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Row(
                                children: [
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
                                  Expanded(
                                    child: TextField(
                                      onChanged: _onMapSearchChanged,
                                      style: const TextStyle(fontSize: 14),
                                      decoration: InputDecoration(
                                        hintText:
                                            'Search in ${widget.state.cityShort}',
                                        hintStyle: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.slate400,
                                        ),
                                        border: InputBorder.none,
                                        isDense: true,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      widget.state.selectCategory('All');
                                      widget.state.setMapSearchQuery('');
                                      setState(() {
                                        _selectedIndex = 0;
                                        _placeSuggestions = const [];
                                      });
                                    },
                                    icon: const Icon(
                                      Icons.tune_rounded,
                                      size: 20,
                                      color: AppColors.tealPrimary,
                                    ),
                                    tooltip: 'Reset filters',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Material(
                        color: widget.state.trackingLiveLocation
                            ? AppColors.green50
                            : Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        elevation: 2,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: _centerOnUser,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: widget.state.trackingLiveLocation
                                        ? AppColors.green600
                                        : AppColors.amber600,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  widget.state.trackingLiveLocation
                                      ? 'LIVE GPS'
                                      : 'ENABLE GPS',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: widget.state.trackingLiveLocation
                                        ? AppColors.green700
                                        : AppColors.slate700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Material(
                        color: _pinMode ? AppColors.tealPrimary : Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        elevation: 2,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () => setState(() => _pinMode = !_pinMode),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.add_location_alt_outlined,
                                  size: 13,
                                  color: _pinMode
                                      ? Colors.white
                                      : AppColors.tealPrimary,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  _pinMode
                                      ? 'Tap map to mark…'
                                      : 'Mark spot',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: _pinMode
                                        ? Colors.white
                                        : AppColors.tealPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (isTracking)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.tealDark,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Tracking ${widget.state.trackedBookingId}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (_placeSuggestions.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.slate900.withValues(alpha: 0.12),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: _placeSuggestions.take(3).map((place) {
                          return ListTile(
                            dense: true,
                            leading: const Icon(
                              Icons.place_outlined,
                              size: 18,
                              color: AppColors.tealPrimary,
                            ),
                            title: Text(
                              place.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              place.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11),
                            ),
                            onTap: () {
                              widget.state.setLocation(
                                city: place.city,
                                area: place.area,
                                postalCode: place.postalCode,
                                coordinates: place.coordinates,
                              );
                              _mapController.move(place.coordinates, 14.5);
                              setState(() => _placeSuggestions = const []);
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _serviceChips.map((chip) {
                        final selected = widget.state.selectedCategory == chip;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Material(
                            color: selected
                                ? AppColors.tealPrimary
                                : Colors.white,
                            borderRadius: BorderRadius.circular(999),
                            elevation: 3,
                            shadowColor: AppColors.slate900.withValues(
                              alpha: 0.12,
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () {
                                widget.state.selectCategory(chip);
                                setState(() => _selectedIndex = 0);
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 9,
                                ),
                                child: Text(
                                  chip,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.slate700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Right zoom + locate controls
          Positioned(
            right: 16,
            bottom: math.min(
              MediaQuery.sizeOf(context).height * 0.43 + 16,
              250.0,
            ),
            child: SafeArea(
              top: false,
              left: false,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                elevation: 5,
                shadowColor: AppColors.slate900.withValues(alpha: 0.16),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MapControlButton(
                      icon: Icons.add_rounded,
                      tooltip: 'Zoom in',
                      onTap: () => _setZoom(_zoom + 1),
                    ),
                    const Divider(height: 1),
                    _MapControlButton(
                      icon: Icons.remove_rounded,
                      tooltip: 'Zoom out',
                      onTap: () => _setZoom(_zoom - 1),
                    ),
                    const Divider(height: 1),
                    _MapControlButton(
                      icon: Icons.my_location_rounded,
                      iconColor: _followUser
                          ? AppColors.tealPrimary
                          : AppColors.blue600,
                      tooltip: 'Use live GPS location',
                      onTap: _centerOnUser,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom technician preview sheet
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.42,
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.slate900.withValues(alpha: 0.16),
                    blurRadius: 32,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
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
                    if (active != null) ...[
                      Row(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              TechAvatar(
                                initials: active.initials,
                                avatarUrl: active.avatarUrl,
                              ),
                              Positioned(
                                right: -2,
                                bottom: -2,
                                child: Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: active.available
                                        ? AppColors.green500
                                        : AppColors.slate400,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        active.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.slate900,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.verified_user_outlined,
                                      size: 15,
                                      color: AppColors.tealPrimary,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${active.job} · ${active.distance} ($etaText)',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.slate500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 2,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 14,
                                          color: AppColors.amber400,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          active.rating,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.slate800,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      active.available
                                          ? 'Available now'
                                          : 'Unavailable',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: active.available
                                            ? AppColors.green600
                                            : AppColors.slate400,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Material(
                            color: AppColors.tealSoft,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                widget.state.selectTechnician(active.id);
                                widget.state.go(AppScreen.technician);
                              },
                              child: const SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppColors.tealPrimary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: LocalFixButton(
                              label: 'Call',
                              variant: LocalFixButtonVariant.outline,
                              icon: Icons.phone_outlined,
                              onPressed: () => showContactActionSheet(
                                context,
                                name: active.name,
                                phone: active.phone,
                                subtitle: active.job,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 3,
                            child: LocalFixButton(
                              label: 'View profile',
                              onPressed: () {
                                widget.state.selectTechnician(active.id);
                                widget.state.go(AppScreen.technician);
                              },
                            ),
                          ),
                        ],
                      ),
                    ] else
                      const EmptyState(
                        title: 'No professionals found',
                        body: 'Try another service or scan a wider area.',
                        icon: Icons.location_off_outlined,
                      ),
                    const SizedBox(height: 10),
                    Text(
                      AppConfig.mapAttribution,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 9,
                        color: AppColors.slate400,
                      ),
                    ),
                  ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.iconColor = AppColors.slate800,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Tooltip(
        message: tooltip,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 20, color: iconColor),
        ),
      ),
    );
  }
}

class _MapTechnicianPin extends StatelessWidget {
  const _MapTechnicianPin({
    required this.initials,
    required this.available,
    required this.selected,
  });

  final String initials;
  final bool available;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final double dim = selected ? 44 : 38;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Transform.rotate(
          angle: -math.pi / 4,
          child: Container(
            width: dim,
            height: dim,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(dim / 2),
                topRight: Radius.circular(dim / 2),
                bottomRight: Radius.circular(dim / 2),
                bottomLeft: const Radius.circular(4),
              ),
              border: Border.all(
                color: AppColors.tealPrimary,
                width: selected ? 3.5 : 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: (selected ? AppColors.tealPrimary : AppColors.slate900)
                      .withValues(alpha: selected ? 0.32 : 0.2),
                  blurRadius: selected ? 14 : 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Center(
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.tealPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 1,
          top: 1,
          child: Container(
            width: 11,
            height: 11,
            decoration: BoxDecoration(
              color: available ? AppColors.green500 : AppColors.slate400,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
