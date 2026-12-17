import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Handles file uploads to Supabase Storage buckets:
/// - `profile-images`
/// - `technician-documents`
/// - `service-images`
class StorageRepository {
  StorageRepository(this._client);

  final SupabaseClient? _client;

  static const String profileImagesBucket = 'profile-images';
  static const String technicianDocsBucket = 'technician-documents';
  static const String serviceImagesBucket = 'service-images';

  static const int maxUploadBytes = 5 * 1024 * 1024; // 5 MB
  static const Set<String> _imageExtensions = {'jpg', 'jpeg', 'png', 'webp'};
  static const Set<String> _docExtensions = {'jpg', 'jpeg', 'png', 'webp', 'pdf'};

  Future<String?> uploadPickedFile({
    required String bucket,
    required XFile file,
    String? subfolder,
  }) async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return null;

    final safeName = file.name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final ext = safeName.contains('.')
        ? safeName.split('.').last.toLowerCase()
        : '';
    final allowed = bucket == technicianDocsBucket
        ? _docExtensions
        : _imageExtensions;
    if (ext.isNotEmpty && !allowed.contains(ext)) {
      throw FormatException(
        'Unsupported file type .$ext. Allowed: ${allowed.join(', ')}.',
      );
    }

    final bytes = await file.readAsBytes();
    if (bytes.length > maxUploadBytes) {
      throw const FormatException('File exceeds the 5 MB upload limit.');
    }

    final prefix = subfolder != null && subfolder.isNotEmpty
        ? '${user.id}/$subfolder'
        : user.id;
    final objectPath =
        '$prefix/${DateTime.now().millisecondsSinceEpoch}_$safeName';

    await client.storage.from(bucket).uploadBinary(
          objectPath,
          Uint8List.fromList(bytes),
          fileOptions: const FileOptions(upsert: true),
        );

    if (bucket == profileImagesBucket) {
      return client.storage.from(bucket).getPublicUrl(objectPath);
    }
    return objectPath;
  }
}
