import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme.dart';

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
      // /otp stays: it shows its own "welcome" step before moving on.
      if (authed && loc == '/login') {
        return ref.read(settingsProvider).onboarded ? '/map' : '/onboarding';
      }
      if (loc == '/otp' && state.extra is! String) return '/login';
      return null;
    },
    routes: [
      _route('/', (_) => const SplashPage()),
      _route('/login', (_) => const LoginPage()),
      _route('/otp', (s) => OtpPage(phone: s.extra! as String)),
      _route('/onboarding', (_) => const OnboardingPage()),
      _route('/map', (_) => const MapPage()),
      _route('/tour', (_) => const ViewerPage()),
      _route('/explore', (_) => const ExplorePage()),
      _route('/settings', (_) => const SettingsPage()),
      _route('/licenses', (_) => const LicensesPage()),
    ],
  );
});

/// Every screen enters with the design's fade + 12px rise (320 ms, ease-out);
/// the screen underneath fades slightly. Instant under reduced motion.
GoRoute _route(String path, Widget Function(GoRouterState) page) => GoRoute(
  path: path,
  pageBuilder: (context, state) => CustomTransitionPage(
    key: state.pageKey,
    child: page(state),
    transitionDuration: Motion.of(context, 320),
    reverseTransitionDuration: Motion.of(context, 220),
    transitionsBuilder: (context, a, secondary, child) {
      final curved = CurvedAnimation(parent: a, curve: Motion.out, reverseCurve: Curves.easeIn);
      return FadeTransition(
        opacity: Tween(begin: 1.0, end: 0.6).animate(secondary),
        child: FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.015), end: Offset.zero).animate(curved),
            child: child,
          ),
        ),
      );
    },
  ),
);
