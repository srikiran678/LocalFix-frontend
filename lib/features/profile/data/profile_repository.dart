import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/localfix_models.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    this.avatarUrl,
    this.city,
    this.address,
    this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String role; // 'customer' | 'technician' | 'admin'
  final String? avatarUrl;
  final String? city;
  final String? address;
  final DateTime? createdAt;

  bool get isTechnician => role == 'technician';
  bool get isAdmin => role == 'admin';

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'LF';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length.clamp(0, 2))
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id']?.toString() ?? '',
      fullName: (map['full_name'] as String?)?.trim().isNotEmpty == true
          ? map['full_name'] as String
          : 'LocalFix User',
      email: (map['email'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      role: (map['role'] as String?) ?? 'customer',
      avatarUrl: map['avatar_url'] as String?,
      city: map['city'] as String?,
      address: map['address'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
    );
  }
}

/// Manages profiles, saved addresses, favorites, and user preferences in Supabase.
class ProfileRepository {
  ProfileRepository(this._client);

  final SupabaseClient? _client;

  Future<UserProfile?> fetchCurrentProfile() async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return null;

    final rows = await client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .limit(1);

    if (rows.isNotEmpty) {
      return UserProfile.fromMap(rows.first);
    }

    // Create default profile if trigger wasn't run on an older account
    final meta = user.userMetadata ?? {};
    final requestedRole = meta['role'] == 'technician'
        ? 'technician'
        : 'customer';
    final fallback = <String, dynamic>{
      'id': user.id,
      'full_name':
          (meta['full_name'] as String?) ??
          (user.email?.split('@').first ?? 'LocalFix User'),
      'email': user.email ?? '',
      'phone': (meta['phone'] as String?) ?? (user.phone ?? ''),
      'role': requestedRole,
    };
    final inserted = await client
        .from('profiles')
        .upsert(fallback)
        .select()
        .single();
    return UserProfile.fromMap(inserted);
  }

  Future<UserProfile?> updateProfile({
    String? fullName,
    String? phone,
    String? city,
    String? address,
    String? avatarUrl,
    UserRole? onboardingRole,
  }) async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return null;

    final updates = <String, dynamic>{
      if (fullName != null) 'full_name': fullName.trim(),
      if (phone != null) 'phone': phone.trim(),
      'avatar_url': ?avatarUrl,
      if (onboardingRole != null)
        'role': onboardingRole == UserRole.tech ? 'technician' : 'customer',
    };

    final extended = <String, dynamic>{
      ...updates,
      if (city != null) 'city': city.trim(),
      if (address != null) 'address': address.trim(),
    };

    try {
      if (extended.isEmpty) return await fetchCurrentProfile();
      final res = await client
          .from('profiles')
          .update(extended)
          .eq('id', user.id)
          .select()
          .single();
      return UserProfile.fromMap(res);
    } on PostgrestException {
      if (updates.isEmpty) return await fetchCurrentProfile();
      final res = await client
          .from('profiles')
          .update(updates)
          .eq('id', user.id)
          .select()
          .single();
      return UserProfile.fromMap(res);
    }
  }

  Future<List<SavedAddress>> fetchAddresses() async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return [];

    try {
      final rows = await client
          .from('addresses')
          .select()
          .eq('customer_id', user.id)
          .order('is_default', ascending: false)
          .order('created_at', ascending: true);

      return rows
          .map(
            (r) => SavedAddress(
              id: r['id']?.toString(),
              label: (r['label'] as String?) ?? 'Home',
              address: (r['full_address'] as String?) ?? '',
              city: (r['city'] as String?) ?? 'Nellore',
              pincode: (r['pincode'] as String?) ?? '524003',
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<SavedAddress?> addAddress({
    required String label,
    required String fullAddress,
    required String city,
    required String pincode,
    double? latitude,
    double? longitude,
    bool isDefault = false,
  }) async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return null;

    final inserted = await client
        .from('addresses')
        .insert({
          'customer_id': user.id,
          'label': label.trim(),
          'full_address': fullAddress.trim(),
          'city': city.trim(),
          'pincode': pincode.trim(),
          'latitude': ?latitude,
          'longitude': ?longitude,
          'is_default': isDefault,
        })
        .select()
        .single();

    return SavedAddress(
      id: inserted['id']?.toString(),
      label: (inserted['label'] as String?) ?? label,
      address: (inserted['full_address'] as String?) ?? fullAddress,
      city: (inserted['city'] as String?) ?? city,
      pincode: (inserted['pincode'] as String?) ?? pincode,
    );
  }

  Future<void> deleteAddress(String id) async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null || id.isEmpty) return;
    await client
        .from('addresses')
        .delete()
        .eq('id', id)
        .eq('customer_id', user.id);
  }

  Future<Set<String>> fetchSavedTechnicianIds() async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return {};

    try {
      final rows = await client
          .from('saved_technicians')
          .select('technician_id')
          .eq('customer_id', user.id);
      return rows.map((r) => r['technician_id'].toString()).toSet();
    } catch (_) {
      return {};
    }
  }

  Future<void> setTechnicianSaved(String technicianId, bool save) async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return;

    try {
      if (save) {
        await client.from('saved_technicians').upsert({
          'customer_id': user.id,
          'technician_id': technicianId,
        });
      } else {
        await client
            .from('saved_technicians')
            .delete()
            .eq('customer_id', user.id)
            .eq('technician_id', technicianId);
      }
    } catch (_) {
      // Graceful fallback if saved_technicians migration is pending
    }
  }
}
