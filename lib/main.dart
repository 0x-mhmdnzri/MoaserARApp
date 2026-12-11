import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme.dart';
import 'l10n/app_localizations.dart';
import 'presentation/providers.dart';
import 'presentation/router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Panorama textures are large; cap decoded-image memory.
  PaintingBinding.instance.imageCache.maximumSizeBytes = 64 << 20;
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(retry: (_, _) => null, overrides: [prefsProvider.overrideWithValue(prefs)], child: const TourApp()),
  );
}

class TourApp extends ConsumerWidget {
  const TourApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(settingsProvider.select((s) => s.lang));
    final calm = ref.watch(settingsProvider.select((s) => s.calm));
    return MaterialApp.router(
      onGenerateTitle: (c) => AppLocalizations.of(c).appTitleShort,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: Locale(lang),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: ref.watch(routerProvider),
      // The in-app "reduce motion" switch joins the system setting, so every
      // widget only has to check MediaQuery.disableAnimationsOf.
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        if (!calm || mq.disableAnimations) return child!;
        return MediaQuery(data: mq.copyWith(disableAnimations: true), child: child!);
      },
    );
  }
}
