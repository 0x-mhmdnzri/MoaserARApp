import 'package:shared_preferences/shared_preferences.dart';

/// The only OTP the demo accepts. There is no SMS backend in this phase.
const demoOtp = '123456';

class AppSettings {
  const AppSettings({this.lang = 'fa', this.gyro = false, this.wifiOnly = true, this.onboarded = false});

  final String lang;
  final bool gyro;
  final bool wifiOnly;
  final bool onboarded;

  AppSettings copyWith({String? lang, bool? gyro, bool? wifiOnly, bool? onboarded}) => AppSettings(
    lang: lang ?? this.lang,
    gyro: gyro ?? this.gyro,
    wifiOnly: wifiOnly ?? this.wifiOnly,
    onboarded: onboarded ?? this.onboarded,
  );
}

class SettingsStore {
  SettingsStore(this._prefs);
  final SharedPreferences _prefs;

  AppSettings read() => AppSettings(
    lang: _prefs.getString('lang') ?? 'fa',
    gyro: _prefs.getBool('gyro') ?? false,
    wifiOnly: _prefs.getBool('wifiOnly') ?? true,
    onboarded: _prefs.getBool('onboarded') ?? false,
  );

  Future<void> write(AppSettings s) async {
    await _prefs.setString('lang', s.lang);
    await _prefs.setBool('gyro', s.gyro);
    await _prefs.setBool('wifiOnly', s.wifiOnly);
    await _prefs.setBool('onboarded', s.onboarded);
  }

  String? get phone => _prefs.getString('phone');
  Future<void> setPhone(String? phone) => phone == null ? _prefs.remove('phone') : _prefs.setString('phone', phone);
}

/// Persian/Arabic digits → ASCII; drops spaces and dashes.
String asciiDigits(String input) {
  final buf = StringBuffer();
  for (final r in input.runes) {
    if (r >= 0x06F0 && r <= 0x06F9) {
      buf.writeCharCode(r - 0x06F0 + 0x30);
    } else if (r >= 0x0660 && r <= 0x0669) {
      buf.writeCharCode(r - 0x0660 + 0x30);
    } else if (r != 0x20 && r != 0x2D) {
      buf.writeCharCode(r);
    }
  }
  return buf.toString();
}

/// [asciiDigits], then `+98…`/`0098…`/`9…` to `09…`.
String normalizePhone(String input) {
  final s = asciiDigits(input);
  if (s.startsWith('+98')) return '0${s.substring(3)}';
  if (s.startsWith('0098')) return '0${s.substring(4)}';
  // The login field shows a +98 prefix, so the leading zero is optional.
  if (s.length == 10 && s.startsWith('9')) return '0$s';
  return s;
}

final _iranMobile = RegExp(r'^09\d{9}$');
bool isValidPhone(String normalized) => _iranMobile.hasMatch(normalized);

/// `09123456789` → `0912 ••• 6789` (design's masked form).
String maskPhone(String p) => p.length < 8 ? p : '${p.substring(0, 4)} ••• ${p.substring(p.length - 4)}';
