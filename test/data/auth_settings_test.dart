import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moaser_tour/data/settings_store.dart';
import 'package:moaser_tour/data/tour_repository.dart';
import 'package:moaser_tour/presentation/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final p = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [prefsProvider.overrideWithValue(p)]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('phone normalisation', () {
    expect(normalizePhone('۰۹۱۲ ۳۴۵ ۶۷۸۹'), '09123456789');
    expect(normalizePhone('+989123456789'), '09123456789');
    expect(normalizePhone('912 345 6789'), '09123456789');
    expect(maskPhone('09123456789'), '0912 ••• 6789');
    expect(isValidPhone('09123456789'), isTrue);
    expect(isValidPhone('0912345678'), isFalse);
    expect(isValidPhone('08123456789'), isFalse);
  });

  test('demo OTP: only 123456 signs in, and it persists', () async {
    final c = await _container();
    final auth = c.read(authProvider.notifier);
    expect(auth.verify('09123456789', '000000'), isFalse);
    expect(c.read(authProvider), isNull);
    expect(auth.verify('09123456789', '۱۲۳۴۵۶'), isTrue);
    expect(c.read(authProvider), '09123456789');
    expect((await SharedPreferences.getInstance()).getString('phone'), '09123456789');
    auth.logout();
    expect(c.read(authProvider), isNull);
  });

  test('invalid phone never signs in', () async {
    final c = await _container();
    expect(c.read(authProvider.notifier).verify('123', demoOtp), isFalse);
  });

  test('settings round-trip', () async {
    final c = await _container({'lang': 'en', 'gyro': true});
    expect(c.read(settingsProvider).lang, 'en');
    await c.read(settingsProvider.notifier).update((s) => s.copyWith(wifiOnly: false));
    expect((await SharedPreferences.getInstance()).getBool('wifiOnly'), isFalse);
  });

  test('repository loads bundled tour and manifest', () async {
    final repo = TourRepository(bundle: rootBundle);
    final tour = await repo.loadTour();
    expect(tour.nodes, isNotEmpty);
    final manifest = await repo.loadManifest();
    expect(manifest['font_vazirmatn']?.license, 'OFL-1.1');
    expect(await repo.isAvailableOffline('asset:assets/tour/tour.json'), isTrue);
  });
}
