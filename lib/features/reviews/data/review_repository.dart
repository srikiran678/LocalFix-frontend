import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/localfix_models.dart';

/// Manages verified reviews on completed bookings in Supabase `reviews`.
class ReviewRepository {
  ReviewRepository(this._client);

  final SupabaseClient? _client;

  Future<List<CustomerReview>> fetchReviewsForTechnician(
    String technicianId,
  ) async {
    final client = _client;
    if (client == null || technicianId.isEmpty) return [];

    try {
      final rows = await client
          .from('reviews')
          .select('''
            *,
            profiles!reviews_customer_id_fkey(full_name),
            bookings(description)
          ''')
          .eq('technician_id', technicianId)
          .order('created_at', ascending: false);

      return rows.map((row) {
        final cust = row['profiles'] as Map<String, dynamic>?;
        final booking = row['bookings'] as Map<String, dynamic>?;
        final desc = (booking?['description'] as String?) ?? 'Service';
        final serviceName =
            desc.contains(':') ? desc.split(':').first.trim() : desc;
        return CustomerReview(
          author: (cust?['full_name'] as String?) ?? 'Customer',
          technicianName: '',
          serviceName: serviceName,
          rating: (row['rating'] as num?)?.toInt() ?? 5,
          dateLabel: 'Recent',
          comment: (row['comment'] as String?) ?? '',
          tags: ((row['tags'] as List<dynamic>?) ?? [])
              .map((e) => e.toString())
              .toList(),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<CustomerReview>> fetchMyReviews() async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return [];

    try {
      final rows = await client
          .from('reviews')
          .select('''
            *,
            technicians(profiles(full_name)),
            bookings(description)
          ''')
          .eq('customer_id', user.id)
          .order('created_at', ascending: false);

      return rows.map((row) {
        final tech = row['technicians'] as Map<String, dynamic>?;
        final techProfile = tech?['profiles'] as Map<String, dynamic>?;
        final booking = row['bookings'] as Map<String, dynamic>?;
        final desc = (booking?['description'] as String?) ?? 'Service';
        final serviceName =
            desc.contains(':') ? desc.split(':').first.trim() : desc;
        return CustomerReview(
          author: 'You',
          technicianName: (techProfile?['full_name'] as String?) ?? 'Technician',
          serviceName: serviceName,
          rating: (row['rating'] as num?)?.toInt() ?? 5,
          dateLabel: 'Submitted',
          comment: (row['comment'] as String?) ?? '',
          tags: ((row['tags'] as List<dynamic>?) ?? [])
              .map((e) => e.toString())
              .toList(),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> submitReview({
    required String bookingId,
    required String technicianId,
    required int rating,
    required String comment,
    List<String> tags = const [],
  }) async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return;

    final base = <String, dynamic>{
      'booking_id': bookingId,
      'customer_id': user.id,
      'technician_id': technicianId,
      'rating': rating.clamp(1, 5),
      'comment': comment.trim(),
    };
    try {
      await client.from('reviews').insert({
        ...base,
        if (tags.isNotEmpty) 'tags': tags,
      });
    } on PostgrestException catch (e) {
      if (e.message.contains('tags')) {
        await client.from('reviews').insert(base);
      } else {
        rethrow;
      }
    }
  }
}
