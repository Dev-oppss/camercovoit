import 'package:go_router/go_router.dart';
import 'package:covoit/pages/splash_page.dart';
import 'package:covoit/pages/auth_page.dart';
import 'package:covoit/pages/role_select_page.dart';
import 'package:covoit/pages/profile_completion_page.dart';
import 'package:covoit/pages/driver_completion_page.dart';
import 'package:covoit/pages/passenger_home_page.dart';
import 'package:covoit/pages/driver_home_page.dart';
import 'package:covoit/pages/trip_tracking_page.dart';
import 'package:covoit/pages/trip_finish_page.dart';
import 'package:covoit/pages/chat_page.dart';
import 'package:covoit/pages/notifications_page.dart';
import 'package:covoit/pages/profile_page.dart';
import 'package:covoit/pages/settings_page.dart';
import 'package:covoit/pages/main_navigation_page.dart';
import 'package:nowa_runtime/nowa_runtime.dart';

@NowaGenerated()
final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
    GoRoute(path: '/auth', builder: (context, state) => const AuthPage()),
    GoRoute(path: '/role-select', builder: (context, state) => const RoleSelectPage()),
    GoRoute(path: '/profile-completion', builder: (context, state) => const ProfileCompletionPage()),
    GoRoute(path: '/driver-completion', builder: (context, state) => const DriverCompletionPage()),
    GoRoute(path: '/passenger-home', builder: (context, state) => const PassengerHomePage()),
    GoRoute(path: '/driver-home', builder: (context, state) => const DriverHomePage()),
    GoRoute(path: '/trip-tracking', builder: (context, state) => const TripTrackingPage()),
    GoRoute(path: '/trip-finish', builder: (context, state) => const TripFinishPage()),
    GoRoute(path: '/chat', builder: (context, state) => const ChatPage()),
    GoRoute(path: '/notifications', builder: (context, state) => const NotificationsPage()),
    GoRoute(path: '/profile', builder: (context, state) => const ProfilePage()),
    GoRoute(path: '/settings', builder: (context, state) => const SettingsPage()),
    GoRoute(path: '/main', builder: (context, state) => const MainNavigationPage()),
  ],
);
