import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/localfix_models.dart';
import '../../../theme/app_theme.dart';

/// Reads active service categories directly from Supabase `service_categories`.
class ServiceRepository {
  ServiceRepository(this._client);

  final SupabaseClient? _client;

  Future<List<ServiceCategory>> fetchCategories() async {
    final client = _client;
    if (client == null) return [];

    try {
      final rows = await client
          .from('service_categories')
          .select()
          .eq('is_active', true)
          .order('created_at', ascending: true);

      return List.generate(rows.length, (index) {
        final row = rows[index];
        final name = (row['name'] as String?) ?? 'Service';
        final iconKey = ((row['icon'] as String?) ?? '').toLowerCase();
        final visual = _visualFor(name: name, iconKey: iconKey);
        return ServiceCategory(
          id: row['id']?.toString(),
          name: name,
          description: (row['description'] as String?) ?? '',
          symbol: visual.symbol,
          iconData: visual.icon,
          bgColor: visual.bg,
          fgColor: visual.fg,
          nearbyCount: 12 + (index % 3),
          isPopular: index < 3,
        );
      });
    } catch (_) {
      return [];
    }
  }

  ({String symbol, IconData icon, Color bg, Color fg}) _visualFor({
    required String name,
    required String iconKey,
  }) {
    final key = iconKey.isNotEmpty ? iconKey : name.toLowerCase();
    if (key.contains('zap') || key.contains('electric')) {
      return (
        symbol: '⚡',
        icon: Icons.bolt_rounded,
        bg: AppColors.amber50,
        fg: AppColors.amber700,
      );
    }
    if (key.contains('droplet') || key.contains('plumb')) {
      return (
        symbol: '◉',
        icon: Icons.water_drop_outlined,
        bg: AppColors.blue50,
        fg: AppColors.blue600,
      );
    }
    if (key.contains('wind') || key.contains('ac')) {
      return (
        symbol: '❄',
        icon: Icons.ac_unit_rounded,
        bg: AppColors.cyan50,
        fg: AppColors.cyan700,
      );
    }
    if (key.contains('hammer') || key.contains('carpent')) {
      return (
        symbol: '⌁',
        icon: Icons.handyman_outlined,
        bg: AppColors.orange50,
        fg: AppColors.orange700,
      );
    }
    if (key.contains('paint')) {
      return (
        symbol: '◒',
        icon: Icons.format_paint_outlined,
        bg: AppColors.violet50,
        fg: AppColors.violet700,
      );
    }
    if (key.contains('wrench') || key.contains('appliance')) {
      return (
        symbol: '▣',
        icon: Icons.kitchen_outlined,
        bg: AppColors.rose50,
        fg: AppColors.rose700,
      );
    }
    if (key.contains('filter') || key.contains('ro')) {
      return (
        symbol: '◇',
        icon: Icons.water_outlined,
        bg: AppColors.sky50,
        fg: AppColors.sky700,
      );
    }
    if (key.contains('sparkle') || key.contains('clean')) {
      return (
        symbol: '✦',
        icon: Icons.cleaning_services_outlined,
        bg: AppColors.emerald50,
        fg: AppColors.emerald700,
      );
    }
    if (key.contains('bug') || key.contains('pest')) {
      return (
        symbol: '◈',
        icon: Icons.pest_control_outlined,
        bg: AppColors.amber50,
        fg: AppColors.amber700,
      );
    }
    if (key.contains('car') || key.contains('mechanic')) {
      return (
        symbol: '◈',
        icon: Icons.build_circle_outlined,
        bg: AppColors.slate100,
        fg: AppColors.slate700,
      );
    }
    return (
      symbol: '•••',
      icon: Icons.more_horiz_rounded,
      bg: AppColors.tealSoft,
      fg: AppColors.tealPrimary,
    );
  }
}
