import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Tracks whether Supabase.initialize succeeded (false in isolated unit tests).
class SupabaseBootstrap {
  SupabaseBootstrap._();

  static bool isInitialized = false;
}

final supabaseClientProvider = Provider<SupabaseClient?>((ref) {
  if (!SupabaseBootstrap.isInitialized) return null;
  return Supabase.instance.client;
});
