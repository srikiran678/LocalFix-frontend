import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/localfix_models.dart';

class BookingTransitionException implements Exception {
  const BookingTransitionException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Manages customer bookings and technician job requests/lifecycle in Supabase.
class BookingRepository {
  BookingRepository(this._client);

  final SupabaseClient? _client;

  static const Set<String> validStatuses = {
    'pending',
    'accepted',
    'rejected',
    'cancelled',
    'completed',
  };

  static const Map<String, Set<String>> allowedTransitions = {
    'pending': {'accepted', 'rejected', 'cancelled'},
    'accepted': {'completed', 'cancelled'},
    'rejected': {},
    'cancelled': {},
    'completed': {},
  };

  Future<BookingItem?> createBooking({
    required String technicianId,
    required String? categoryId,
    required String serviceName,
    required String description,
    required String serviceAddress,
    required String scheduledDate,
    required String scheduledTime,
    required int estimatedPrice,
    required String technicianName,
    required String technicianJob,
    required String technicianInitials,
    required String technicianPhone,
    String? addressId,
    String? serviceCity,
    List<String> issueImages = const [],
  }) async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return null;

    final bookingNumber =
        '#LF-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';

    final basePayload = <String, dynamic>{
      'booking_number': bookingNumber,
      'customer_id': user.id,
      'technician_id': technicianId,
      if (categoryId != null && categoryId.isNotEmpty)
        'category_id': categoryId,
      if (addressId != null && addressId.isNotEmpty) 'address_id': addressId,
      'description': '$serviceName: $description',
      'service_address': serviceAddress,
      'scheduled_date': scheduledDate,
      'scheduled_time': scheduledTime,
      'estimated_price': estimatedPrice,
      'status': 'pending',
    };

    final extendedPayload = <String, dynamic>{
      ...basePayload,
      'service_city': ?serviceCity,
      if (issueImages.isNotEmpty) 'issue_images': issueImages,
    };

    Map<String, dynamic> inserted;
    try {
      inserted = await client
          .from('bookings')
          .insert(extendedPayload)
          .select()
          .single();
    } on PostgrestException {
      inserted = await client
          .from('bookings')
          .insert(basePayload)
          .select()
          .single();
    }

    return BookingItem(
      id: (inserted['booking_number'] as String?) ?? bookingNumber,
      backendId: inserted['id'].toString(),
      categoryId: inserted['category_id']?.toString(),
      serviceName: serviceName,
      technicianId: technicianId,
      technicianName: technicianName,
      technicianJob: technicianJob,
      technicianInitials: technicianInitials,
      technicianPhone: technicianPhone,
      scheduleLabel: '$scheduledDate · $scheduledTime',
      address: serviceAddress,
      issueDescription: description,
      estimateLabel: 'Starts at ₹$estimatedPrice',
      status: BookingStatus.upcoming,
      rawStatus: 'pending',
    );
  }

  Future<List<BookingItem>> fetchCustomerBookings() async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return [];

    try {
      final rows = await client
          .from('bookings')
          .select('''
            *,
            service_categories(id, name),
            technicians(id, profiles(full_name, phone))
          ''')
          .eq('customer_id', user.id)
          .order('created_at', ascending: false);

      return rows.map((row) {
        final cat = row['service_categories'] as Map<String, dynamic>?;
        final tech = row['technicians'] as Map<String, dynamic>?;
        final techProfile = tech?['profiles'] as Map<String, dynamic>?;
        final techName = (techProfile?['full_name'] as String?) ?? 'Technician';
        final catName = (cat?['name'] as String?) ?? 'Home Service';
        final rawDesc = (row['description'] as String?) ?? catName;
        final serviceTitle = rawDesc.contains(':')
            ? rawDesc.split(':').first.trim()
            : catName;
        final rawStatus = (row['status'] as String?) ?? 'pending';
        final price = (row['estimated_price'] as num?)?.toInt();

        return BookingItem(
          id:
              (row['booking_number'] as String?) ??
              '#LF-${row['id'].toString().substring(0, 6).toUpperCase()}',
          backendId: row['id'].toString(),
          categoryId: row['category_id']?.toString(),
          serviceName: serviceTitle,
          technicianId: row['technician_id']?.toString() ?? '',
          technicianName: techName,
          technicianJob: catName,
          technicianInitials: _initials(techName),
          technicianPhone:
              (techProfile?['phone'] as String?)?.trim() ?? '',
          scheduleLabel:
              '${row['scheduled_date'] ?? ''} · ${row['scheduled_time'] ?? ''}',
          address: (row['service_address'] as String?) ?? '',
          issueDescription: rawDesc,
          estimateLabel: price != null ? 'Starts at ₹$price' : 'On inspection',
          status: _mapToUiStatus(rawStatus),
          rawStatus: rawStatus,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<JobRequest>> fetchTechnicianBookings(String technicianId) async {
    final client = _client;
    if (client == null || technicianId.isEmpty) return [];

    try {
      final rows = await client
          .from('bookings')
          .select('''
            *,
            service_categories(name),
            profiles!bookings_customer_id_fkey(full_name, phone)
          ''')
          .eq('technician_id', technicianId)
          .order('created_at', ascending: false);

      return rows.map((row) {
        final cat = row['service_categories'] as Map<String, dynamic>?;
        final cust = row['profiles'] as Map<String, dynamic>?;
        final rawDesc =
            (row['description'] as String?) ??
            ((cat?['name'] as String?) ?? 'Service request');
        final title = rawDesc.contains(':')
            ? rawDesc.split(':').first.trim()
            : ((cat?['name'] as String?) ?? 'Service request');
        final rawStatus = (row['status'] as String?) ?? 'pending';
        final addr = (row['service_address'] as String?) ?? '';

        return JobRequest(
          id: row['id'].toString(),
          bookingId:
              (row['booking_number'] as String?) ??
              '#LF-${row['id'].toString().substring(0, 6).toUpperCase()}',
          title: title,
          description: rawDesc,
          customerName: (cust?['full_name'] as String?) ?? 'Customer',
          customerPhone: (cust?['phone'] as String?)?.trim() ?? '',
          area:
              (row['service_city'] as String?) ??
              (addr.split(',').first.trim().isNotEmpty
                  ? addr.split(',').first.trim()
                  : 'Nellore'),
          address: addr,
          preferredTime:
              '${row['scheduled_date'] ?? ''} · ${row['scheduled_time'] ?? ''}',
          createdAgo: 'Recent',
          status: rawStatus == 'accepted' || rawStatus == 'completed'
              ? RequestStatus.accepted
              : rawStatus == 'rejected' || rawStatus == 'cancelled'
              ? RequestStatus.rejected
              : RequestStatus.pending,
          rawStatus: rawStatus,
          photoCount: ((row['issue_images'] as List<dynamic>?) ?? []).length,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> transitionBookingStatus({
    required String bookingId,
    required String currentStatus,
    required String nextStatus,
    String? reason,
  }) async {
    final client = _client;
    if (client == null) return;

    if (!validStatuses.contains(nextStatus)) {
      throw BookingTransitionException('Invalid status: $nextStatus');
    }
    final allowed = allowedTransitions[currentStatus] ?? const {};
    if (!allowed.contains(nextStatus)) {
      throw BookingTransitionException(
        'Cannot move booking from $currentStatus to $nextStatus',
      );
    }

    final payload = <String, dynamic>{
      'status': nextStatus,
      if (nextStatus == 'cancelled' && reason != null)
        'cancellation_reason': reason,
      if (nextStatus == 'rejected' && reason != null)
        'rejection_reason': reason,
    };

    try {
      await client.from('bookings').update(payload).eq('id', bookingId);
    } on PostgrestException catch (e) {
      if (e.message.contains('rejection_reason')) {
        await client
            .from('bookings')
            .update({'status': nextStatus})
            .eq('id', bookingId);
      } else {
        throw BookingTransitionException(e.message);
      }
    }
  }

  BookingStatus _mapToUiStatus(String raw) {
    switch (raw) {
      case 'accepted':
        return BookingStatus.inProgress;
      case 'completed':
        return BookingStatus.completed;
      case 'cancelled':
      case 'rejected':
        return BookingStatus.cancelled;
      case 'pending':
      default:
        return BookingStatus.upcoming;
    }
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'LF';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length.clamp(0, 2))
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
