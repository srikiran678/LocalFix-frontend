import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/localfix_models.dart';

class TechnicianDashboardSnapshot {
  const TechnicianDashboardSnapshot({
    required this.technicianId,
    required this.isAvailable,
    required this.verificationStatus,
    required this.experienceYears,
    required this.bio,
    required this.averageRating,
    required this.totalReviews,
    required this.completedJobs,
    required this.skills,
    required this.serviceLocations,
    required this.workingHours,
    required this.startingPrice,
    required this.primaryCategoryName,
  });

  final String technicianId;
  final bool isAvailable;
  final String verificationStatus;
  final int experienceYears;
  final String bio;
  final double averageRating;
  final int totalReviews;
  final int completedJobs;
  final List<String> skills;
  final List<String> serviceLocations;
  final String workingHours;
  final int startingPrice;
  final String primaryCategoryName;
}

/// Manages technician discovery, self-registration, availability, and manual verification.
class TechnicianRepository {
  TechnicianRepository(this._client);

  final SupabaseClient? _client;

  Future<List<Technician>> fetchApprovedTechnicians({
    String? city,
    String? categoryName,
  }) async {
    final client = _client;
    if (client == null) return [];

    try {
      final rows = await client
          .from('technicians')
          .select('''
            *,
            profiles!technicians_profile_id_fkey(id, full_name, phone, avatar_url),
            technician_services(id, starting_price, category_id, service_categories(id, name))
          ''')
          .eq('verification_status', 'approved')
          .order('average_rating', ascending: false);

      final result = <Technician>[];
      for (var i = 0; i < rows.length; i++) {
        final row = rows[i];
        final profile = row['profiles'] as Map<String, dynamic>?;
        final servicesList =
            (row['technician_services'] as List<dynamic>?) ?? [];
        final primaryServiceMap = servicesList.isNotEmpty
            ? servicesList.first as Map<String, dynamic>
            : null;
        final catMap =
            primaryServiceMap?['service_categories'] as Map<String, dynamic>?;

        final jobName = (catMap?['name'] as String?) ?? 'Electrician';
        final catId =
            catMap?['id']?.toString() ??
            primaryServiceMap?['category_id']?.toString();
        final startingPrice =
            ((primaryServiceMap?['starting_price'] as num?)?.toInt()) ?? 299;

        final techCity = (row['city'] as String?) ?? 'Nellore';
        final locs = ((row['service_locations'] as List<dynamic>?) ?? [])
            .map((e) => e.toString())
            .toList();

        if (city != null &&
            city.trim().isNotEmpty &&
            techCity.toLowerCase() != city.trim().toLowerCase() &&
            !locs.any(
              (l) => l.toLowerCase().contains(city.trim().toLowerCase()),
            )) {
          continue;
        }
        if (categoryName != null &&
            categoryName != 'All' &&
            categoryName != 'Other' &&
            jobName.toLowerCase() != categoryName.toLowerCase()) {
          continue;
        }

        final fullName =
            (profile?['full_name'] as String?)?.trim().isNotEmpty == true
            ? profile!['full_name'] as String
            : 'LocalFix Pro';
        final expYears = (row['experience_years'] as num?)?.toInt() ?? 1;
        final avgRating = (row['average_rating'] as num?)?.toDouble() ?? 0.0;
        final totalReviews = (row['total_reviews'] as num?)?.toInt() ?? 0;
        final lat =
            (row['latitude'] as num?)?.toDouble() ?? (14.4426 + i * 0.005);
        final lng =
            (row['longitude'] as num?)?.toDouble() ?? (79.9865 + i * 0.004);
        final skills = ((row['skills'] as List<dynamic>?) ?? [])
            .map((e) => e.toString())
            .toList();

        result.add(
          Technician(
            id: row['id'].toString(),
            profileId: row['profile_id']?.toString(),
            name: fullName,
            job: jobName,
            categoryId: catId,
            experience: '$expYears years',
            rating: avgRating > 0 ? avgRating.toStringAsFixed(1) : 'New',
            reviewsCount: totalReviews,
            distance: '${(1.2 + i * 0.8).toStringAsFixed(1)} km',
            distanceKm: 1.2 + i * 0.8,
            price: '₹$startingPrice',
            startingPriceValue: startingPrice,
            initials: _initialsFrom(fullName),
            available: (row['is_available'] as bool?) ?? true,
            latLng: LatLng(lat, lng),
            jobsDone: (row['total_completed_jobs'] as num?)?.toInt() ?? 0,
            onTimeRate: '${(row['on_time_rate'] as num?)?.toInt() ?? 98}%',
            about:
                (row['bio'] as String?) ??
                'Verified local $jobName professional serving $techCity.',
            servicesOffered: skills.isNotEmpty
                ? skills
                : ['$jobName inspection', '$jobName repair', 'Installation'],
            phone: (profile?['phone'] as String?)?.trim() ?? '',
            city: techCity,
            serviceLocations: locs.isNotEmpty ? locs : [techCity],
            skills: skills,
            verificationStatus:
                (row['verification_status'] as String?) ?? 'approved',
            avatarUrl: profile?['avatar_url'] as String?,
          ),
        );
      }
      return result;
    } catch (_) {
      return [];
    }
  }

  Future<TechnicianDashboardSnapshot?> fetchMyTechnicianRecord() async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return null;

    try {
      final rows = await client
          .from('technicians')
          .select('''
            *,
            technician_services(starting_price, service_categories(name))
          ''')
          .eq('profile_id', user.id)
          .limit(1);

      if (rows.isEmpty) return null;
      final row = rows.first;
      final servicesList = (row['technician_services'] as List<dynamic>?) ?? [];
      final firstSvc = servicesList.isNotEmpty
          ? servicesList.first as Map<String, dynamic>
          : null;
      final catName =
          ((firstSvc?['service_categories'] as Map<String, dynamic>?)?['name']
              as String?) ??
          'Electrician';
      final startPrice = (firstSvc?['starting_price'] as num?)?.toInt() ?? 299;

      return TechnicianDashboardSnapshot(
        technicianId: row['id'].toString(),
        isAvailable: (row['is_available'] as bool?) ?? true,
        verificationStatus:
            (row['verification_status'] as String?) ?? 'pending',
        experienceYears: (row['experience_years'] as num?)?.toInt() ?? 5,
        bio: (row['bio'] as String?) ?? '',
        averageRating: (row['average_rating'] as num?)?.toDouble() ?? 0,
        totalReviews: (row['total_reviews'] as num?)?.toInt() ?? 0,
        completedJobs: (row['total_completed_jobs'] as num?)?.toInt() ?? 0,
        skills: ((row['skills'] as List<dynamic>?) ?? [])
            .map((e) => e.toString())
            .toList(),
        serviceLocations: ((row['service_locations'] as List<dynamic>?) ?? [])
            .map((e) => e.toString())
            .toList(),
        workingHours:
            (row['working_hours'] as String?) ?? 'Mon–Sat · 8:00 AM–7:00 PM',
        startingPrice: startPrice,
        primaryCategoryName: catName,
      );
    } catch (_) {
      return null;
    }
  }

  Future<String?> registerOrUpdateTechnician({
    required int experienceYears,
    required String bio,
    required String categoryId,
    required int startingPrice,
    required List<String> skills,
    required List<String> serviceLocations,
    required String city,
    String? workingHours,
    double? latitude,
    double? longitude,
    bool isAvailable = true,
  }) async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return null;

    final existing = await client
        .from('technicians')
        .select('id')
        .eq('profile_id', user.id)
        .limit(1);

    final basePayload = <String, dynamic>{
      'profile_id': user.id,
      'experience_years': experienceYears,
      'bio': bio.trim(),
      'is_available': isAvailable,
    };
    final extendedPayload = <String, dynamic>{
      ...basePayload,
      'skills': skills,
      'service_locations': serviceLocations,
      'city': city.trim(),
      'working_hours': ?workingHours,
      'latitude': ?latitude,
      'longitude': ?longitude,
    };

    String techId;
    if (existing.isEmpty) {
      try {
        final inserted = await client
            .from('technicians')
            .insert(extendedPayload)
            .select('id')
            .single();
        techId = inserted['id'].toString();
      } on PostgrestException {
        final inserted = await client
            .from('technicians')
            .insert(basePayload)
            .select('id')
            .single();
        techId = inserted['id'].toString();
      }
    } else {
      techId = existing.first['id'].toString();
      try {
        await client
            .from('technicians')
            .update(extendedPayload)
            .eq('id', techId);
      } on PostgrestException {
        await client.from('technicians').update(basePayload).eq('id', techId);
      }
    }

    if (categoryId.isNotEmpty) {
      final svcRows = await client
          .from('technician_services')
          .select('id')
          .eq('technician_id', techId)
          .eq('category_id', categoryId)
          .limit(1);
      if (svcRows.isEmpty) {
        await client.from('technician_services').insert({
          'technician_id': techId,
          'category_id': categoryId,
          'starting_price': startingPrice,
        });
      } else {
        await client
            .from('technician_services')
            .update({'starting_price': startingPrice})
            .eq('id', svcRows.first['id']);
      }
    }

    return techId;
  }

  Future<void> setAvailability(String technicianId, bool available) async {
    final client = _client;
    if (client == null) return;
    await client
        .from('technicians')
        .update({'is_available': available})
        .eq('id', technicianId);
  }

  /// Broadcasts real-time technician GPS coordinates to Supabase.
  Future<void> updateLiveLocation(
    String technicianId, {
    required double latitude,
    required double longitude,
    String? city,
  }) async {
    final client = _client;
    if (client == null || technicianId.isEmpty) return;

    final payload = <String, dynamic>{
      'latitude': latitude,
      'longitude': longitude,
      if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
    };
    try {
      await client.from('technicians').update(payload).eq('id', technicianId);
    } on PostgrestException {
      // Ignore gracefully if extended geo columns have not been migrated yet.
    }
  }

  Future<List<VerificationCheck>> fetchVerificationRecords(
    String technicianId,
  ) async {
    final client = _client;
    if (client == null) return [];

    try {
      final rows = await client
          .from('verification_records')
          .select()
          .eq('technician_id', technicianId)
          .order('created_at', ascending: false);

      return rows.map((r) {
        final status = (r['verification_status'] as String?) ?? 'pending';
        return VerificationCheck(
          id: (r['document_type'] as String?) ?? r['id'].toString(),
          title: _labelForDocType(r['document_type'] as String? ?? ''),
          subtitle: (r['admin_notes'] as String?) ?? 'Submitted document',
          statusLabel: status == 'approved'
              ? 'Approved'
              : status == 'rejected'
              ? 'Rejected'
              : 'Under review',
          tone: status == 'approved'
              ? BadgeTone.green
              : status == 'rejected'
              ? BadgeTone.red
              : BadgeTone.amber,
          documentPath: r['document_path'] as String?,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> submitVerificationDocument({
    required String technicianId,
    required String documentType,
    required String documentPath,
  }) async {
    final client = _client;
    if (client == null) return;

    await client.from('verification_records').insert({
      'technician_id': technicianId,
      'document_type': documentType,
      'document_path': documentPath,
      'verification_status': 'pending',
    });
  }

  String _labelForDocType(String type) {
    switch (type) {
      case 'id':
        return 'Identity verification';
      case 'addr':
        return 'Address verification';
      case 'prof':
        return 'Professional documents';
      case 'ref':
        return 'Reference check';
      default:
        return type;
    }
  }

  String _initialsFrom(String name) {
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
