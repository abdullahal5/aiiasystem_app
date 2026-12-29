import 'package:flutter/material.dart';

import 'app_info.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/sign_up_screen.dart';
import 'models/user_profile.dart';
import 'screens/doctor/doctor_shell.dart';
import 'screens/doctor/onboarding/doctor_onboarding_flow.dart';
import 'screens/doctor/onboarding/submitted_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/onboarding/onboarding_flow.dart';
import 'screens/role_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'state/app_scope.dart';
import 'theme/app_theme.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const welcome = '/welcome';
  static const role = '/role';
  static const signUp = '/sign-up';
  static const login = '/login';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const doctorSignUp = '/doctor/sign-up';
  static const doctorOnboarding = '/doctor/onboarding';
  static const doctorSubmitted = '/doctor/submitted';
  static const doctorHome = '/doctor/home';
}

class PeptideApp extends StatefulWidget {
  const PeptideApp({
    super.key,
    this.initialRoute = AppRoutes.splash,
    this.services,
  });

  final String initialRoute;

  /// Replaces the default services, for example in tests.
  final AppServices? services;

  @override
  State<PeptideApp> createState() => _PeptideAppState();
}

class _PeptideAppState extends State<PeptideApp> {
  late final _services = widget.services ?? AppServices();

  static final Map<String, WidgetBuilder> _routes = {
    AppRoutes.splash: (_) => const SplashScreen(),
    AppRoutes.welcome: (_) => const WelcomeScreen(),
    AppRoutes.role: (_) => const RoleScreen(),
    AppRoutes.signUp: (_) => const SignUpScreen(),
    AppRoutes.login: (_) => const LoginScreen(),
    AppRoutes.onboarding: (_) => const OnboardingFlow(),
    AppRoutes.home: (_) => const HomeScreen(),
    AppRoutes.doctorSignUp: (_) => const SignUpScreen(role: UserRole.doctor),
    AppRoutes.doctorOnboarding: (_) => const DoctorOnboardingFlow(),
    AppRoutes.doctorSubmitted: (_) => const SubmittedScreen(),
    AppRoutes.doctorHome: (_) => const DoctorShell(),
  };

  static Route<void> _route(RouteSettings settings) => MaterialPageRoute(
    settings: settings,
    builder: _routes[settings.name] ?? _routes[AppRoutes.splash]!,
  );

  @override
  Widget build(BuildContext context) {
    return AppScope(
      services: _services,
      child: MaterialApp(
        title: AppInfo.name,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: widget.initialRoute,
        onGenerateRoute: _route,
        // Avoids stacking the splash underneath a non-default initial route.
        onGenerateInitialRoutes: (name) => [_route(RouteSettings(name: name))],
      ),
    );
  }
}
