import 'package:shared_preferences/shared_preferences.dart';

/// The only OTP the demo accepts. There is no SMS backend in this phase.
const demoOtp = '123456';

class AppSettings {
  const AppSettings({
    this.lang = 'fa',
    this.gyro = false,
    this.wifiOnly = true,
    this.onboarded = false,
    this.calm = false,
    this.haptic = true,
  });

  final String lang;
  final bool gyro;
  final bool wifiOnly;
  final bool onboarded;

  /// In-app "reduce motion", on top of the system setting.
  final bool calm;
  final bool haptic;

  AppSettings copyWith({String? lang, bool? gyro, bool? wifiOnly, bool? onboarded, bool? calm, bool? haptic}) =>
      AppSettings(
        lang: lang ?? this.lang,
        gyro: gyro ?? this.gyro,
        wifiOnly: wifiOnly ?? this.wifiOnly,
        onboarded: onboarded ?? this.onboarded,
        calm: calm ?? this.calm,
        haptic: haptic ?? this.haptic,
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
    calm: _prefs.getBool('calm') ?? false,
    haptic: _prefs.getBool('haptic') ?? true,
  );

  Future<void> write(AppSettings s) async {
    await _prefs.setString('lang', s.lang);
    await _prefs.setBool('gyro', s.gyro);
    await _prefs.setBool('wifiOnly', s.wifiOnly);
    await _prefs.setBool('onboarded', s.onboarded);
    await _prefs.setBool('calm', s.calm);
    await _prefs.setBool('haptic', s.haptic);
  }

  String? get phone => _prefs.getString('phone');
  Future<void> setPhone(String? phone) => phone == null ? _prefs.remove('phone') : _prefs.setString('phone', phone);

  /// The viewer's one-time "tap the arrow" coach mark was dismissed.
  bool get coachSeen => _prefs.getBool('coachSeen') ?? false;
  Future<void> setCoachSeen() => _prefs.setBool('coachSeen', true);

  /// Last node the visitor stood on ("continue from here" on the map).
  String? get lastNode => _prefs.getString('lastNode');
  Future<void> setLastNode(String id) => _prefs.setString('lastNode', id);

  /// Artwork ids in "my collection". Kept on logout (design: they come back
  /// on the next sign-in); shortcut: device-local, no account sync yet.
  Set<String> get saved => (_prefs.getStringList('saved') ?? const []).toSet();
  Future<void> setSaved(Set<String> ids) => _prefs.setStringList('saved', ids.toList());

  /// Newest first, at most [maxRecents].
  List<String> get recents => _prefs.getStringList('recents') ?? const [];
  Future<void> setRecents(List<String> q) => _prefs.setStringList('recents', q);
}

const maxRecents = 3;

/// Puts [q] first, drops duplicates and blanks, keeps [maxRecents].
List<String> pushRecent(List<String> recents, String q) {
  final t = q.trim();
  if (t.isEmpty) return recents;
  return [t, ...recents.where((r) => r != t)].take(maxRecents).toList();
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
