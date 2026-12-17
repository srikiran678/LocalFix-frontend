import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:localfix/core/config/app_config.dart';
import 'package:localfix/core/location/location_service.dart';
import 'package:localfix/core/notifications/notification_permission_service.dart';
import 'package:localfix/features/bookings/data/booking_repository.dart';
import 'package:localfix/main.dart';
import 'package:localfix/models/localfix_models.dart';
import 'package:localfix/providers/localfix_providers.dart';
import 'package:localfix/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLocationService extends LocationService {
  @override
  Future<GpsFixResult> getCurrentLocation() async => const GpsFixResult(
    status: GpsFixStatus.success,
    coordinates: LatLng(14.4378, 79.9850),
  );

  @override
  Stream<LatLng> watchPosition({int distanceFilterMeters = 10}) =>
      const Stream<LatLng>.empty();
}

class _FakeNotificationPermissionService extends NotificationPermissionService {
  bool granted = false;

  @override
  Future<bool> isPermissionGranted() async => granted;

  @override
  Future<bool> requestPermission() async {
    granted = true;
    return true;
  }

  @override
  Future<bool> showLocalNotification({
    required String title,
    required String body,
  }) async =>
      granted;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    AppConfig.setRuntimeMapTilerKey('');
  });

  testWidgets('Customer onboarding, discovery, booking, map tracking, and profile flows work', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          skipInitialSplashProvider.overrideWithValue(true),
          locationServiceProvider.overrideWithValue(_FakeLocationService()),
        ],
        child: const LocalFixApp(skipInitialSplash: true),
      ),
    );
    await tester.pumpAndSettle();

    // Welcome screen -> Skip -> Role selection
    expect(find.text('Trusted help, right nearby.'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    // Role screen -> Continue as Customer -> Login
    expect(find.text('How will you use\nLocalFix?'), findsOneWidget);
    await tester.tap(find.text('Continue as Customer'));
    await tester.pumpAndSettle();

    // Login screen -> Terms modal sheet -> close -> Mobile or email + password with Remember me
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Mobile number or email'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);

    await tester.tap(find.text('Terms of Service'));
    await tester.pumpAndSettle();
    expect(find.text('Close'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    final loginFields = find.byType(TextField);
    expect(loginFields, findsNWidgets(2));
    await tester.enterText(loginFields.at(0), '9876543210');
    await tester.enterText(loginFields.at(1), 'secret12');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in').last);
    await tester.pumpAndSettle();

    // Location screen -> Use my current location -> Home
    expect(find.text('Services near you'), findsOneWidget);
    await tester.tap(find.text('Use my current location'));
    await tester.pumpAndSettle();

    // Home screen
    expect(find.text('Ananya 👋'), findsOneWidget);
    expect(find.text('What do you need?'), findsOneWidget);

    // Tap Electrician category -> Technicians list
    await tester.tap(find.text('Electrician'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pumpAndSettle();

    expect(find.text('Electricians'), findsOneWidget);
    expect(find.text('Ravi Kumar'), findsOneWidget);

    // Open Ravi Kumar profile -> toggle save -> Book service
    await tester.tap(find.text('Ravi Kumar'));
    await tester.pumpAndSettle();
    expect(find.text('Professional profile'), findsOneWidget);

    await tester.tap(find.text('Book service'));
    await tester.pumpAndSettle();

    // 4-step booking wizard
    expect(find.text('What can we help with?'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Tell us what happened'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Choose a convenient time'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Review your request'), findsOneWidget);
    await tester.tap(find.text('Submit booking request'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pumpAndSettle();

    expect(find.text('Request sent!'), findsOneWidget);

    // Track booking -> Booking details sheet -> Track on live map
    await tester.tap(find.text('Track booking'));
    await tester.pumpAndSettle();
    expect(find.text('My bookings'), findsOneWidget);

    await tester.tap(find.text('View details').first);
    await tester.pumpAndSettle();
    expect(find.text('Track on map'), findsOneWidget);

    await tester.tap(find.text('Track on map'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pumpAndSettle();

    // Live Map Discovery shows active tracking banner, technician card, and LIVE GPS status
    expect(find.textContaining('Tracking #LF-'), findsOneWidget);
    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.text('LIVE GPS'), findsOneWidget);
  });

  testWidgets('Technician registration, verification, and full job progress lifecycle work', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          skipInitialSplashProvider.overrideWithValue(true),
          locationServiceProvider.overrideWithValue(_FakeLocationService()),
        ],
        child: const LocalFixApp(skipInitialSplash: true),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Join as Technician'));
    await tester.pumpAndSettle();

    expect(find.text('Create professional profile'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Professional details'), findsOneWidget);
    await tester.tap(find.text('Continue to verification'));
    await tester.pumpAndSettle();

    expect(find.text('Verification'), findsOneWidget);
    await tester.tap(find.text('Identity verification'));
    await tester.pumpAndSettle();
    expect(find.text('Uploaded'), findsOneWidget);

    await tester.tap(find.text('Submit for review'));
    await tester.pumpAndSettle();

    expect(find.text('Your profile is under review'), findsOneWidget);
    await tester.tap(find.text('View dashboard preview'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pumpAndSettle();

    expect(find.text('Verification pending'), findsOneWidget);
    await tester.tap(find.text('Requests'));
    await tester.pumpAndSettle();

    expect(find.text('Booking requests'), findsOneWidget);
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('View accepted job'));
    await tester.pumpAndSettle();

    expect(find.text('Job details'), findsOneWidget);
    expect(find.text('Update GPS'), findsOneWidget);
    await tester.tap(find.text('Mark as On the way'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mark as In progress'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mark as Completed'));
    await tester.pumpAndSettle();

    expect(find.text('Job completed'), findsOneWidget);
  });

  testWidgets('Profile details, addresses, safety center, and notifications work', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          skipInitialSplashProvider.overrideWithValue(true),
          locationServiceProvider.overrideWithValue(_FakeLocationService()),
        ],
        child: const LocalFixApp(skipInitialSplash: true),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue as Customer'));
    await tester.pumpAndSettle();
    final fieldsLogin = find.byType(TextField);
    await tester.enterText(fieldsLogin.at(0), 'ananya@example.com');
    await tester.enterText(fieldsLogin.at(1), 'secret12');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use my current location'));
    await tester.pumpAndSettle();

    // Go to Profile -> Saved addresses -> add address
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved addresses'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ Add new address'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Office');
    await tester.enterText(fields.at(1), '45 Main Road');
    await tester.tap(find.text('Save address'));
    await tester.pumpAndSettle();
    expect(find.text('Office'), findsOneWidget);

    // Back -> Safety center -> Report a concern sheet
    await tester.tap(find.byIcon(Icons.chevron_left_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Safety center'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Report a concern\nTap to report unsafe behavior, pricing disputes, or an identity mismatch.'), 200);
    await tester.tap(find.text('Report a concern\nTap to report unsafe behavior, pricing disputes, or an identity mismatch.'));
    await tester.pumpAndSettle();
    expect(find.text('Submit report'), findsOneWidget);
  });

  test('MapTiler config, distance math, and real-time location movement work', () {
    expect(AppConfig.hasMapTilerKey, isTrue);
    expect(
      AppConfig.mapTileUrlTemplate,
      contains('https://api.maptiler.com/maps/streets-v2-light/256/{z}/{x}/{y}.png?key='),
    );

    AppConfig.setRuntimeMapTilerKey('test_maptiler_key');
    expect(AppConfig.hasMapTilerKey, isTrue);
    expect(
      AppConfig.mapTileUrlTemplate,
      'https://api.maptiler.com/maps/streets-v2-light/256/{z}/{x}/{y}.png?key=test_maptiler_key',
    );

    final state = LocalFixState(skipInitialSplash: true);
    addTearDown(state.dispose);

    final beforeKm = state.selectedTechnician.distanceKm;
    state.simulateLiveTechnicianStep();
    final afterKm = state.selectedTechnician.distanceKm;
    expect(afterKm, lessThan(beforeKm));

    final km = LocationService.calculateDistanceKm(
      const LatLng(14.4378, 79.9850),
      const LatLng(14.4478, 79.9850),
    );
    expect(km, greaterThan(0.9));
    expect(LocationService.formatDistance(0.45), '450 m');
    expect(LocationService.estimateEta(1.0), '~6 min');
  });

  test('Remember me saves and clears mobile/email identifier', () async {
    SharedPreferences.setMockInitialValues({});
    final state1 = LocalFixState(skipInitialSplash: true);
    addTearDown(state1.dispose);
    await state1.reloadRememberedLogin();

    await state1.signInWithMobileOrEmail(
      identifier: '9876543210',
      password: 'password123',
      rememberMe: true,
    );
    expect(state1.rememberedIdentifier, '9876543210');

    final state2 = LocalFixState(skipInitialSplash: true);
    addTearDown(state2.dispose);
    await state2.reloadRememberedLogin();
    expect(state2.rememberMe, isTrue);
    expect(state2.rememberedIdentifier, '9876543210');

    await state2.setRememberMe(false);
    expect(state2.rememberedIdentifier, isEmpty);
  });

  test('Booking status transition rules reject invalid transitions', () {
    expect(
      BookingRepository.allowedTransitions['pending']!.contains('accepted'),
      isTrue,
    );
    expect(
      BookingRepository.allowedTransitions['pending']!.contains('completed'),
      isFalse,
    );
    expect(
      BookingRepository.allowedTransitions['completed']!.isEmpty,
      isTrue,
    );
  });

  testWidgets('Narrow phone (354dp) & large text scale render without overflow', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(354, 792));
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(() {
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    final state = LocalFixState(
      skipInitialSplash: true,
      locationService: _FakeLocationService(),
    );
    addTearDown(state.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          skipInitialSplashProvider.overrideWithValue(true),
          locationServiceProvider.overrideWithValue(_FakeLocationService()),
          localFixStateProvider.overrideWith((ref) => state),
        ],
        child: const LocalFixApp(skipInitialSplash: true),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Welcome & Role & Home & Services & Map & Tech Dashboard all render cleanly
    expect(find.text('Continue'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'WelcomeScreen overflow');

    state.go(AppScreen.role, triggerOverlay: false);
    await tester.pumpAndSettle();
    expect(find.text('Continue as Customer'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'RoleScreen overflow');

    state.go(AppScreen.home, triggerOverlay: false);
    await tester.pumpAndSettle();
    expect(find.text('What do you need?'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'HomeScreen overflow');

    state.go(AppScreen.services, triggerOverlay: false);
    await tester.pumpAndSettle();
    expect(find.text('All services'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'ServicesScreen overflow');

    state.go(AppScreen.map, triggerOverlay: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Mark spot'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'MapScreen overflow');

    state.setRole(UserRole.tech);
    state.go(AppScreen.techDashboard, triggerOverlay: false);
    await tester.pumpAndSettle();
    expect(find.text('New requests'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'TechDashboard overflow');
  });

  test('markPinOnMap updates userLocation and marks hasVerifiedLocation', () async {
    final state = LocalFixState(
      skipInitialSplash: true,
      locationService: _FakeLocationService(),
    );
    addTearDown(state.dispose);

    expect(state.hasVerifiedLocation, isFalse);
    await state.markPinOnMap(const LatLng(14.4426, 79.9865));
    expect(state.hasVerifiedLocation, isTrue);
    expect(state.userLocation.latitude, closeTo(14.4426, 0.0001));
    expect(state.userLocation.longitude, closeTo(79.9865, 0.0001));
  });

  test('System back navigates in-app history instead of exiting on sub-screens', () {
    final state = LocalFixState(
      skipInitialSplash: true,
      locationService: _FakeLocationService(),
    );
    addTearDown(state.dispose);

    state.go(AppScreen.home, triggerOverlay: false);
    state.go(AppScreen.services, triggerOverlay: false);
    state.go(AppScreen.technicians, triggerOverlay: false);

    expect(state.handleSystemBack(), isTrue);
    expect(state.screen, AppScreen.services);

    expect(state.handleSystemBack(), isTrue);
    expect(state.screen, AppScreen.home);

    // Root screen returns false (handled by double-back prompt in router)
    expect(state.handleSystemBack(), isFalse);
  });

  testWidgets('Light & dark mode toggle and notification permission UI work in Settings', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final fakeNotif = _FakeNotificationPermissionService();
    final state = LocalFixState(
      skipInitialSplash: true,
      locationService: _FakeLocationService(),
      notificationPermissionService: fakeNotif,
    );
    addTearDown(state.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          skipInitialSplashProvider.overrideWithValue(true),
          locationServiceProvider.overrideWithValue(_FakeLocationService()),
          notificationPermissionServiceProvider.overrideWithValue(fakeNotif),
          localFixStateProvider.overrideWith((ref) => state),
        ],
        child: const LocalFixApp(skipInitialSplash: true),
      ),
    );
    await tester.pumpAndSettle();

    state.go(AppScreen.profile, triggerOverlay: false);
    await tester.pumpAndSettle();

    expect(find.text('Profile & Settings'), findsOneWidget);
    expect(find.text('Dark mode'), findsOneWidget);
    expect(state.themeMode, ThemeMode.light);

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(state.themeMode, ThemeMode.dark);

    await tester.tap(find.text('Notification preferences'));
    await tester.pumpAndSettle();
    expect(find.text('Allow notification permission'), findsOneWidget);
    await tester.tap(find.text('Allow notifications now'));
    await tester.pumpAndSettle();

    expect(state.notificationPermissionGranted, isTrue);
    expect(find.text('Device notifications are enabled'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
