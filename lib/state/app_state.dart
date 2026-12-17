import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
import '../models/localfix_models.dart';
import '../theme/app_theme.dart';

/// Central reactive state controller connecting all 22 LocalFix screens
/// to live Supabase Auth, PostgreSQL, Storage, Realtime, and GPS/MapTiler.
///
/// In live mode (`SupabaseBootstrap.isInitialized == true`), zero demo data is
/// uploaded or displayed: lists reflect real Supabase records and clean empty
/// states when no rows exist yet.
class LocalFixState extends ChangeNotifier {
  LocalFixState({
    bool skipInitialSplash = false,
    SupabaseClient? supabaseClient,
    LocationService? locationService,
    NotificationPermissionService? notificationPermissionService,
    AuthRepository? authRepository,
    ProfileRepository? profileRepository,
    TechnicianRepository? technicianRepository,
    ServiceRepository? serviceRepository,
    BookingRepository? bookingRepository,
    ReviewRepository? reviewRepository,
    NotificationRepository? notificationRepository,
    StorageRepository? storageRepository,
  })  : _supabase = supabaseClient,
        _locationService = locationService ?? LocationService(),
        _notifPermService =
            notificationPermissionService ?? NotificationPermissionService(),
        _authRepo = authRepository,
        _profileRepo = profileRepository,
        _techRepo = technicianRepository,
        _serviceRepo = serviceRepository,
        _bookingRepo = bookingRepository,
        _reviewRepo = reviewRepository,
        _notificationRepo = notificationRepository,
        _storageRepo = storageRepository {
    final bool liveMode = SupabaseBootstrap.isInitialized;
    _categories = List.of(_defaultCategories);
    _technicians = liveMode ? [] : List.of(_testTechnicians);
    _bookings = liveMode ? [] : List.of(_testBookings);
    _jobRequests = liveMode ? [] : List.of(_testJobRequests);
    _savedAddresses = liveMode ? [] : List.of(_testSavedAddresses);
    _notifications = liveMode ? [] : List.of(_testNotifications);
    _reviews = liveMode ? [] : List.of(_testReviews);
    _verificationChecks = List.of(_defaultVerificationChecks);
    if (!liveMode) {
      _savedTechnicianIds.add('ravi');
    }

    _booting = !skipInitialSplash;
    if (!skipInitialSplash) {
      _bootTimer = Timer(const Duration(milliseconds: 1400), () {
        _booting = false;
        notifyListeners();
      });
    }

    unawaited(_loadRememberedLogin());
    unawaited(refreshNotificationPermission());
    if (liveMode) {
      unawaited(_bootstrapFromSupabase());
    }
  }

  final SupabaseClient? _supabase;
  final LocationService _locationService;
  final NotificationPermissionService _notifPermService;
  final AuthRepository? _authRepo;
  final ProfileRepository? _profileRepo;
  final TechnicianRepository? _techRepo;
  final ServiceRepository? _serviceRepo;
  final BookingRepository? _bookingRepo;
  final ReviewRepository? _reviewRepo;
  final NotificationRepository? _notificationRepo;
  final StorageRepository? _storageRepo;

  Timer? _bootTimer;
  Timer? _loadingTimer;
  StreamSubscription<dynamic>? _authSub;
  StreamSubscription<LatLng>? _gpsSub;
  RealtimeChannel? _realtimeChannel;
  DateTime? _lastTechLocationPushAt;
  bool _trackingLiveLocation = false;
  bool _detectingLocation = false;
  bool _hasVerifiedLocation = false;
  bool _locationPromptShownThisSession = false;
  GpsFixStatus? _lastGpsStatus;
  String? _locationError;
  String? _trackedBookingId;

  bool _booting = true;
  bool _loading = false;
  bool _authBusy = false;
  bool _bookingBusy = false;
  bool _rememberMe = true;
  String _rememberedIdentifier = '';
  String? _authError;
  String? _authInfo;

  AppScreen _screen = AppScreen.welcome;
  final List<AppScreen> _history = [];
  UserRole _role = UserRole.customer;
  String _profileSection = 'Saved addresses';

  UserProfile? _currentProfile;
  String? _myTechnicianId;
  String _verificationStatus = 'pending';
  int _techCompletedJobsCount = 0;
  double _techAverageRating = 0;

  // Location & discovery state
  String _city = 'Nellore, Andhra Pradesh';
  String _area = 'Magunta Layout';
  String _postalCode = '524003';
  LatLng _userLocation = const LatLng(14.4378, 79.9850);
  String _selectedCategory = 'All';
  String _techFilterChip = 'Available now';
  String _techSort = 'Recommended';
  String _techSearchQuery = '';
  String _serviceSearchQuery = '';
  String _mapSearchQuery = '';
  String _selectedTechnicianId = 'ravi';
  final Set<String> _savedTechnicianIds = {};
  List<CustomerReview> _selectedTechnicianReviews = [];

  // Booking wizard draft state
  int _bookingStep = 1;
  String _draftService = 'Switchboard repair';
  String _draftIssue = '';
  int _draftDateIndex = 1;
  int _draftTimeIndex = 1;
  int _selectedAddressIndex = 0;
  int _draftPhotoCount = 0;
  final List<String> _draftImagePaths = [];
  String _latestBookingId = '';
  BookingItem? _reviewingBooking;

  // Safety, appearance & notification preferences
  ThemeMode _themeMode = ThemeMode.light;
  bool _notificationPermissionGranted = false;
  bool _notificationPromptShownThisSession = false;
  bool _shareLiveLocation = false;
  bool _prefBookingUpdates = true;
  bool _prefMessages = true;
  bool _prefOffers = false;
  bool _prefSecurity = true;
  bool _privacyLocation = true;
  bool _privacyProfileVisibility = true;
  bool _privacyPersonalized = false;
  String _savedUpiId = '';

  // Technician flow state
  bool _techAvailable = true;
  int _techActiveJobStatus = 0;
  String? _activeTechJobId;
  bool _verificationSubmitted = false;
  bool _verificationConsent = true;
  String _techName = '';
  String _techPhone = '';
  String _techEmail = '';
  String _techPrimaryService = 'Electrician';
  String _techExperience = '1 year';
  String _techSkills = '';
  String _techBio = '';
  String _techArea = 'Nellore';
  String _techHours = 'Mon–Sat · 8:00 AM–7:00 PM';
  String _techVisitPrice = 'Starting from ₹299';
  bool _techWorkDaysMonSat = true;
  bool _techWorkDaySun = false;

  late List<ServiceCategory> _categories;
  late List<Technician> _technicians;
  late List<BookingItem> _bookings;
  late List<JobRequest> _jobRequests;
  late List<SavedAddress> _savedAddresses;
  late List<AppNotification> _notifications;
  late List<CustomerReview> _reviews;
  late List<VerificationCheck> _verificationChecks;

  static const List<ServiceCategory> _defaultCategories = [
    ServiceCategory(
      name: 'Electrician',
      symbol: '⚡',
      iconData: Icons.bolt_rounded,
      bgColor: AppColors.amber50,
      fgColor: AppColors.amber700,
      nearbyCount: 0,
      isPopular: true,
    ),
    ServiceCategory(
      name: 'Plumber',
      symbol: '◉',
      iconData: Icons.water_drop_outlined,
      bgColor: AppColors.blue50,
      fgColor: AppColors.blue600,
      nearbyCount: 0,
      isPopular: true,
    ),
    ServiceCategory(
      name: 'AC Repair',
      symbol: '❄',
      iconData: Icons.ac_unit_rounded,
      bgColor: AppColors.cyan50,
      fgColor: AppColors.cyan700,
      nearbyCount: 0,
      isPopular: true,
    ),
    ServiceCategory(
      name: 'Carpenter',
      symbol: '⌁',
      iconData: Icons.handyman_outlined,
      bgColor: AppColors.orange50,
      fgColor: AppColors.orange700,
      nearbyCount: 0,
    ),
    ServiceCategory(
      name: 'Painter',
      symbol: '◒',
      iconData: Icons.format_paint_outlined,
      bgColor: AppColors.violet50,
      fgColor: AppColors.violet700,
      nearbyCount: 0,
    ),
    ServiceCategory(
      name: 'Appliances',
      symbol: '▣',
      iconData: Icons.kitchen_outlined,
      bgColor: AppColors.rose50,
      fgColor: AppColors.rose700,
      nearbyCount: 0,
    ),
    ServiceCategory(
      name: 'RO Service',
      symbol: '◇',
      iconData: Icons.water_outlined,
      bgColor: AppColors.sky50,
      fgColor: AppColors.sky700,
      nearbyCount: 0,
    ),
    ServiceCategory(
      name: 'Cleaning',
      symbol: '✦',
      iconData: Icons.cleaning_services_outlined,
      bgColor: AppColors.emerald50,
      fgColor: AppColors.emerald700,
      nearbyCount: 0,
    ),
    ServiceCategory(
      name: 'Mechanic',
      symbol: '◈',
      iconData: Icons.build_circle_outlined,
      bgColor: AppColors.slate100,
      fgColor: AppColors.slate700,
      nearbyCount: 0,
    ),
    ServiceCategory(
      name: 'Other',
      symbol: '•••',
      iconData: Icons.more_horiz_rounded,
      bgColor: AppColors.tealSoft,
      fgColor: AppColors.tealPrimary,
      nearbyCount: 0,
    ),
  ];

  // Offline widget-test fixtures (never used when Supabase is initialized)
  static const List<Technician> _testTechnicians = [
    Technician(
      id: 'ravi',
      name: 'Ravi Kumar',
      job: 'Electrician',
      experience: '8 years',
      rating: '4.9',
      reviewsCount: 124,
      distance: '1.2 km',
      distanceKm: 1.2,
      price: '₹299',
      startingPriceValue: 299,
      initials: 'RK',
      available: true,
      latLng: LatLng(14.4426, 79.9865),
      jobsDone: 342,
      onTimeRate: '98%',
      about: 'Residential electrician specialising in wiring and switchboards.',
      servicesOffered: [
        'Switchboard repair',
        'Fan installation',
        'Wiring repair',
      ],
      phone: '+91 98765 43210',
    ),
  ];

  static const List<BookingItem> _testBookings = [
    BookingItem(
      id: '#LF-2406128',
      serviceName: 'Switchboard repair',
      technicianId: 'ravi',
      technicianName: 'Ravi Kumar',
      technicianJob: 'Electrician',
      technicianInitials: 'RK',
      scheduleLabel: 'Tomorrow · 10:30 AM',
      address: '22/4, Magunta Layout, Nellore 524003',
      issueDescription: 'Switchboard repair',
      estimateLabel: 'Starts at ₹299',
      status: BookingStatus.upcoming,
      rawStatus: 'pending',
    ),
  ];

  static const List<JobRequest> _testJobRequests = [
    JobRequest(
      id: 'req-1',
      bookingId: '#LF-2406128',
      title: 'Switchboard repair',
      description: 'Main switchboard buzzing sound.',
      customerName: 'Ananya Reddy',
      area: 'Magunta Layout',
      address: '22/4, Magunta Layout',
      preferredTime: 'Tomorrow · 10:30 AM',
      createdAgo: '8 min ago',
      status: RequestStatus.pending,
    ),
  ];

  static const List<SavedAddress> _testSavedAddresses = [
    SavedAddress(
      label: 'Home',
      address: '22/4, Magunta Layout, Nellore 524003',
    ),
  ];

  static const List<AppNotification> _testNotifications = [];
  static const List<CustomerReview> _testReviews = [];

  static const List<VerificationCheck> _defaultVerificationChecks = [
    VerificationCheck(
      id: 'id',
      title: 'Identity verification',
      subtitle: 'Government-issued ID',
      statusLabel: 'Not Submitted',
      tone: BadgeTone.slate,
    ),
    VerificationCheck(
      id: 'addr',
      title: 'Address verification',
      subtitle: 'Recent address proof',
      statusLabel: 'Not Submitted',
      tone: BadgeTone.slate,
    ),
    VerificationCheck(
      id: 'prof',
      title: 'Professional documents',
      subtitle: 'Licence or certificate, if relevant',
      statusLabel: 'Not Submitted',
      tone: BadgeTone.slate,
    ),
    VerificationCheck(
      id: 'ref',
      title: 'Reference check',
      subtitle: 'One professional reference',
      statusLabel: 'Not Submitted',
      tone: BadgeTone.slate,
    ),
  ];

  // Getters
  bool get booting => _booting;
  bool get loading => _loading;
  bool get authBusy => _authBusy;
  bool get bookingBusy => _bookingBusy;
  bool get rememberMe => _rememberMe;
  String get rememberedIdentifier => _rememberedIdentifier;
  String? get authError => _authError;
  String? get authInfo => _authInfo;
  bool get isSignedIn => _authRepo?.currentSession != null;
  bool get isLiveMode => SupabaseBootstrap.isInitialized;

  AppScreen get screen => _screen;
  UserRole get role => _role;
  bool get isTech => _role == UserRole.tech;
  String get profileSection => _profileSection;
  UserProfile? get currentProfile => _currentProfile;
  String get customerDisplayName =>
      _currentProfile?.fullName ?? (isLiveMode ? 'Guest' : 'Ananya Reddy');
  String get customerFirstName =>
      customerDisplayName.trim().split(RegExp(r'\s+')).first;
  String get customerInitials =>
      _currentProfile?.initials ?? (isLiveMode ? 'LF' : 'AN');
  String get customerPhone =>
      (_currentProfile?.phone.isNotEmpty == true)
          ? _currentProfile!.phone
          : (isLiveMode ? 'Sign in to add phone' : '+91 ••••• 43210');
  String get verificationStatus => _verificationStatus;
  int get techCompletedJobsCount => _techCompletedJobsCount;
  String get techRatingDisplay =>
      _techAverageRating > 0 ? _techAverageRating.toStringAsFixed(1) : 'New';

  List<ServiceCategory> get categories => _categories;
  List<Technician> get technicians => _technicians;

  String get city => _city;
  String get cityShort {
    final part = _city.split(',').first.trim();
    return part.isNotEmpty ? part : _city;
  }

  String get area => _area;
  String get locationSummary =>
      _area.toLowerCase() == cityShort.toLowerCase() ? _area : '$_area, $cityShort';
  String get postalCode => _postalCode;
  LatLng get userLocation => _userLocation;
  bool get trackingLiveLocation => _trackingLiveLocation;
  bool get detectingLocation => _detectingLocation;
  bool get hasVerifiedLocation => _hasVerifiedLocation;
  bool get locationPromptShownThisSession => _locationPromptShownThisSession;
  GpsFixStatus? get lastGpsStatus => _lastGpsStatus;
  String? get locationError => _locationError;
  String? get trackedBookingId => _trackedBookingId;
  String? get currentAvatarUrl => _currentProfile?.avatarUrl;
  String get techInitials {
    final parts = techName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'LF';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length.clamp(0, 2))
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get selectedCategory => _selectedCategory;
  String get techFilterChip => _techFilterChip;
  String get techSort => _techSort;
  String get techSearchQuery => _techSearchQuery;
  String get serviceSearchQuery => _serviceSearchQuery;
  String get mapSearchQuery => _mapSearchQuery;
  Set<String> get savedTechnicianIds => _savedTechnicianIds;
  List<CustomerReview> get selectedTechnicianReviews =>
      List.unmodifiable(_selectedTechnicianReviews);

  Technician? get selectedTechnicianOrNull {
    if (_technicians.isEmpty) return null;
    for (final t in _technicians) {
      if (t.id == _selectedTechnicianId) return t;
    }
    return _technicians.first;
  }

  Technician get selectedTechnician =>
      selectedTechnicianOrNull ??
      const Technician(
        id: '',
        name: 'No technician selected',
        job: 'Service',
        experience: '—',
        rating: 'New',
        reviewsCount: 0,
        distance: '—',
        distanceKm: 0,
        price: 'On inspection',
        startingPriceValue: 0,
        initials: 'LF',
        available: false,
        latLng: LatLng(14.4378, 79.9850),
        jobsDone: 0,
        onTimeRate: '—',
        about: '',
        servicesOffered: ['General inspection'],
        phone: '',
      );

  List<Technician> get filteredTechnicians {
    final list = _technicians.where((t) {
      if (_selectedCategory != 'All' &&
          _selectedCategory != 'Other' &&
          t.job.toLowerCase() != _selectedCategory.toLowerCase()) {
        return false;
      }
      if (_techSearchQuery.trim().isNotEmpty) {
        final q = _techSearchQuery.trim().toLowerCase();
        final matchesSkills =
            t.skills.any((s) => s.toLowerCase().contains(q));
        if (!t.name.toLowerCase().contains(q) &&
            !t.job.toLowerCase().contains(q) &&
            !matchesSkills) {
          return false;
        }
      }
      if (_techFilterChip == 'Available now' && !t.available) {
        return false;
      }
      if (_techFilterChip == 'Within 3 km' && t.distanceKm > 3.0) {
        return false;
      }
      return true;
    }).toList();

    if (_techSort == 'Top rated') {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (_techSort == 'Nearest') {
      list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    } else if (_techSort == 'Lowest price') {
      list.sort((a, b) => a.startingPriceValue.compareTo(b.startingPriceValue));
    }
    return list;
  }

  List<ServiceCategory> get filteredCategories {
    if (_serviceSearchQuery.trim().isEmpty) return _categories;
    final q = _serviceSearchQuery.trim().toLowerCase();
    return _categories
        .where((c) => c.name.toLowerCase().contains(q))
        .toList();
  }

  List<Technician> get mapFilteredTechnicians {
    return _technicians.where((t) {
      if (_selectedCategory != 'All' &&
          t.job.toLowerCase() != _selectedCategory.toLowerCase()) {
        return false;
      }
      if (_mapSearchQuery.trim().isNotEmpty) {
        final q = _mapSearchQuery.trim().toLowerCase();
        if (!t.name.toLowerCase().contains(q) &&
            !t.job.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  int get bookingStep => _bookingStep;
  String get draftService => _draftService;
  String get draftIssue => _draftIssue;
  int get draftDateIndex => _draftDateIndex;
  int get draftTimeIndex => _draftTimeIndex;
  int get selectedAddressIndex => _selectedAddressIndex;
  int get draftPhotoCount => _draftPhotoCount;
  String get latestBookingId => _latestBookingId;
  BookingItem? get reviewingBooking => _reviewingBooking;

  List<BookingItem> get bookings => List.unmodifiable(_bookings);
  List<JobRequest> get jobRequests => List.unmodifiable(_jobRequests);
  int get pendingRequestsCount =>
      _jobRequests.where((r) => r.status == RequestStatus.pending).length;
  int get activeJobsCount =>
      _jobRequests.where((r) => r.status == RequestStatus.accepted).length;

  JobRequest? get activeTechJob {
    if (_jobRequests.isEmpty) return null;
    if (_activeTechJobId != null) {
      for (final r in _jobRequests) {
        if (r.id == _activeTechJobId) return r;
      }
    }
    for (final r in _jobRequests) {
      if (r.status == RequestStatus.accepted) return r;
    }
    return _jobRequests.first;
  }

  List<SavedAddress> get savedAddresses => List.unmodifiable(_savedAddresses);
  List<AppNotification> get activeNotifications =>
      _notifications.where((n) => n.forTech == isTech).toList();
  int get unreadNotificationCount =>
      activeNotifications.where((n) => !n.isRead).length;
  List<CustomerReview> get reviews => List.unmodifiable(_reviews);
  List<VerificationCheck> get verificationChecks =>
      List.unmodifiable(_verificationChecks);

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get notificationPermissionGranted => _notificationPermissionGranted;
  bool get notificationPromptShownThisSession =>
      _notificationPromptShownThisSession;
  bool get shareLiveLocation => _shareLiveLocation;
  bool get prefBookingUpdates => _prefBookingUpdates;
  bool get prefMessages => _prefMessages;
  bool get prefOffers => _prefOffers;
  bool get prefSecurity => _prefSecurity;
  bool get privacyLocation => _privacyLocation;
  bool get privacyProfileVisibility => _privacyProfileVisibility;
  bool get privacyPersonalized => _privacyPersonalized;
  String get savedUpiId => _savedUpiId;

  bool get techAvailable => _techAvailable;
  int get techActiveJobStatus => _techActiveJobStatus;
  bool get verificationSubmitted => _verificationSubmitted;
  bool get verificationConsent => _verificationConsent;
  String get techName =>
      _techName.isNotEmpty ? _techName : customerDisplayName;
  String get techPhone => _techPhone;
  String get techEmail => _techEmail;
  String get techPrimaryService => _techPrimaryService;
  String get techExperience => _techExperience;
  String get techSkills => _techSkills;
  String get techBio => _techBio;
  String get techArea => _techArea;
  String get techHours => _techHours;
  String get techVisitPrice => _techVisitPrice;
  bool get techWorkDaysMonSat => _techWorkDaysMonSat;
  bool get techWorkDaySun => _techWorkDaySun;

  // Supabase bootstrap & data refresh
  Future<void> _bootstrapFromSupabase() async {
    await refreshPublicData();
    if (_authRepo?.currentSession != null) {
      await _loadAuthenticatedUserData(navigateOnRestore: true);
    }
    _subscribeRealtime();
    _authSub = _authRepo?.onAuthStateChange.listen((event) {
      if (event.session != null) {
        _subscribeRealtime();
      } else {
        unawaited(_unsubscribeRealtime());
      }
      notifyListeners();
    });
  }

  Future<void> refreshPublicData() async {
    final cats = await _serviceRepo?.fetchCategories() ?? [];
    final liveTechs = await _techRepo?.fetchApprovedTechnicians();
    if (liveTechs != null) {
      _technicians = _withRecalculatedDistances(liveTechs);
      if (_technicians.isNotEmpty &&
          !_technicians.any((t) => t.id == _selectedTechnicianId)) {
        _selectedTechnicianId = _technicians.first.id;
      }
    }
    if (cats.isNotEmpty) {
      _categories = _withCategoryCounts(cats);
    } else if (isLiveMode) {
      _categories = _withCategoryCounts(_categories);
    }
    notifyListeners();
  }

  List<Technician> _withRecalculatedDistances(List<Technician> items) {
    return items.map((t) {
      final km = LocationService.calculateDistanceKm(_userLocation, t.latLng);
      return t.copyWith(
        distanceKm: km,
        distance: LocationService.formatDistance(km),
      );
    }).toList();
  }

  List<ServiceCategory> _withCategoryCounts(List<ServiceCategory> cats) {
    return cats.map((cat) {
      final count = _technicians.where((t) {
        if (cat.name == 'Other') return true;
        return t.job.toLowerCase() == cat.name.toLowerCase();
      }).length;
      return cat.copyWith(nearbyCount: count);
    }).toList();
  }

  Future<void> _refreshSignedInActivity() async {
    if (!isSignedIn) return;
    try {
      if (isTech) {
        final snap = await _techRepo?.fetchMyTechnicianRecord();
        if (snap != null) {
          _myTechnicianId = snap.technicianId;
          _techAvailable = snap.isAvailable;
          _verificationStatus = snap.verificationStatus;
          _techCompletedJobsCount = snap.completedJobs;
          _techAverageRating = snap.averageRating;
          _jobRequests =
              await _bookingRepo?.fetchTechnicianBookings(snap.technicianId) ??
                  [];
        }
      } else {
        _bookings = await _bookingRepo?.fetchCustomerBookings() ?? [];
      }
      _notifications =
          await _notificationRepo?.fetchMyNotifications(isTech: isTech) ?? [];
      notifyListeners();
    } catch (_) {
      // Keep UI responsive if transient realtime fetch fails
    }
  }

  void _subscribeRealtime() {
    final client = _supabase;
    if (client == null || !isLiveMode) return;
    if (_realtimeChannel != null) return;

    try {
      _realtimeChannel = client
          .channel('localfix_live')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'technicians',
            callback: _handleTechnicianRealtime,
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'bookings',
            callback: (_) => unawaited(_refreshSignedInActivity()),
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'notifications',
            callback: (payload) {
              if (payload.eventType == PostgresChangeEvent.insert &&
                  _notificationPermissionGranted &&
                  _prefBookingUpdates) {
                final rec = payload.newRecord;
                final title = (rec['title'] as String?) ?? 'LocalFix Update';
                final body = (rec['body'] as String?) ??
                    (rec['message'] as String?) ??
                    'You have a new update.';
                unawaited(
                  _notifPermService.showLocalNotification(
                    title: title,
                    body: body,
                  ),
                );
              }
              unawaited(_refreshSignedInActivity());
            },
          )
          .subscribe();
    } catch (_) {
      // Safe fallback when realtime socket is unavailable
    }
  }

  Future<void> _unsubscribeRealtime() async {
    final channel = _realtimeChannel;
    _realtimeChannel = null;
    if (channel != null && _supabase != null) {
      try {
        await _supabase.removeChannel(channel);
      } catch (_) {}
    }
  }

  void _handleTechnicianRealtime(PostgresChangePayload payload) {
    final newRec = payload.newRecord;
    final id = newRec['id']?.toString();
    if (id != null && id.isNotEmpty) {
      final idx = _technicians.indexWhere((t) => t.id == id);
      if (idx != -1 && payload.eventType == PostgresChangeEvent.update) {
        final cur = _technicians[idx];
        final lat = (newRec['latitude'] as num?)?.toDouble();
        final lng = (newRec['longitude'] as num?)?.toDouble();
        final nextPos = (lat != null && lng != null)
            ? LatLng(lat, lng)
            : cur.latLng;
        final km = LocationService.calculateDistanceKm(_userLocation, nextPos);
        _technicians[idx] = cur.copyWith(
          available: (newRec['is_available'] as bool?) ?? cur.available,
          latLng: nextPos,
          distanceKm: km,
          distance: LocationService.formatDistance(km),
          verificationStatus:
              (newRec['verification_status'] as String?) ??
                  cur.verificationStatus,
        );
        notifyListeners();
        return;
      }
    }
    unawaited(refreshPublicData());
  }

  Future<void> _loadAuthenticatedUserData({
    bool navigateOnRestore = false,
  }) async {
    try {
      final profile = await _profileRepo?.fetchCurrentProfile();
      if (profile == null) return;
      _currentProfile = profile;
      if (profile.city != null && profile.city!.isNotEmpty) {
        _area = profile.city!;
      }

      if (profile.isTechnician) {
        _role = UserRole.tech;
        _techName = profile.fullName;
        _techEmail = profile.email;
        _techPhone = profile.phone;
        final snap = await _techRepo?.fetchMyTechnicianRecord();
        if (snap != null) {
          _myTechnicianId = snap.technicianId;
          _techAvailable = snap.isAvailable;
          _verificationStatus = snap.verificationStatus;
          _techCompletedJobsCount = snap.completedJobs;
          _techAverageRating = snap.averageRating;
          _techExperience = '${snap.experienceYears} years';
          _techBio = snap.bio;
          _techPrimaryService = snap.primaryCategoryName;
          _techVisitPrice = 'Starting from ₹${snap.startingPrice}';
          _techSkills = snap.skills.join(', ');
          if (snap.serviceLocations.isNotEmpty) {
            _techArea = snap.serviceLocations.join(', ');
          }
          _techHours = snap.workingHours;

          final recs =
              await _techRepo?.fetchVerificationRecords(snap.technicianId) ?? [];
          if (recs.isNotEmpty) {
            _verificationChecks = recs;
            _verificationSubmitted = true;
          }
          _jobRequests =
              await _bookingRepo?.fetchTechnicianBookings(snap.technicianId) ??
                  [];
        }
      } else {
        _role = UserRole.customer;
        _bookings = await _bookingRepo?.fetchCustomerBookings() ?? [];
        _savedAddresses = await _profileRepo?.fetchAddresses() ?? [];
        final savedIds =
            await _profileRepo?.fetchSavedTechnicianIds() ?? {};
        _savedTechnicianIds
          ..clear()
          ..addAll(savedIds);
        _reviews = await _reviewRepo?.fetchMyReviews() ?? [];
      }

      _notifications =
          await _notificationRepo?.fetchMyNotifications(isTech: isTech) ?? [];

      if (navigateOnRestore) {
        if (isTech && _myTechnicianId == null) {
          _screen = AppScreen.techRegister;
        } else {
          _screen = isTech ? AppScreen.techDashboard : AppScreen.home;
        }
      }
      notifyListeners();
    } catch (_) {
      // Keep UI responsive on transient network errors
    }
  }

  // Auth actions
  void clearAuthMessages() {
    _authError = null;
    _authInfo = null;
    notifyListeners();
  }

  static const _prefRememberMeKey = 'localfix_remember_me';
  static const _prefRememberedIdentifierKey = 'localfix_remembered_identifier';
  static const _prefRememberedRoleKey = 'localfix_remembered_role';
  static const _prefThemeModeKey = 'localfix_theme_mode';

  Future<void> _loadRememberedLogin() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedRemember = prefs.getBool(_prefRememberMeKey);
      if (savedRemember != null) {
        _rememberMe = savedRemember;
      }
      final savedId = prefs.getString(_prefRememberedIdentifierKey) ?? '';
      if (_rememberMe && _rememberedIdentifier.isEmpty && savedId.isNotEmpty) {
        _rememberedIdentifier = savedId;
      }
      final savedRole = prefs.getString(_prefRememberedRoleKey);
      if (savedRole == 'technician') {
        _role = UserRole.tech;
      }
      final savedTheme = prefs.getString(_prefThemeModeKey);
      if (savedTheme == 'dark') {
        _themeMode = ThemeMode.dark;
      } else if (savedTheme == 'system') {
        _themeMode = ThemeMode.system;
      } else {
        _themeMode = ThemeMode.light;
      }
      notifyListeners();
    } catch (_) {
      // Safe fallback in headless tests without SharedPreferences channel mock.
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = switch (mode) {
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
        ThemeMode.light => 'light',
      };
      await prefs.setString(_prefThemeModeKey, raw);
    } catch (_) {}
  }

  void markNotificationPromptShown() {
    _notificationPromptShownThisSession = true;
  }

  Future<void> refreshNotificationPermission() async {
    final granted = await _notifPermService.isPermissionGranted();
    if (granted != _notificationPermissionGranted) {
      _notificationPermissionGranted = granted;
      notifyListeners();
    }
  }

  Future<bool> requestNotificationPermission({
    bool sendConfirmationAlert = true,
  }) async {
    _notificationPromptShownThisSession = true;
    final granted = await _notifPermService.requestPermission();
    _notificationPermissionGranted = granted;
    notifyListeners();
    if (granted && sendConfirmationAlert) {
      unawaited(
        _notifPermService.showLocalNotification(
          title: 'LocalFix notifications active',
          body:
              'You will receive booking confirmations, technician arrival alerts, and verification updates here.',
        ),
      );
    }
    return granted;
  }

  Future<bool> openSystemNotificationSettings() =>
      _notifPermService.openSystemNotificationSettings();

  Future<void> reloadRememberedLogin() => _loadRememberedLogin();

  Future<void> setRememberMe(bool value) async {
    _rememberMe = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefRememberMeKey, value);
      if (!value) {
        _rememberedIdentifier = '';
        await prefs.remove(_prefRememberedIdentifierKey);
      }
    } catch (_) {}
  }

  Future<void> _persistRememberedLogin(String identifier) async {
    final trimmed = identifier.trim();
    _rememberedIdentifier = _rememberMe ? trimmed : '';
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefRememberMeKey, _rememberMe);
      await prefs.setString(
        _prefRememberedRoleKey,
        _role == UserRole.tech ? 'technician' : 'customer',
      );
      if (_rememberMe && trimmed.isNotEmpty) {
        await prefs.setString(_prefRememberedIdentifierKey, trimmed);
      } else {
        await prefs.remove(_prefRememberedIdentifierKey);
      }
    } catch (_) {}
  }

  Future<bool> signInWithMobileOrEmail({
    required String identifier,
    required String password,
    bool? rememberMe,
  }) async {
    if (rememberMe != null) {
      _rememberMe = rememberMe;
    }
    final repo = _authRepo;
    if (repo == null || !SupabaseBootstrap.isInitialized) {
      await _persistRememberedLogin(identifier);
      go(_role == UserRole.tech ? AppScreen.techRegister : AppScreen.location);
      return true;
    }
    _authBusy = true;
    _authError = null;
    _authInfo = null;
    notifyListeners();
    try {
      await repo.signInWithMobileOrEmail(
        identifier: identifier,
        password: password,
      );
      await _persistRememberedLogin(identifier);
      await _loadAuthenticatedUserData();
      _authBusy = false;
      if (isTech) {
        go(
          _myTechnicianId == null
              ? AppScreen.techRegister
              : AppScreen.techDashboard,
        );
      } else {
        go(AppScreen.location);
      }
      return true;
    } on AuthExceptionFriendly catch (e) {
      _authError = e.message;
      _authBusy = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) => signInWithMobileOrEmail(identifier: email, password: password);

  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    bool? rememberMe,
  }) async {
    if (rememberMe != null) {
      _rememberMe = rememberMe;
    }
    final repo = _authRepo;
    if (repo == null || !SupabaseBootstrap.isInitialized) {
      await _persistRememberedLogin(
        phone.trim().isNotEmpty ? phone.trim() : email.trim(),
      );
      go(_role == UserRole.tech ? AppScreen.techRegister : AppScreen.location);
      return true;
    }
    _authBusy = true;
    _authError = null;
    _authInfo = null;
    notifyListeners();
    try {
      final res = await repo.signUpWithEmail(
        email: email,
        password: password,
        fullName: fullName,
        phone: phone,
        role: _role,
        city: _area,
      );
      await _persistRememberedLogin(
        email.trim().isNotEmpty ? email.trim() : phone.trim(),
      );
      _authBusy = false;
      if (res.session == null) {
        _authInfo =
            'Account created! Please confirm your email address, then sign in.';
        notifyListeners();
        return true;
      }
      await _loadAuthenticatedUserData();
      go(_role == UserRole.tech ? AppScreen.techRegister : AppScreen.location);
      return true;
    } on AuthExceptionFriendly catch (e) {
      _authError = e.message;
      _authBusy = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> sendPasswordRecovery(String email) async {
    final repo = _authRepo;
    if (repo == null || !SupabaseBootstrap.isInitialized) {
      _authInfo = 'Password reset instructions sent to $email.';
      notifyListeners();
      return true;
    }
    _authBusy = true;
    _authError = null;
    _authInfo = null;
    notifyListeners();
    try {
      await repo.sendPasswordRecovery(email: email);
      _authInfo = 'Password recovery email sent to $email.';
      _authBusy = false;
      notifyListeners();
      return true;
    } on AuthExceptionFriendly catch (e) {
      _authError = e.message;
      _authBusy = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> sendPhoneOtp(String phone) async {
    final repo = _authRepo;
    if (repo == null || !SupabaseBootstrap.isInitialized) {
      return true;
    }
    _authBusy = true;
    _authError = null;
    _authInfo = null;
    notifyListeners();
    try {
      await repo.sendPhoneOtp(phone: phone);
      _authBusy = false;
      notifyListeners();
      return true;
    } on AuthExceptionFriendly catch (e) {
      _authError = e.message;
      _authBusy = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> verifyPhoneOtp(String phone, String code) async {
    final repo = _authRepo;
    if (repo == null || !SupabaseBootstrap.isInitialized) {
      go(AppScreen.location);
      return true;
    }
    _authBusy = true;
    _authError = null;
    notifyListeners();
    try {
      await repo.verifyPhoneOtp(phone: phone, token: code);
      await _loadAuthenticatedUserData();
      _authBusy = false;
      go(isTech ? AppScreen.techDashboard : AppScreen.location);
      return true;
    } on AuthExceptionFriendly catch (e) {
      _authError = e.message;
      _authBusy = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await stopLiveLocationTracking();
    await _unsubscribeRealtime();
    await _authRepo?.signOut();
    _currentProfile = null;
    _myTechnicianId = null;
    _trackedBookingId = null;
    _verificationSubmitted = false;
    _verificationStatus = 'pending';
    _bookings = isLiveMode ? [] : List.of(_testBookings);
    _jobRequests = isLiveMode ? [] : List.of(_testJobRequests);
    _savedAddresses = isLiveMode ? [] : List.of(_testSavedAddresses);
    _notifications = isLiveMode ? [] : List.of(_testNotifications);
    _reviews = isLiveMode ? [] : List.of(_testReviews);
    _savedTechnicianIds.clear();
    _role = UserRole.customer;
    go(AppScreen.role, triggerOverlay: false);
  }

  // Navigation & actions
  void go(AppScreen next, {bool triggerOverlay = true}) {
    if (_screen != next) {
      if (next == AppScreen.home ||
          next == AppScreen.techDashboard ||
          next == AppScreen.welcome) {
        _history.clear();
      } else {
        _history.add(_screen);
      }
      _screen = next;
    }
    if (triggerOverlay &&
        const {
          AppScreen.technicians,
          AppScreen.map,
          AppScreen.confirmed,
          AppScreen.techDashboard,
        }.contains(next)) {
      _loadingTimer?.cancel();
      _loading = true;
      notifyListeners();
      _loadingTimer = Timer(const Duration(milliseconds: 550), () {
        _loading = false;
        notifyListeners();
      });
    } else {
      notifyListeners();
    }
  }

  void goBack([AppScreen fallback = AppScreen.home]) {
    if (_history.isNotEmpty) {
      _screen = _history.removeLast();
    } else {
      _screen = fallback;
    }
    _loading = false;
    notifyListeners();
  }

  /// Handles Android system Back / predictive-back gestures.
  /// Returns `true` when navigation stayed inside the app, or `false` when on
  /// a root screen (`welcome`, `home`, `techDashboard`).
  bool handleSystemBack() {
    if (_screen == AppScreen.booking && _bookingStep > 1) {
      setBookingStep(_bookingStep - 1);
      return true;
    }

    if (const {
      AppScreen.welcome,
      AppScreen.home,
      AppScreen.techDashboard,
    }.contains(_screen)) {
      return false;
    }

    if (_history.isNotEmpty) {
      goBack();
      return true;
    }

    switch (_screen) {
      case AppScreen.role:
        go(AppScreen.welcome, triggerOverlay: false);
        return true;
      case AppScreen.login:
      case AppScreen.techRegister:
        go(AppScreen.role, triggerOverlay: false);
        return true;
      case AppScreen.location:
        go(
          isSignedIn ? AppScreen.home : AppScreen.login,
          triggerOverlay: false,
        );
        return true;
      case AppScreen.verification:
        go(AppScreen.techRegister, triggerOverlay: false);
        return true;
      case AppScreen.requests:
      case AppScreen.jobs:
        go(AppScreen.techDashboard, triggerOverlay: false);
        return true;
      case AppScreen.notifications:
      case AppScreen.profile:
      case AppScreen.safety:
      case AppScreen.profileDetail:
        go(
          isTech ? AppScreen.techDashboard : AppScreen.home,
          triggerOverlay: false,
        );
        return true;
      case AppScreen.booking:
      case AppScreen.confirmed:
        go(AppScreen.technician, triggerOverlay: false);
        return true;
      case AppScreen.technician:
      case AppScreen.map:
        go(AppScreen.technicians, triggerOverlay: false);
        return true;
      case AppScreen.review:
        go(AppScreen.bookings, triggerOverlay: false);
        return true;
      case AppScreen.services:
      case AppScreen.technicians:
      case AppScreen.bookings:
        go(AppScreen.home, triggerOverlay: false);
        return true;
      case AppScreen.welcome:
      case AppScreen.home:
      case AppScreen.techDashboard:
        return false;
    }
  }

  void setRole(UserRole role) {
    _role = role;
    if (isSignedIn) {
      unawaited(_profileRepo?.updateProfile(onboardingRole: role));
    }
    notifyListeners();
  }

  void openProfileDetail(String section) {
    _profileSection = section;
    go(AppScreen.profileDetail, triggerOverlay: false);
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setTechFilterChip(String chip) {
    _techFilterChip = _techFilterChip == chip ? 'All' : chip;
    notifyListeners();
  }

  void cycleTechSort() {
    const order = ['Recommended', 'Top rated', 'Nearest', 'Lowest price'];
    final idx = order.indexOf(_techSort);
    _techSort = order[(idx + 1) % order.length];
    notifyListeners();
  }

  void setTechSearchQuery(String value) {
    _techSearchQuery = value;
    notifyListeners();
  }

  void setServiceSearchQuery(String value) {
    _serviceSearchQuery = value;
    notifyListeners();
  }

  void setMapSearchQuery(String value) {
    _mapSearchQuery = value;
    notifyListeners();
  }

  void selectTechnician(String id) {
    _selectedTechnicianId = id;
    final tech = selectedTechnicianOrNull;
    if (tech != null && tech.servicesOffered.isNotEmpty) {
      _draftService = tech.servicesOffered.first;
    }
    _selectedTechnicianReviews = [];
    if (isLiveMode && _isUuid(id)) {
      unawaited(_loadSelectedTechnicianReviews(id));
    }
    notifyListeners();
  }

  Future<void> _loadSelectedTechnicianReviews(String techId) async {
    final revs =
        await _reviewRepo?.fetchReviewsForTechnician(techId) ?? [];
    if (_selectedTechnicianId == techId) {
      _selectedTechnicianReviews = revs;
      notifyListeners();
    }
  }

  void toggleSaveTechnician(String id) {
    final willSave = !_savedTechnicianIds.contains(id);
    if (willSave) {
      _savedTechnicianIds.add(id);
    } else {
      _savedTechnicianIds.remove(id);
    }
    if (isSignedIn) {
      unawaited(_profileRepo?.setTechnicianSaved(id, willSave));
    }
    notifyListeners();
  }

  void markLocationPromptShown() {
    _locationPromptShownThisSession = true;
  }

  Future<bool> openDeviceLocationSettings() =>
      _locationService.openLocationSettings();

  Future<bool> openDeviceAppSettings() => _locationService.openAppSettings();

  void setLocation({
    required String city,
    required String area,
    required String postalCode,
    LatLng? coordinates,
  }) {
    _city = city;
    _area = area;
    _postalCode = postalCode;
    _hasVerifiedLocation = true;
    _locationError = null;
    if (coordinates != null) {
      _userLocation = coordinates;
      _technicians = _withRecalculatedDistances(_technicians);
    }
    if (isSignedIn) {
      unawaited(_profileRepo?.updateProfile(city: area));
      if (isTech && _myTechnicianId != null && coordinates != null) {
        unawaited(
          _techRepo?.updateLiveLocation(
            _myTechnicianId!,
            latitude: coordinates.latitude,
            longitude: coordinates.longitude,
            city: area,
          ),
        );
      }
    }
    if (isLiveMode) {
      unawaited(refreshPublicData());
    }
    notifyListeners();
  }

  Future<void> markPinOnMap(LatLng coords) async {
    _userLocation = coords;
    _hasVerifiedLocation = true;
    _locationError = null;
    _technicians = _withRecalculatedDistances(_technicians);
    notifyListeners();

    final reversed = await _locationService.reverseGeocode(coords);
    if (reversed != null) {
      setLocation(
        city: reversed.city,
        area: reversed.area,
        postalCode: reversed.postalCode,
        coordinates: coords,
      );
    } else {
      setLocation(
        city: _city,
        area: _area,
        postalCode: _postalCode,
        coordinates: coords,
      );
    }
  }

  Future<List<PlaceSuggestion>> searchMapTilerPlaces(String query) {
    return _locationService.searchPlaces(query);
  }

  Future<bool> detectAndUseCurrentLocation() async {
    _detectingLocation = true;
    _locationError = null;
    _locationPromptShownThisSession = true;
    notifyListeners();

    final fix = await _locationService.getCurrentLocation();
    _detectingLocation = false;
    _lastGpsStatus = fix.status;
    if (!fix.ok || fix.coordinates == null) {
      _locationError = fix.message;
      notifyListeners();
      return false;
    }

    final coords = fix.coordinates!;
    _hasVerifiedLocation = true;
    final reversed = await _locationService.reverseGeocode(coords);
    if (reversed != null) {
      setLocation(
        city: reversed.city,
        area: reversed.area,
        postalCode: reversed.postalCode,
        coordinates: coords,
      );
    } else {
      setLocation(
        city: _city,
        area: _area,
        postalCode: _postalCode,
        coordinates: coords,
      );
    }
    await startLiveLocationTracking();
    return true;
  }

  Future<void> startLiveLocationTracking() async {
    if (_trackingLiveLocation) return;
    _trackingLiveLocation = true;
    notifyListeners();

    _gpsSub = _locationService.watchPosition(distanceFilterMeters: 10).listen(
      (coords) {
        _userLocation = coords;
        _technicians = _withRecalculatedDistances(_technicians);
        _pushTechnicianLocationIfDue(coords);
        notifyListeners();
      },
      onError: (_) {
        _trackingLiveLocation = false;
        notifyListeners();
      },
    );
  }

  Future<void> stopLiveLocationTracking() async {
    await _gpsSub?.cancel();
    _gpsSub = null;
    if (_trackingLiveLocation) {
      _trackingLiveLocation = false;
      notifyListeners();
    }
  }

  void _pushTechnicianLocationIfDue(LatLng coords) {
    if (!isSignedIn || !isTech || _myTechnicianId == null) return;
    final activelyTracking =
        _techAvailable ||
        _shareLiveLocation ||
        _techActiveJobStatus == 1 ||
        _techActiveJobStatus == 2;
    if (!activelyTracking) return;

    final now = DateTime.now();
    if (_lastTechLocationPushAt != null &&
        now.difference(_lastTechLocationPushAt!) <
            const Duration(seconds: 5)) {
      return;
    }
    _lastTechLocationPushAt = now;
    unawaited(
      _techRepo?.updateLiveLocation(
        _myTechnicianId!,
        latitude: coords.latitude,
        longitude: coords.longitude,
        city: _area,
      ),
    );
  }

  /// Offline/dev simulation helper when running without a live hardware GPS fix.
  void simulateLiveTechnicianStep() {
    if (_technicians.isEmpty) return;
    _technicians = _technicians.map((t) {
      final dLat = (_userLocation.latitude - t.latLng.latitude) * 0.25;
      final dLng = (_userLocation.longitude - t.latLng.longitude) * 0.25;
      final next = LatLng(t.latLng.latitude + dLat, t.latLng.longitude + dLng);
      final km = LocationService.calculateDistanceKm(_userLocation, next);
      return t.copyWith(
        latLng: next,
        distanceKm: km,
        distance: LocationService.formatDistance(km),
      );
    }).toList();
    notifyListeners();
  }

  void startTrackingBooking(BookingItem booking) {
    _trackedBookingId = booking.id;
    if (booking.technicianId.isNotEmpty) {
      _selectedTechnicianId = booking.technicianId;
    }
    _selectedCategory = 'All';
    go(AppScreen.map);
  }

  void viewTechnicianOnMap(String technicianId) {
    _trackedBookingId = null;
    if (technicianId.isNotEmpty) {
      _selectedTechnicianId = technicianId;
    }
    _selectedCategory = 'All';
    go(AppScreen.map);
  }

  void clearTrackedBooking() {
    if (_trackedBookingId != null) {
      _trackedBookingId = null;
      notifyListeners();
    }
  }

  // Booking wizard actions
  void startBooking() {
    final tech = selectedTechnicianOrNull;
    if (tech == null) return;
    _bookingStep = 1;
    _draftService = tech.servicesOffered.isNotEmpty
        ? tech.servicesOffered.first
        : '${tech.job} service';
    _draftPhotoCount = 0;
    _draftImagePaths.clear();
    go(AppScreen.booking, triggerOverlay: false);
  }

  void setBookingStep(int step) {
    _bookingStep = step.clamp(1, 4);
    notifyListeners();
  }

  void setDraftService(String value) {
    _draftService = value;
    notifyListeners();
  }

  void setDraftIssue(String value) {
    _draftIssue = value;
    notifyListeners();
  }

  void setDraftDateIndex(int idx) {
    _draftDateIndex = idx;
    notifyListeners();
  }

  void setDraftTimeIndex(int idx) {
    _draftTimeIndex = idx;
    notifyListeners();
  }

  void setSelectedAddressIndex(int idx) {
    _selectedAddressIndex = idx;
    notifyListeners();
  }

  Future<void> addDraftPhoto() async {
    if (_draftPhotoCount >= 4) return;
    if (isSignedIn && _storageRepo != null) {
      try {
        final file = await ImagePicker().pickImage(source: ImageSource.gallery);
        if (file == null) return;
        final path = await _storageRepo.uploadPickedFile(
          bucket: StorageRepository.serviceImagesBucket,
          file: file,
          subfolder: 'booking-draft',
        );
        if (path != null) {
          _draftImagePaths.add(path);
        }
      } catch (_) {
        return;
      }
    }
    _draftPhotoCount++;
    notifyListeners();
  }

  static const List<String> _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  static const List<String> _weekdayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static List<String> get dateOptions {
    final now = DateTime.now();
    String fmt(DateTime dt, String prefix) =>
        '$prefix\n${dt.day} ${_monthNames[dt.month - 1]}';
    final d0 = now;
    final d1 = now.add(const Duration(days: 1));
    final d2 = now.add(const Duration(days: 2));
    return [
      fmt(d0, 'Today'),
      fmt(d1, 'Tomorrow'),
      fmt(d2, _weekdayNames[d2.weekday - 1]),
    ];
  }
  static const timeOptions = [
    '9:00 AM',
    '10:30 AM',
    '12:00 PM',
    '2:30 PM',
    '4:00 PM',
    '6:00 PM',
  ];

  String get formattedDraftSchedule {
    final day = dateOptions[_draftDateIndex].split('\n').first;
    final time = timeOptions[_draftTimeIndex];
    return '$day · $time';
  }

  String get activeDraftAddress {
    if (_savedAddresses.isNotEmpty) {
      final safeIdx = _selectedAddressIndex.clamp(0, _savedAddresses.length - 1);
      return _savedAddresses[safeIdx].address;
    }
    return '$_area, $_city $_postalCode';
  }

  Future<bool> submitBooking() async {
    if (_bookingBusy) return false;
    final tech = selectedTechnicianOrNull;
    if (tech == null) return false;

    final activeAddress = activeDraftAddress;
    final addressId = _savedAddresses.isNotEmpty
        ? _savedAddresses[_selectedAddressIndex.clamp(0, _savedAddresses.length - 1)].id
        : null;

    if (isLiveMode && !isSignedIn) {
      _authError = 'Please sign in to submit a booking request.';
      go(AppScreen.login, triggerOverlay: false);
      return false;
    }

    _bookingBusy = true;
    _authError = null;
    notifyListeners();

    try {
      BookingItem? newItem;
      if (isSignedIn && _bookingRepo != null && _isUuid(tech.id)) {
        final matchedCat = _categories.firstWhere(
          (c) => c.name.toLowerCase() == tech.job.toLowerCase(),
          orElse: () => _categories.first,
        );
        newItem = await _bookingRepo.createBooking(
          technicianId: tech.id,
          categoryId: tech.categoryId ?? matchedCat.id,
          serviceName: _draftService,
          description: _draftIssue.trim().isEmpty
              ? 'Requested $_draftService'
              : _draftIssue.trim(),
          serviceAddress: activeAddress,
          scheduledDate: dateOptions[_draftDateIndex].replaceAll('\n', ' '),
          scheduledTime: timeOptions[_draftTimeIndex],
          estimatedPrice: tech.startingPriceValue,
          technicianName: tech.name,
          technicianJob: tech.job,
          technicianInitials: tech.initials,
          technicianPhone: tech.phone,
          addressId: addressId,
          serviceCity: _area,
          issueImages: _draftImagePaths,
        );
      } else if (!isLiveMode) {
        final idNum = 2406130 + _bookings.length;
        newItem = BookingItem(
          id: '#LF-$idNum',
          categoryId: tech.categoryId,
          serviceName: _draftService,
          technicianId: tech.id,
          technicianName: tech.name,
          technicianJob: tech.job,
          technicianInitials: tech.initials,
          technicianPhone: tech.phone,
          scheduleLabel: formattedDraftSchedule,
          address: activeAddress,
          issueDescription: _draftIssue,
          estimateLabel: 'Starts at ${tech.price}',
          status: BookingStatus.upcoming,
          rawStatus: 'pending',
        );
      }

      if (newItem == null) return false;
      _latestBookingId = newItem.id;
      _bookings.insert(0, newItem);
      go(AppScreen.confirmed);
      return true;
    } catch (e) {
      _authError = 'Could not create booking: $e';
      return false;
    } finally {
      _bookingBusy = false;
      notifyListeners();
    }
  }

  Future<void> cancelBooking(String bookingId) async {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index == -1) return;
    final target = _bookings[index];
    if (isSignedIn && target.backendId != null && _bookingRepo != null) {
      await _bookingRepo.transitionBookingStatus(
        bookingId: target.backendId!,
        currentStatus: target.rawStatus,
        nextStatus: 'cancelled',
        reason: 'Cancelled by customer',
      );
    }
    _bookings[index] = target.copyWith(
      status: BookingStatus.cancelled,
      rawStatus: 'cancelled',
    );
    notifyListeners();
  }

  void startReviewForBooking(BookingItem booking) {
    _reviewingBooking = booking;
    if (booking.technicianId.isNotEmpty) {
      _selectedTechnicianId = booking.technicianId;
    }
    go(AppScreen.review, triggerOverlay: false);
  }

  Future<void> submitReview({
    required int rating,
    required String comment,
    required List<String> tags,
  }) async {
    if (isLiveMode && !isSignedIn) {
      _authError = 'Please sign in first to submit a review.';
      go(AppScreen.login, triggerOverlay: false);
      return;
    }
    final target = _reviewingBooking ??
        _bookings.cast<BookingItem?>().firstWhere(
              (b) => b?.status == BookingStatus.completed && b?.backendId != null,
              orElse: () => null,
            );

    if (isSignedIn &&
        target != null &&
        target.backendId != null &&
        _reviewRepo != null) {
      await _reviewRepo.submitReview(
        bookingId: target.backendId!,
        technicianId: target.technicianId,
        rating: rating,
        comment: comment,
        tags: tags,
      );
    }

    _reviews.insert(
      0,
      CustomerReview(
        author: customerDisplayName,
        technicianName: target?.technicianName ?? selectedTechnician.name,
        serviceName: target?.serviceName ?? _draftService,
        rating: rating,
        dateLabel: 'Just now',
        comment: comment.trim().isEmpty
            ? 'Great service and timely completion.'
            : comment.trim(),
        tags: tags,
      ),
    );
    notifyListeners();
  }

  Future<void> addSavedAddress({
    required String label,
    required String address,
    String? city,
    String? pincode,
  }) async {
    if (label.trim().isEmpty || address.trim().isEmpty) return;
    if (isLiveMode && !isSignedIn) {
      _authError = 'Please sign in first to save addresses.';
      go(AppScreen.login, triggerOverlay: false);
      return;
    }
    final useCity = (city != null && city.trim().isNotEmpty) ? city.trim() : _area;
    final usePin =
        (pincode != null && pincode.trim().isNotEmpty) ? pincode.trim() : _postalCode;

    SavedAddress item = SavedAddress(
      label: label.trim(),
      address: address.trim(),
      city: useCity,
      pincode: usePin,
    );
    if (isSignedIn && _profileRepo != null) {
      final created = await _profileRepo.addAddress(
        label: label,
        fullAddress: address,
        city: useCity,
        pincode: usePin,
        latitude: _userLocation.latitude,
        longitude: _userLocation.longitude,
      );
      if (created != null) {
        item = created;
      }
    }
    _savedAddresses.add(item);
    notifyListeners();
  }

  Future<void> deleteSavedAddress(SavedAddress target) async {
    if (isSignedIn && target.id != null && _profileRepo != null) {
      await _profileRepo.deleteAddress(target.id!);
    }
    _savedAddresses.removeWhere(
      (a) =>
          (target.id != null && a.id == target.id) ||
          (a.label == target.label && a.address == target.address),
    );
    notifyListeners();
  }

  void saveUpiId(String upi) {
    _savedUpiId = upi.trim();
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (var i = 0; i < _notifications.length; i++) {
      if (_notifications[i].forTech == isTech) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }
    if (isSignedIn) {
      unawaited(_notificationRepo?.markAllAsRead());
    }
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1 && !_notifications[idx].isRead) {
      _notifications[idx] = _notifications[idx].copyWith(isRead: true);
      if (isSignedIn && _isUuid(id)) {
        unawaited(_notificationRepo?.markAsRead(id));
      }
      notifyListeners();
    }
  }

  // Settings toggles
  void toggleShareLiveLocation() {
    _shareLiveLocation = !_shareLiveLocation;
    notifyListeners();
  }

  void togglePrefBookingUpdates() {
    _prefBookingUpdates = !_prefBookingUpdates;
    notifyListeners();
  }

  void togglePrefMessages() {
    _prefMessages = !_prefMessages;
    notifyListeners();
  }

  void togglePrefOffers() {
    _prefOffers = !_prefOffers;
    notifyListeners();
  }

  void togglePrefSecurity() {
    _prefSecurity = !_prefSecurity;
    notifyListeners();
  }

  void togglePrivacyLocation() {
    _privacyLocation = !_privacyLocation;
    notifyListeners();
  }

  void togglePrivacyVisibility() {
    _privacyProfileVisibility = !_privacyProfileVisibility;
    notifyListeners();
  }

  void togglePrivacyPersonalized() {
    _privacyPersonalized = !_privacyPersonalized;
    notifyListeners();
  }

  // Technician flow actions
  void toggleTechAvailable() {
    _techAvailable = !_techAvailable;
    if (isSignedIn && _myTechnicianId != null) {
      unawaited(_techRepo?.setAvailability(_myTechnicianId!, _techAvailable));
    }
    if (_techAvailable) {
      unawaited(startLiveLocationTracking());
    }
    notifyListeners();
  }

  Future<void> updateTechProfile({
    String? name,
    String? phone,
    String? email,
    String? service,
    String? experience,
    String? skills,
    String? bio,
    String? area,
    String? hours,
    String? price,
  }) async {
    if (isLiveMode && !isSignedIn) {
      _authError = 'Please sign in first to manage your technician profile.';
      go(AppScreen.login, triggerOverlay: false);
      return;
    }
    if (name != null && name.trim().isNotEmpty) _techName = name.trim();
    if (phone != null && phone.trim().isNotEmpty) _techPhone = phone.trim();
    if (email != null) _techEmail = email.trim();
    if (service != null && service.trim().isNotEmpty) {
      _techPrimaryService = service.trim();
    }
    if (experience != null && experience.trim().isNotEmpty) {
      _techExperience = experience.trim();
    }
    if (skills != null) _techSkills = skills.trim();
    if (bio != null) _techBio = bio.trim();
    if (area != null) _techArea = area.trim();
    if (hours != null) _techHours = hours.trim();
    if (price != null) _techVisitPrice = price.trim();
    notifyListeners();

    if (isSignedIn && _techRepo != null) {
      await _profileRepo?.updateProfile(
        fullName: _techName,
        phone: _techPhone,
        city: _area,
      );
      final cat = _categories.firstWhere(
        (c) => c.name.toLowerCase() == _techPrimaryService.toLowerCase(),
        orElse: () => _categories.first,
      );
      final expInt = int.tryParse(
            RegExp(r'\d+').firstMatch(_techExperience)?.group(0) ?? '1',
          ) ??
          1;
      final priceInt = int.tryParse(
            RegExp(r'\d+').firstMatch(_techVisitPrice)?.group(0) ?? '299',
          ) ??
          299;
      final id = await _techRepo.registerOrUpdateTechnician(
        experienceYears: expInt,
        bio: _techBio,
        categoryId: cat.id ?? '',
        startingPrice: priceInt,
        skills: _techSkills
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
        serviceLocations: _techArea
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
        city: _area,
        workingHours: _techHours,
        latitude: _userLocation.latitude,
        longitude: _userLocation.longitude,
        isAvailable: _techAvailable,
      );
      if (id != null) _myTechnicianId = id;
    }
  }

  Future<bool> pickAndUploadTechAvatar() async {
    if (!isSignedIn || _storageRepo == null) return !isLiveMode;
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file == null) return false;
      final url = await _storageRepo.uploadPickedFile(
        bucket: StorageRepository.profileImagesBucket,
        file: file,
      );
      if (url != null) {
        final updated = await _profileRepo?.updateProfile(avatarUrl: url);
        if (updated != null) {
          _currentProfile = updated;
        }
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _authError = e.toString().replaceFirst('FormatException: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> pickAndUploadAvatar() => pickAndUploadTechAvatar();

  Future<bool> pickAndUploadTechWorkPhotos() async {
    if (!isSignedIn || _storageRepo == null) return !isLiveMode;
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file == null) return false;
      final path = await _storageRepo.uploadPickedFile(
        bucket: StorageRepository.serviceImagesBucket,
        file: file,
        subfolder: 'portfolio',
      );
      return path != null;
    } catch (e) {
      _authError = e.toString().replaceFirst('FormatException: ', '');
      notifyListeners();
      return false;
    }
  }

  void toggleTechWorkDaysMonSat() {
    _techWorkDaysMonSat = !_techWorkDaysMonSat;
    notifyListeners();
  }

  void toggleTechWorkDaySun() {
    _techWorkDaySun = !_techWorkDaySun;
    notifyListeners();
  }

  void setVerificationConsent(bool value) {
    _verificationConsent = value;
    notifyListeners();
  }

  Future<void> uploadVerificationCheck(String id) async {
    String? uploadedPath;
    _authError = null;
    if (isSignedIn && _storageRepo != null && _techRepo != null) {
      try {
        final file = await ImagePicker().pickImage(source: ImageSource.gallery);
        if (file == null) return;
        uploadedPath = await _storageRepo.uploadPickedFile(
          bucket: StorageRepository.technicianDocsBucket,
          file: file,
          subfolder: id,
        );
        if (uploadedPath != null && _myTechnicianId != null) {
          await _techRepo.submitVerificationDocument(
            technicianId: _myTechnicianId!,
            documentType: id,
            documentPath: uploadedPath,
          );
        }
      } catch (e) {
        _authError = e.toString().replaceFirst('FormatException: ', '');
        notifyListeners();
        return;
      }
    }

    final idx = _verificationChecks.indexWhere((c) => c.id == id);
    if (idx != -1) {
      _verificationChecks[idx] = _verificationChecks[idx].copyWith(
        statusLabel: isLiveMode ? 'Under review' : 'Uploaded',
        tone: isLiveMode ? BadgeTone.amber : BadgeTone.green,
        documentPath: uploadedPath,
      );
      notifyListeners();
    }
  }

  Future<void> submitVerification() async {
    if (isSignedIn && _myTechnicianId != null && _techRepo != null) {
      for (final check in _verificationChecks) {
        if (check.documentPath != null) {
          await _techRepo.submitVerificationDocument(
            technicianId: _myTechnicianId!,
            documentType: check.id,
            documentPath: check.documentPath!,
          );
        }
      }
    }
    _verificationSubmitted = true;
    notifyListeners();
  }

  void selectTechJob(String jobId) {
    _activeTechJobId = jobId;
    final job = activeTechJob;
    if (job != null) {
      if (job.rawStatus == 'completed') {
        _techActiveJobStatus = 3;
      } else if (job.rawStatus == 'accepted') {
        _techActiveJobStatus = 0;
      }
    }
    notifyListeners();
  }

  Future<void> respondToRequest(String requestId, RequestStatus status) async {
    final idx = _jobRequests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    final req = _jobRequests[idx];
    final nextRaw =
        status == RequestStatus.accepted ? 'accepted' : 'rejected';

    if (isSignedIn && _isUuid(req.id) && _bookingRepo != null) {
      await _bookingRepo.transitionBookingStatus(
        bookingId: req.id,
        currentStatus: req.rawStatus,
        nextStatus: nextRaw,
      );
    }

    _jobRequests[idx] = req.copyWith(status: status, rawStatus: nextRaw);
    if (status == RequestStatus.accepted) {
      _activeTechJobId = req.id;
      _techActiveJobStatus = 0;
    }
    notifyListeners();
  }

  Future<void> advanceTechJobStatus() async {
    final activeReq = activeTechJob;
    if (_techActiveJobStatus < 3) {
      _techActiveJobStatus++;
      if (_techActiveJobStatus == 1 || _techActiveJobStatus == 2) {
        unawaited(startLiveLocationTracking());
        if (isSignedIn && _myTechnicianId != null) {
          unawaited(
            _techRepo?.updateLiveLocation(
              _myTechnicianId!,
              latitude: _userLocation.latitude,
              longitude: _userLocation.longitude,
              city: _area,
            ),
          );
        }
      }
      if (_techActiveJobStatus == 3) {
        if (isSignedIn &&
            _bookingRepo != null &&
            activeReq != null &&
            _isUuid(activeReq.id)) {
          await _bookingRepo.transitionBookingStatus(
            bookingId: activeReq.id,
            currentStatus: activeReq.rawStatus,
            nextStatus: 'completed',
          );
        }
        if (activeReq != null) {
          final idx = _jobRequests.indexWhere((r) => r.id == activeReq.id);
          if (idx != -1) {
            _jobRequests[idx] =
                _jobRequests[idx].copyWith(rawStatus: 'completed');
          }
        }
        _techCompletedJobsCount++;
      }
      notifyListeners();
    }
  }

  Future<void> refreshAllData() async {
    await refreshPublicData();
    if (isSignedIn) {
      await _loadAuthenticatedUserData();
    }
  }

  bool _isUuid(String value) {
    return RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    ).hasMatch(value);
  }

  @override
  void dispose() {
    _bootTimer?.cancel();
    _loadingTimer?.cancel();
    _authSub?.cancel();
    _gpsSub?.cancel();
    unawaited(_unsubscribeRealtime());
    super.dispose();
  }
}
