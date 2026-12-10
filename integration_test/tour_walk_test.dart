// Walks three nodes on a device/emulator:
//   flutter test integration_test/tour_walk_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:moaser_tour/main.dart';
import 'package:moaser_tour/presentation/providers.dart';
import 'package:moaser_tour/presentation/viewer/node_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('login with demo OTP, then walk entrance → gallery A → gallery B', (t) async {
    SharedPreferences.setMockInitialValues({'onboarded': true});
    final prefs = await SharedPreferences.getInstance();
    await t.pumpWidget(ProviderScope(
      retry: (_, _) => null,
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: const TourApp(),
    ));
    await t.pumpAndSettle();

    await t.tap(find.text('شروع تور'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), '09123456789');
    await t.tap(find.text('دریافت کد'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), '123456');
    await t.tap(find.text('تأیید و ورود'));
    await t.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('[ورودی — TODO]'), findsWidgets);
    await t.tap(find.widgetWithText(HotspotArrow, '[گالری الف — TODO]'));
    await t.pumpAndSettle(const Duration(seconds: 2));
    expect(find.textContaining('گالری الف'), findsWidgets);

    await t.tap(find.widgetWithText(HotspotArrow, '[پله به طبقه ۲ — TODO]'));
    await t.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('[گالری ب — TODO]'), findsWidgets);
  });
}

