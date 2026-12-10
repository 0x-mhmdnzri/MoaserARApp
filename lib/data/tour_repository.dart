import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../domain/tour.dart';

const tourAsset = 'assets/tour/tour.json';
const manifestAsset = 'assets/tour/assets_manifest.json';

/// Remote tour location, set at build time:
/// `flutter run --dart-define=TOUR_URL=https://…/tour.json`. Empty = bundled tour.
const tourUrl = String.fromEnvironment('TOUR_URL');

class TourRepository {
  TourRepository({AssetBundle? bundle, BaseCacheManager? cache, this.remoteUrl = tourUrl})
      : _bundle = bundle ?? rootBundle,
        // ignore: prefer_initializing_formals
        _cache = cache;

  final AssetBundle _bundle;
  final BaseCacheManager? _cache;
  final String remoteUrl;

  BaseCacheManager get cache => _cache ?? DefaultCacheManager();

  /// Remote tour (cached on disk for offline use) with the bundled tour as
  /// fallback. A corrupt remote file falls back too; a corrupt bundled file throws.
  Future<Tour> loadTour() async {
    if (remoteUrl.isNotEmpty) {
      try {
        final file = await cache.getSingleFile(remoteUrl);
        return parseTour(await file.readAsString());
      } on Object {
        final cached = await cache.getFileFromCache(remoteUrl);
        if (cached != null) {
          try {
            return parseTour(await cached.file.readAsString());
          } on Object {
            // Fall through to the bundled tour.
          }
        }
      }
    }
    return parseTour(await _bundle.loadString(tourAsset));
  }

  Future<Map<String, AssetLicense>> loadManifest() async {
    final raw = jsonDecode(await _bundle.loadString(manifestAsset));
    if (raw is! List) throw TourFormatException('manifest must be a list');
    return {
      for (final e in raw.cast<Map<String, dynamic>>().map(AssetLicense.fromJson)) e.id: e,
    };
  }

  /// True when the media is usable without network.
  Future<bool> isAvailableOffline(String uri) async {
    if (!isRemote(uri)) return true;
    return await cache.getFileFromCache(uri) != null;
  }
}

/// `asset:<path>` → bundled asset, `http(s)://` → disk-cached network image,
/// anything else → local file path.
ImageProvider imageFor(String uri) {
  if (uri.startsWith('asset:')) return AssetImage(uri.substring(6));
  if (isRemote(uri)) return CachedNetworkImageProvider(uri);
  return FileImage(File(uri));
}
