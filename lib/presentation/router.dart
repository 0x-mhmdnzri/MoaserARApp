import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'pages/explore_page.dart';
import 'pages/licenses_page.dart';
import 'pages/login_page.dart';
import 'pages/map_page.dart';
import 'pages/onboarding_page.dart';
import 'pages/otp_page.dart';
import 'pages/settings_page.dart';
import 'pages/splash_page.dart';
import 'providers.dart';
import 'viewer/viewer_page.dart';

/// Design flow: splash → login → OTP → onboarding (first run) → viewer;
/// the map is the hub (viewer back, search, settings).
const _public = {'/', '/login', '/otp'};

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
      if (authed && (loc == '/login' || loc == '/otp')) {
        return ref.read(settingsProvider).onboarded ? '/map' : '/onboarding';
      }
      if (loc == '/otp' && state.extra is! String) return '/login';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SplashPage()),
      GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
      GoRoute(
        path: '/otp',
        builder: (_, s) => OtpPage(phone: s.extra! as String),
      ),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingPage()),
      GoRoute(path: '/map', builder: (_, _) => const MapPage()),
      GoRoute(path: '/tour', builder: (_, _) => const ViewerPage()),
      GoRoute(path: '/explore', builder: (_, _) => const ExplorePage()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
      GoRoute(path: '/licenses', builder: (_, _) => const LicensesPage()),
    ],
  );
});
