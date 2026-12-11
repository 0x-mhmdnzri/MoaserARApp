// Walks three nodes on a device/emulator:
//   flutter test integration_test/tour_walk_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:moaser_tour/main.dart';
import 'package:moaser_tour/presentation/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('login with demo OTP, then walk entrance → gallery A → gallery B', (t) async {
    SharedPreferences.setMockInitialValues({'onboarded': true});
    final prefs = await SharedPreferences.getInstance();
    await t.pumpWidget(
      ProviderScope(retry: (_, _) => null, overrides: [prefsProvider.overrideWithValue(prefs)], child: const TourApp()),
    );
    await t.pumpAndSettle();

    await t.tap(find.text('شروع تور'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('phone')), '9123456789');
    await t.tap(find.text('دریافت کد تأیید'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('otp')), '123456'); // auto-submits at 6 digits
    await t.pumpAndSettle(const Duration(seconds: 2));
    await t.tap(find.text('ورود به موزه')); // welcome step after a verified code
    await t.pumpAndSettle();

    // Map hub → enter the tour at the first photo point.
    await t.tap(find.text('ورود به تور ۳۶۰°'));
    await t.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('[نقطه‌ی ۱ — نام فضا TODO]'), findsWidgets);

    await t.tap(find.bySemanticsLabel('رفتن به [نقطه‌ی ۲ — نام فضا TODO]'));
    await t.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('[نقطه‌ی ۲ — نام فضا TODO]'), findsWidgets);

    await t.tap(find.bySemanticsLabel('رفتن به [نقطه‌ی ۳ — نام فضا TODO]'));
    await t.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('[نقطه‌ی ۳ — نام فضا TODO]'), findsWidgets);
  });
}
