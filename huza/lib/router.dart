import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:huza/providers/auth_providers.dart';
import 'package:huza/providers/startup_providers.dart';
import 'package:huza/screens/apply_screen.dart';
import 'package:huza/screens/create_opportunity_screen.dart';
import 'package:huza/screens/create_startup_screen.dart';
import 'package:huza/screens/explore_screen.dart';
import 'package:huza/screens/home_screen.dart';
import 'package:huza/screens/login_screen.dart';
import 'package:huza/screens/my_applications_screen.dart';
import 'package:huza/screens/onboarding_role_screen.dart';
import 'package:huza/screens/onboarding_student_screen.dart';
import 'package:huza/screens/opportunity_detail_screen.dart';
import 'package:huza/screens/pending_startups_screen.dart';
import 'package:huza/screens/profile_screen.dart';
import 'package:huza/screens/register_screen.dart';
import 'package:huza/screens/root_shell.dart';
import 'package:huza/screens/startup_applicants_screen.dart';
import 'package:huza/screens/startup_dashboard_screen.dart';
import 'package:huza/status_views.dart';

class Routes {
  Routes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String onboardingRole = '/onboarding/role';
  static const String onboardingStudent = '/onboarding/student';
  static const String onboardingStartup = '/onboarding/startup';

  static const String home = '/home';
  static const String explore = '/explore';
  static const String applications = '/applications';
  static const String profile = '/profile';

  static const String startupDashboard = '/startup/dashboard';
  static const String startupPost = '/startup/post';
  static const String adminPending = '/admin/pending';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: _RouterRefresh(ref),
    redirect: (context, state) => _redirect(ref, state),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const _Splash()),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Routes.register, builder: (_, _) => const RegisterScreen()),
      GoRoute(path: Routes.onboardingRole, builder: (_, _) => const OnboardingRoleScreen()),
      GoRoute(
          path: Routes.onboardingStudent,
          builder: (_, _) => const OnboardingStudentScreen()),
      GoRoute(
          path: Routes.onboardingStartup,
          builder: (_, _) => const CreateStartupScreen()),
      ShellRoute(
        builder: (_, _, child) => RootShell(child: child),
        routes: [
          GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
          GoRoute(path: Routes.explore, builder: (_, _) => const ExploreScreen()),
          GoRoute(
              path: Routes.applications,
              builder: (_, _) => const MyApplicationsScreen()),
          GoRoute(path: Routes.profile, builder: (_, _) => const ProfileScreen()),
        ],
      ),
      GoRoute(
          path: '/opportunity/:id',
          builder: (_, s) => OpportunityDetailScreen(id: s.pathParameters['id']!)),
      GoRoute(
          path: '/apply/:id',
          builder: (_, s) => ApplyScreen(opportunityId: s.pathParameters['id']!)),
      GoRoute(
          path: Routes.startupDashboard,
          builder: (_, _) => const StartupDashboardScreen()),
      GoRoute(
          path: Routes.startupPost,
          builder: (_, _) => const CreateOpportunityScreen()),
      GoRoute(
          path: '/startup/applicants/:opportunityId',
          builder: (_, s) =>
              StartupApplicantsScreen(opportunityId: s.pathParameters['opportunityId']!)),
      GoRoute(
          path: Routes.adminPending,
          builder: (_, _) => const PendingStartupsScreen()),
    ],
  );
});

String? _redirect(Ref ref, GoRouterState state) {
  final authState = ref.read(authStateChangesProvider);
  final userDoc = ref.read(currentUserDocProvider);
  final myStartup = ref.read(myStartupProvider);

  if (authState.isLoading || userDoc.isLoading) return null;

  final auth = authState.asData?.value;
  final user = userDoc.asData?.value;

  final loc = state.matchedLocation;
  final isAuthRoute =
      loc == Routes.login || loc == Routes.register || loc == Routes.splash;

  if (auth == null) {
    return isAuthRoute && loc != Routes.splash ? null : Routes.login;
  }

  if (user == null || !user.hasRole) {
    return loc == Routes.onboardingRole ? null : Routes.onboardingRole;
  }

  if (user.isStudent &&
      (user.skills.isEmpty && user.interests.isEmpty && user.location == null)) {
    return loc == Routes.onboardingStudent ? null : Routes.onboardingStudent;
  }

  if (user.isStartup) {
    final startup = myStartup.asData?.value;
    if (startup == null && loc != Routes.onboardingStartup) {
      return Routes.onboardingStartup;
    }
    if (startup != null && loc == Routes.onboardingStartup) {
      return Routes.startupDashboard;
    }
  }

  if (isAuthRoute || loc == Routes.onboardingRole || loc == Routes.onboardingStudent) {
    if (user.isAdmin) return Routes.adminPending;
    if (user.isStartup) return Routes.startupDashboard;
    return Routes.home;
  }

  return null;
}

class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(this._ref) {
    _ref.listen(authStateChangesProvider, (prev, next) {
      // Notify on sign-in / sign-out (uid change) *and* when the first auth
      // state resolves from loading -> data. When signed out the uid stays
      // null across that transition, so a uid-only check would leave the
      // splash screen stuck with no redirect to /login ever firing.
      final loadingResolved = (prev?.isLoading ?? true) != next.isLoading;
      if (prev?.asData?.value?.uid != next.asData?.value?.uid || loadingResolved) {
        notifyListeners();
      }
    });
    _ref.listen(currentUserDocProvider, (prev, next) {
      final loadingResolved = (prev?.isLoading ?? true) != next.isLoading;
      final prevRole = prev?.asData?.value?.role;
      final nextRole = next.asData?.value?.role;
      final prevOnboarded = _hasOnboarded(prev?.asData?.value);
      final nextOnboarded = _hasOnboarded(next.asData?.value);
      if (loadingResolved ||
          prevRole != nextRole ||
          prevOnboarded != nextOnboarded) {
        notifyListeners();
      }
    });
    _ref.listen(myStartupProvider, (prev, next) {
      final loadingResolved = (prev?.isLoading ?? true) != next.isLoading;
      if (loadingResolved ||
          (prev?.asData?.value == null) != (next.asData?.value == null)) {
        notifyListeners();
      }
    });
  }
  final Ref _ref;

  static bool _hasOnboarded(dynamic user) {
    if (user == null) return false;
    final u = user;
    return u.skills.isNotEmpty || u.interests.isNotEmpty || u.location != null;
  }
}

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  Widget build(BuildContext context) => const Scaffold(body: LoadingView());
}
