import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/localfix_models.dart';
import '../../providers/localfix_providers.dart';
import '../../screens/customer/booking_screen.dart';
import '../../screens/customer/bookings_screen.dart';
import '../../screens/customer/confirmed_screen.dart';
import '../../screens/customer/home_screen.dart';
import '../../screens/customer/map_discovery_screen.dart';
import '../../screens/customer/review_screen.dart';
import '../../screens/customer/services_screen.dart';
import '../../screens/customer/technician_profile_screen.dart';
import '../../screens/customer/technicians_screen.dart';
import '../../screens/onboarding/location_screen.dart';
import '../../screens/onboarding/login_screen.dart';
import '../../screens/onboarding/role_screen.dart';
import '../../screens/onboarding/welcome_screen.dart';
import '../../screens/shared/notifications_screen.dart';
import '../../screens/shared/profile_detail_screen.dart';
import '../../screens/shared/profile_screen.dart';
import '../../screens/shared/safety_screen.dart';
import '../../screens/technician/jobs_screen.dart';
import '../../screens/technician/requests_screen.dart';
import '../../screens/technician/tech_dashboard_screen.dart';
import '../../screens/technician/tech_register_screen.dart';
import '../../screens/technician/verification_screen.dart';
import '../../widgets/localfix_components.dart';

String routePathForScreen(AppScreen screen) {
  switch (screen) {
    case AppScreen.welcome:
      return '/welcome';
    case AppScreen.role:
      return '/role';
    case AppScreen.login:
      return '/login';
    case AppScreen.location:
      return '/location';
    case AppScreen.home:
      return '/home';
    case AppScreen.services:
      return '/services';
    case AppScreen.technicians:
      return '/technicians';
    case AppScreen.map:
      return '/map';
    case AppScreen.technician:
      return '/technician';
    case AppScreen.booking:
      return '/booking';
    case AppScreen.confirmed:
      return '/confirmed';
    case AppScreen.bookings:
      return '/bookings';
    case AppScreen.review:
      return '/review';
    case AppScreen.safety:
      return '/safety';
    case AppScreen.notifications:
      return '/notifications';
    case AppScreen.profile:
      return '/profile';
    case AppScreen.profileDetail:
      return '/profile-detail';
    case AppScreen.techRegister:
      return '/tech-register';
    case AppScreen.verification:
      return '/verification';
    case AppScreen.techDashboard:
      return '/tech-dashboard';
    case AppScreen.requests:
      return '/requests';
    case AppScreen.jobs:
      return '/jobs';
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final state = ref.watch(localFixStateProvider);
  DateTime? lastRootBackAt;

  Future<bool> handleBackForContext(BuildContext context) async {
    final nav = Navigator.of(context, rootNavigator: true);
    if (nav.canPop()) {
      return false;
    }
    if (state.handleSystemBack()) {
      return true;
    }
    final now = DateTime.now();
    if (lastRootBackAt != null &&
        now.difference(lastRootBackAt!) < const Duration(seconds: 2)) {
      await SystemNavigator.pop();
      return true;
    }
    lastRootBackAt = now;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 2),
          content: Text('Press back again to exit LocalFix'),
        ),
      );
    return true;
  }

  Widget wrapShell(Widget Function() builder) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => BackButtonListener(
        onBackButtonPressed: () => handleBackForContext(context),
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              handleBackForContext(context);
            }
          },
          child: Stack(
            children: [
              builder(),
              if (state.loading) const LoadingOverlay(),
            ],
          ),
        ),
      ),
    );
  }

  return GoRouter(
    initialLocation: '/welcome',
    refreshListenable: state,
    redirect: (context, routerState) {
      final target = state.booting
          ? '/splash'
          : routePathForScreen(state.screen);
      if (routerState.matchedLocation != target) {
        return target;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, _) => const NoTransitionPage(
          child: Scaffold(body: SplashLoader()),
        ),
      ),
      GoRoute(
        path: '/welcome',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => WelcomeScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/role',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => RoleScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => LoginScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/location',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => LocationScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/home',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => HomeScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/services',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => ServicesScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/technicians',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => TechniciansScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/map',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => MapDiscoveryScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/technician',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => TechnicianProfileScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/booking',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => BookingScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/confirmed',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => ConfirmedScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/bookings',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => BookingsScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/review',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => ReviewScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/safety',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => SafetyCenterScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/notifications',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => NotificationsScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/profile',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => ProfileScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/profile-detail',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => ProfileDetailScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/tech-register',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => TechRegisterScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/verification',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => VerificationScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/tech-dashboard',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => TechDashboardScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/requests',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => RequestsScreen(state: state)),
        ),
      ),
      GoRoute(
        path: '/jobs',
        pageBuilder: (context, _) => NoTransitionPage(
          child: wrapShell(() => JobsScreen(state: state)),
        ),
      ),
    ],
  );
});
