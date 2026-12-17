import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../config/app_config.dart';

enum GpsFixStatus { success, serviceDisabled, permissionDenied, unavailable }

class GpsFixResult {
  const GpsFixResult({
    required this.status,
    this.coordinates,
    this.message,
  });

  final GpsFixStatus status;
  final LatLng? coordinates;
  final String? message;

  bool get ok => status == GpsFixStatus.success && coordinates != null;
}

class PlaceSuggestion {
  const PlaceSuggestion({
    required this.title,
    required this.subtitle,
    required this.city,
    required this.area,
    required this.postalCode,
    required this.coordinates,
  });

  final String title;
  final String subtitle;
  final String city;
  final String area;
  final String postalCode;
  final LatLng coordinates;
}

/// Handles GPS permissions, continuous device position updates, distance math,
/// and MapTiler forward/reverse geocoding.
class LocationService {
  LocationService({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;
  static const Distance _distance = Distance();

  static double calculateDistanceKm(LatLng a, LatLng b) {
    final km = _distance.as(LengthUnit.Kilometer, a, b);
    if (!km.isFinite || km < 0) return 0;
    return km;
  }

  static String formatDistance(double km) {
    if (km < 1.0) {
      final meters = (km * 1000).round().clamp(50, 999);
      return '$meters m';
    }
    return '${km.toStringAsFixed(1)} km';
  }

  static String estimateEta(double km) {
    final mins = math.max(3, (km * 3.5 + 2).round());
    return '~$mins min';
  }

  Future<GpsFixResult> getCurrentLocation() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        return const GpsFixResult(
          status: GpsFixStatus.serviceDisabled,
          message: 'Turn on device GPS / Location services to detect your location.',
        );
      }

      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return const GpsFixResult(
          status: GpsFixStatus.permissionDenied,
          message: 'Location permission denied. Allow access in app settings.',
        );
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      return GpsFixResult(
        status: GpsFixStatus.success,
        coordinates: LatLng(pos.latitude, pos.longitude),
      );
    } on TimeoutException {
      return _fallbackLastKnown();
    } on MissingPluginException {
      return const GpsFixResult(
        status: GpsFixStatus.unavailable,
        message: 'GPS plugin unavailable in this environment.',
      );
    } catch (_) {
      return _fallbackLastKnown();
    }
  }

  Future<GpsFixResult> _fallbackLastKnown() async {
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) {
        return GpsFixResult(
          status: GpsFixStatus.success,
          coordinates: LatLng(last.latitude, last.longitude),
        );
      }
    } catch (_) {
      // Ignore if platform plugin is missing.
    }
    return const GpsFixResult(
      status: GpsFixStatus.unavailable,
      message: 'Could not read GPS signal yet. Try moving near a window or pick manually.',
    );
  }

  Future<bool> isServiceEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (_) {
      return false;
    }
  }

  Future<LocationPermission> checkPermission() async {
    try {
      return await Geolocator.checkPermission();
    } catch (_) {
      return LocationPermission.denied;
    }
  }

  Future<bool> openLocationSettings() async {
    try {
      return await Geolocator.openLocationSettings();
    } catch (_) {
      return false;
    }
  }

  Future<bool> openAppSettings() async {
    try {
      return await Geolocator.openAppSettings();
    } catch (_) {
      return false;
    }
  }

  Stream<LatLng> watchPosition({int distanceFilterMeters = 10}) {
    try {
      return Geolocator.getPositionStream(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: distanceFilterMeters,
        ),
      ).map((p) => LatLng(p.latitude, p.longitude));
    } on MissingPluginException {
      return const Stream<LatLng>.empty();
    } catch (_) {
      return const Stream<LatLng>.empty();
    }
  }

  Future<List<PlaceSuggestion>> searchPlaces(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2 || !AppConfig.hasMapTilerKey) return const [];
    try {
      final uri = Uri.https(
        'api.maptiler.com',
        '/geocoding/${Uri.encodeComponent(trimmed)}.json',
        {
          'key': AppConfig.mapTilerApiKey,
          'limit': '5',
          'language': 'en',
        },
      );
      final resp = await _httpClient
          .get(uri)
          .timeout(const Duration(seconds: 6));
      if (resp.statusCode != 200) return const [];
      final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
      final features = (decoded['features'] as List<dynamic>?) ?? const [];
      return features
          .whereType<Map<String, dynamic>>()
          .map(_parseFeature)
          .whereType<PlaceSuggestion>()
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<PlaceSuggestion?> reverseGeocode(LatLng coords) async {
    if (!AppConfig.hasMapTilerKey) return null;
    try {
      final uri = Uri.https(
        'api.maptiler.com',
        '/geocoding/${coords.longitude},${coords.latitude}.json',
        {
          'key': AppConfig.mapTilerApiKey,
          'limit': '1',
          'language': 'en',
        },
      );
      final resp = await _httpClient
          .get(uri)
          .timeout(const Duration(seconds: 6));
      if (resp.statusCode != 200) return null;
      final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
      final features = (decoded['features'] as List<dynamic>?) ?? const [];
      for (final f in features.whereType<Map<String, dynamic>>()) {
        final parsed = _parseFeature(f);
        if (parsed != null) return parsed;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  PlaceSuggestion? _parseFeature(Map<String, dynamic> feature) {
    final center = (feature['center'] as List<dynamic>?) ?? const [];
    if (center.length < 2) return null;
    final lng = (center[0] as num?)?.toDouble();
    final lat = (center[1] as num?)?.toDouble();
    if (lat == null || lng == null) return null;

    final text = (feature['text'] as String?)?.trim() ?? '';
    final placeName = (feature['place_name'] as String?)?.trim() ?? text;
    final contextList = (feature['context'] as List<dynamic>?) ?? const [];

    String area = text;
    String city = text;
    String postal = '524003';

    for (final c in contextList.whereType<Map<String, dynamic>>()) {
      final id = (c['id'] as String?) ?? '';
      final val = (c['text'] as String?)?.trim() ?? '';
      if (val.isEmpty) continue;
      if (id.startsWith('neighbourhood') || id.startsWith('locality')) {
        if (area.isEmpty) area = val;
      } else if (id.startsWith('municipality') ||
          id.startsWith('place') ||
          id.startsWith('county')) {
        city = val;
      } else if (id.startsWith('postal_code')) {
        postal = val;
      }
    }

    if (area.isEmpty) area = city;
    return PlaceSuggestion(
      title: text.isNotEmpty ? text : placeName,
      subtitle: placeName,
      city: city.isNotEmpty ? city : 'Local Area',
      area: area.isNotEmpty ? area : 'Current Area',
      postalCode: postal,
      coordinates: LatLng(lat, lng),
    );
  }
}
