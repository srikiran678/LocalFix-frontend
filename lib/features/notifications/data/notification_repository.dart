import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/localfix_models.dart';

/// Manages user notifications from Supabase `notifications`.
class NotificationRepository {
  NotificationRepository(this._client);

  final SupabaseClient? _client;

  Future<List<AppNotification>> fetchMyNotifications({
    required bool isTech,
  }) async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return [];

    try {
      final rows = await client
          .from('notifications')
          .select()
          .eq('recipient_id', user.id)
          .order('created_at', ascending: false);

      return rows.map((row) {
        final type = (row['notification_type'] as String?) ?? '';
        return AppNotification(
          id: row['id'].toString(),
          title: (row['title'] as String?) ?? 'Update',
          body: (row['message'] as String?) ?? '',
          timeAgo: _formatRelative(row['created_at']?.toString()),
          tone: _toneForType(type),
          forTech: isTech,
          isRead: (row['is_read'] as bool?) ?? false,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> markAsRead(String notificationId) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notificationId);
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return;
    try {
      await client
          .from('notifications')
          .update({'is_read': true})
          .eq('recipient_id', user.id)
          .eq('is_read', false);
    } catch (_) {}
  }

  BadgeTone _toneForType(String type) {
    if (type.contains('accept') ||
        type.contains('complete') ||
        type.contains('approv')) {
      return BadgeTone.green;
    }
    if (type.contains('reject') || type.contains('cancel')) {
      return BadgeTone.red;
    }
    if (type.contains('review') || type.contains('verif')) {
      return BadgeTone.amber;
    }
    return BadgeTone.teal;
  }

  String _formatRelative(String? iso) {
    if (iso == null) return 'Recent';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return 'Recent';
    final diff = DateTime.now().toUtc().difference(dt.toUtc());
    if (diff.inMinutes < 2) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min';
    if (diff.inHours < 24) return '${diff.inHours} hr';
    return '${diff.inDays} d';
  }
}
