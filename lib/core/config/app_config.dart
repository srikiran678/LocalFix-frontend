import 'package:flutter/foundation.dart';

/// Runtime environment configuration for LocalFix.
///
/// Only public/publishable client keys are allowed here.
/// NEVER place Supabase `service_role` keys or database secrets in Flutter code.
@immutable
class AppConfig {
  const AppConfig._();

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://raxpwncersytzfoytqwo.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_jWWZvH1r0YXMFMMgjmQMPA_rkHZOHPo',
  );

  /// MapTiler key is kept strictly separate from Supabase database configuration.
  static const String _envMapTilerApiKey = String.fromEnvironment(
    'MAPTILER_API_KEY',
    defaultValue: 'LlbNtT5wi0lAGojiwZiP',
  );

  static String _runtimeMapTilerKey = '';

  /// Active MapTiler key from `--dart-define=MAPTILER_API_KEY=...` or runtime config.
  static String get mapTilerApiKey => _runtimeMapTilerKey.trim().isNotEmpty
      ? _runtimeMapTilerKey.trim()
      : _envMapTilerApiKey.trim();

  static void setRuntimeMapTilerKey(String key) {
    _runtimeMapTilerKey = key.trim();
  }

  static bool get hasMapTilerKey => mapTilerApiKey.isNotEmpty;

  /// Tile URL template for MapDiscoveryScreen.
  /// Uses MapTiler Streets Light (256px) when `MAPTILER_API_KEY` is configured,
  /// otherwise falls back cleanly to standard OpenStreetMap tiles.
  static String get mapTileUrlTemplate {
    if (hasMapTilerKey) {
      final key = Uri.encodeQueryComponent(mapTilerApiKey);
      return 'https://api.maptiler.com/maps/streets-v2-light/256/{z}/{x}/{y}.png?key=$key';
    }
    return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  }

  static String get mapAttribution => hasMapTilerKey
      ? 'Map © MapTiler · © OpenStreetMap contributors'
      : 'Map © OpenStreetMap contributors';
}
