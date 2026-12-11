import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/settings_store.dart';
import '../data/tour_repository.dart';
import '../domain/tour.dart';

/// Overridden in `main()` with the loaded instance.
final prefsProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError());
final settingsStoreProvider = Provider((ref) => SettingsStore(ref.watch(prefsProvider)));
final repositoryProvider = Provider((ref) => TourRepository());

final tourProvider = FutureProvider<Tour>((ref) => ref.watch(repositoryProvider).loadTour());
final manifestProvider = FutureProvider<Map<String, AssetLicense>>(
  (ref) => ref.watch(repositoryProvider).loadManifest(),
);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(settingsStoreProvider).read();

  Future<void> update(AppSettings Function(AppSettings) change) {
    state = change(state);
    return ref.read(settingsStoreProvider).write(state);
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

/// Signed-in phone number, or null. Demo only: OTP is checked locally.
class AuthController extends Notifier<String?> {
  @override
  String? build() => ref.watch(settingsStoreProvider).phone;

  bool verify(String phone, String code) {
    if (!isValidPhone(phone) || asciiDigits(code) != demoOtp) return false;
    state = phone;
    ref.read(settingsStoreProvider).setPhone(phone);
    return true;
  }

  void logout() {
    state = null;
    ref.read(settingsStoreProvider).setPhone(null);
  }
}

final authProvider = NotifierProvider<AuthController, String?>(AuthController.new);

/// Current node id; null means the tour's start node. Starts at the last
/// node visited, so the map can offer "continue from here".
class CurrentNode extends Notifier<String?> {
  @override
  String? build() => ref.watch(settingsStoreProvider).lastNode;
  void go(String id) {
    state = id;
    ref.read(settingsStoreProvider).setLastNode(id);
  }
}

final currentNodeProvider = NotifierProvider<CurrentNode, String?>(CurrentNode.new);

/// Artwork ids saved to "my collection".
class SavedArtworks extends Notifier<Set<String>> {
  @override
  Set<String> build() => ref.watch(settingsStoreProvider).saved;

  /// Returns true when [id] is now saved.
  bool toggle(String id) {
    final now = !state.contains(id);
    state = now ? {...state, id} : ({...state}..remove(id));
    ref.read(settingsStoreProvider).setSaved(state);
    return now;
  }
}

final savedProvider = NotifierProvider<SavedArtworks, Set<String>>(SavedArtworks.new);

class RecentSearches extends Notifier<List<String>> {
  @override
  List<String> build() => ref.watch(settingsStoreProvider).recents;
  void add(String q) {
    state = pushRecent(state, q);
    ref.read(settingsStoreProvider).setRecents(state);
  }
}

final recentsProvider = NotifierProvider<RecentSearches, List<String>>(RecentSearches.new);

/// Connectivity; plugin errors (e.g. in tests) count as online.
final onlineProvider = StreamProvider<bool>((ref) async* {
  final c = Connectivity();
  bool online(List<ConnectivityResult> r) => r.any((e) => e != ConnectivityResult.none);
  try {
    yield online(await c.checkConnectivity());
    yield* c.onConnectivityChanged.map(online);
  } on Object {
    yield true;
  }
});

final onWifiProvider = FutureProvider<bool>((ref) async {
  ref.watch(onlineProvider);
  try {
    final r = await Connectivity().checkConnectivity();
    return r.contains(ConnectivityResult.wifi) || r.contains(ConnectivityResult.ethernet);
  } on Object {
    return true;
  }
});

final offlineAvailableProvider = FutureProvider.family<bool, String>(
  (ref, uri) => ref.watch(repositoryProvider).isAvailableOffline(uri),
);

/// Bytes of downloaded media in the disk cache (0 if the cache manager does
/// not expose its store).
final cacheSizeProvider = FutureProvider<int>((ref) async {
  final c = ref.watch(repositoryProvider).cache;
  return c is CacheManager ? c.store.getCacheSize() : 0;
});
