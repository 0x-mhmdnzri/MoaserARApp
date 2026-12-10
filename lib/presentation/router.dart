import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'pages/explore_page.dart';
import 'pages/licenses_page.dart';
import 'pages/login_page.dart';
import 'pages/onboarding_page.dart';
import 'pages/settings_page.dart';
import 'pages/splash_page.dart';
import 'providers.dart';
import 'viewer/viewer_page.dart';

const _public = {'/', '/onboarding', '/login'};

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(authProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    refreshListenable: refresh,
    redirect: (context, state) {
      final authed = ref.read(authProvider) != null;
      final loc = state.matchedLocation;
      if (!authed && !_public.contains(loc)) return '/login';
      if (authed && loc == '/login') return '/tour';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SplashPage()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingPage()),
      GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
      GoRoute(path: '/tour', builder: (_, _) => const ViewerPage()),
      GoRoute(path: '/explore', builder: (_, _) => const ExplorePage()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
      GoRoute(path: '/licenses', builder: (_, _) => const LicensesPage()),
    ],
  );
});
