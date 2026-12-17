import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/app_config.dart';
import 'core/router/app_router.dart';
import 'core/supabase/supabase_client_provider.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
    SupabaseBootstrap.isInitialized = true;
  } catch (e) {
    SupabaseBootstrap.isInitialized = false;
    debugPrint('Supabase initialization warning: $e');
  }

  runApp(const ProviderScope(child: LocalFixApp()));
}

class LocalFixApp extends ConsumerWidget {
  const LocalFixApp({super.key, this.skipInitialSplash = false});

  final bool skipInitialSplash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'LocalFix',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
