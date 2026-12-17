import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/location/location_service.dart';
import '../core/notifications/notification_permission_service.dart';
import '../core/supabase/supabase_client_provider.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/bookings/data/booking_repository.dart';
import '../features/notifications/data/notification_repository.dart';
import '../features/profile/data/profile_repository.dart';
import '../features/reviews/data/review_repository.dart';
import '../features/services/data/service_repository.dart';
import '../features/storage/data/storage_repository.dart';
import '../features/technician/data/technician_repository.dart';
import '../state/app_state.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(supabaseClientProvider)),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(supabaseClientProvider)),
);

final technicianRepositoryProvider = Provider<TechnicianRepository>(
  (ref) => TechnicianRepository(ref.watch(supabaseClientProvider)),
);

final serviceRepositoryProvider = Provider<ServiceRepository>(
  (ref) => ServiceRepository(ref.watch(supabaseClientProvider)),
);

final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => BookingRepository(ref.watch(supabaseClientProvider)),
);

final reviewRepositoryProvider = Provider<ReviewRepository>(
  (ref) => ReviewRepository(ref.watch(supabaseClientProvider)),
);

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepository(ref.watch(supabaseClientProvider)),
);

final storageRepositoryProvider = Provider<StorageRepository>(
  (ref) => StorageRepository(ref.watch(supabaseClientProvider)),
);

final locationServiceProvider = Provider<LocationService>(
  (ref) => LocationService(),
);

final notificationPermissionServiceProvider =
    Provider<NotificationPermissionService>(
  (ref) => NotificationPermissionService(),
);

/// Override in tests if `skipInitialSplash: true` is desired.
final skipInitialSplashProvider = Provider<bool>((ref) => false);

final localFixStateProvider = Provider<LocalFixState>((ref) {
  final state = LocalFixState(
    skipInitialSplash: ref.watch(skipInitialSplashProvider),
    supabaseClient: ref.watch(supabaseClientProvider),
    locationService: ref.read(locationServiceProvider),
    notificationPermissionService:
        ref.read(notificationPermissionServiceProvider),
    authRepository: ref.read(authRepositoryProvider),
    profileRepository: ref.read(profileRepositoryProvider),
    technicianRepository: ref.read(technicianRepositoryProvider),
    serviceRepository: ref.read(serviceRepositoryProvider),
    bookingRepository: ref.read(bookingRepositoryProvider),
    reviewRepository: ref.read(reviewRepositoryProvider),
    notificationRepository: ref.read(notificationRepositoryProvider),
    storageRepository: ref.read(storageRepositoryProvider),
  );
  ref.onDispose(state.dispose);
  return state;
});
