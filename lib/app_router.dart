import 'dashboard.dart';
import 'drawerScreens/setting_screen.dart';
import 'login/first_login_screen.dart';
import 'login/login_screen.dart';
import 'login/signup_screen.dart';
import 'splash_screen.dart';

import 'package:go_router/go_router.dart';

/// All route paths in one place. Never type raw strings in widgets.
class AppRoutes {
  AppRoutes._(); // prevents instantiation

  static const String splash = '/';
  static const String firstLogin = '/welcome';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String signup = '/signup';
  static const String settings = '/settings';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRoutes.firstLogin,
      builder: (context, state) => const FirstLoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.dashboard,
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: AppRoutes.signup,
      builder: (context, state) => const SignupScreen(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingScreen(),
    ),
  ],
);
