/// Tour content model. Mirrors `assets/tour/tour.json` (schema in
/// `docs/tour.schema.json`). Hand-written parsing: no codegen needed.
library;

import 'dart:convert';

/// Parses and validates tour JSON. Throws [TourFormatException].
Tour parseTour(String source) {
  final Object? json;
  try {
    json = jsonDecode(source);
  } on FormatException catch (e) {
    throw TourFormatException('invalid JSON: ${e.message}');
  }
  if (json is! Map<String, dynamic>) throw TourFormatException('root must be an object');
  return Tour.fromJson(json);
}

bool isRemote(String uri) => uri.startsWith('http://') || uri.startsWith('https://');

class TourFormatException implements Exception {
  TourFormatException(this.message);
  final String message;
  @override
  String toString() => 'TourFormatException: $message';
}

enum PanoramaType { equirectangular, flatPhoto }

class Hotspot {
  const Hotspot({required this.targetNodeId, required this.yaw, required this.pitch, required this.label});

  factory Hotspot.fromJson(Map<String, dynamic> j) => Hotspot(
    targetNodeId: _str(j, 'target_node_id'),
    yaw: _num(j, 'yaw'),
    pitch: _num(j, 'pitch'),
    label: _str(j, 'label'),
  );

  final String targetNodeId;
  final double yaw;
  final double pitch;
  final String label;
}

class Artwork {
  const Artwork({
    required this.id,
    required this.title,
    required this.artist,
    required this.year,
    required this.descriptionFa,
    required this.descriptionEn,
    required this.yaw,
    required this.pitch,
    required this.imageUri,
    required this.licenseId,
  });

  factory Artwork.fromJson(Map<String, dynamic> j) => Artwork(
    id: _str(j, 'id'),
    title: _str(j, 'title'),
    artist: _str(j, 'artist'),
    year: _str(j, 'year'),
    descriptionFa: _str(j, 'description_fa'),
    descriptionEn: _str(j, 'description_en'),
    yaw: _num(j, 'yaw'),
    pitch: _num(j, 'pitch'),
    imageUri: (j['image_uri'] as String?) ?? '',
    licenseId: (j['license_id'] as String?) ?? '',
  );

  final String id;
  final String title;
  final String artist;
  final String year;
  final String descriptionFa;
  final String descriptionEn;
  final double yaw;
  final double pitch;
  final String imageUri;
  final String licenseId;

  String description(String lang) => lang == 'en' ? descriptionEn : descriptionFa;
}

class TourNode {
  const TourNode({
    required this.id,
    required this.titleFa,
    required this.titleEn,
    required this.floor,
    required this.panoramaUri,
    required this.panoramaType,
    required this.initialYaw,
    required this.initialPitch,
    required this.minimapX,
    required this.minimapY,
    required this.hotspots,
    required this.artworks,
    this.capturedAt = '',
  });

  factory TourNode.fromJson(Map<String, dynamic> j) {
    final type = _str(j, 'panorama_type');
    if (type != 'equirectangular' && type != 'flat_photo') {
      throw TourFormatException('node ${j['id']}: bad panorama_type "$type"');
    }
    final pos = j['minimap_position'];
    if (pos is! Map<String, dynamic>) {
      throw TourFormatException('node ${j['id']}: minimap_position missing');
    }
    return TourNode(
      id: _str(j, 'id'),
      titleFa: _str(j, 'title_fa'),
      titleEn: _str(j, 'title_en'),
      floor: _num(j, 'floor').toInt(),
      panoramaUri: _str(j, 'panorama_uri'),
      panoramaType: type == 'flat_photo' ? PanoramaType.flatPhoto : PanoramaType.equirectangular,
      initialYaw: _num(j, 'initial_yaw'),
      initialPitch: _num(j, 'initial_pitch'),
      minimapX: _num(pos, 'x'),
      minimapY: _num(pos, 'y'),
      hotspots: _list(j, 'hotspots').map(Hotspot.fromJson).toList(),
      artworks: _list(j, 'artworks').map(Artwork.fromJson).toList(),
      capturedAt: (j['captured_at'] as String?) ?? '',
    );
  }

  final String id;
  final String titleFa;
  final String titleEn;
  final int floor;
  final String panoramaUri;
  final PanoramaType panoramaType;
  final double initialYaw;
  final double initialPitch;

  /// Normalised 0..1 position on the floor plan.
  final double minimapX;
  final double minimapY;
  final List<Hotspot> hotspots;
  final List<Artwork> artworks;

  /// Capture date as written by the content team; empty = unknown (TODO).
  final String capturedAt;

  String title(String lang) => lang == 'en' ? titleEn : titleFa;
}

class Tour {
  Tour({required this.schemaVersion, required this.version, required this.startNodeId, required this.nodes}) {
    final ids = <String>{};
    for (final n in nodes) {
      if (!ids.add(n.id)) throw TourFormatException('duplicate node id ${n.id}');
    }
    if (!ids.contains(startNodeId)) throw TourFormatException('start_node_id $startNodeId not found');
    for (final n in nodes) {
      for (final h in n.hotspots) {
        if (!ids.contains(h.targetNodeId)) {
          throw TourFormatException('node ${n.id}: hotspot target ${h.targetNodeId} not found');
        }
      }
    }
  }

  factory Tour.fromJson(Map<String, dynamic> j) {
    final schema = _num(j, 'schema_version').toInt();
    if (schema != supportedSchema) {
      throw TourFormatException('unsupported schema_version $schema');
    }
    final nodes = _list(j, 'nodes').map(TourNode.fromJson).toList();
    if (nodes.isEmpty) throw TourFormatException('no nodes');
    return Tour(
      schemaVersion: schema,
      version: _str(j, 'version'),
      startNodeId: _str(j, 'start_node_id'),
      nodes: nodes,
    );
  }

  static const supportedSchema = 1;

  final int schemaVersion;
  final String version;
  final String startNodeId;
  final List<TourNode> nodes;

  late final Map<String, TourNode> _byId = {for (final n in nodes) n.id: n};
  TourNode node(String id) => _byId[id] ?? _byId[startNodeId]!;
  bool has(String id) => _byId.containsKey(id);

  List<int> get floors => (nodes.map((n) => n.floor).toSet().toList())..sort();
  Iterable<TourNode> onFloor(int floor) => nodes.where((n) => n.floor == floor);

  /// Artwork plus the node that holds it.
  Iterable<(TourNode, Artwork)> get artworks sync* {
    for (final n in nodes) {
      for (final a in n.artworks) {
        yield (n, a);
      }
    }
  }
}

/// One `assets_manifest.json` record.
class AssetLicense {
  const AssetLicense({
    required this.id,
    required this.path,
    required this.sourceUrl,
    required this.license,
    required this.author,
    required this.attributionText,
    required this.retrievedAt,
  });

  factory AssetLicense.fromJson(Map<String, dynamic> j) => AssetLicense(
    id: _str(j, 'id'),
    path: (j['path'] as String?) ?? '',
    sourceUrl: (j['source_url'] as String?) ?? '',
    license: _str(j, 'license'),
    author: (j['author'] as String?) ?? '',
    attributionText: (j['attribution_text'] as String?) ?? '',
    retrievedAt: (j['retrieved_at'] as String?) ?? '',
  );

  /// Licenses we may show in the app.
  static const open = {'CC0', 'CC-BY-4.0', 'CC-BY-SA-4.0', 'CC-BY-3.0', 'CC-BY-SA-3.0', 'PD', 'OFL-1.1'};

  final String id;

  /// Asset path or URL this record covers (matches `panorama_uri` without `asset:`).
  final String path;
  final String sourceUrl;
  final String license;
  final String author;
  final String attributionText;
  final String retrievedAt;

  bool get displayable => open.contains(license);
}

String _str(Map<String, dynamic> j, String k) {
  final v = j[k];
  if (v is String) return v;
  throw TourFormatException('"$k" must be a string');
}

double _num(Map<String, dynamic> j, String k) {
  final v = j[k];
  if (v is num) return v.toDouble();
  throw TourFormatException('"$k" must be a number');
}

Iterable<Map<String, dynamic>> _list(Map<String, dynamic> j, String k) {
  final v = j[k] ?? const [];
  if (v is! List) throw TourFormatException('"$k" must be a list');
  return v.map((e) {
    if (e is Map<String, dynamic>) return e;
    throw TourFormatException('"$k" items must be objects');
  });
}

/// Manifest record covering a panorama/image URI, or null if none.
AssetLicense? licenseForUri(Map<String, AssetLicense> manifest, String uri) {
  final p = uri.startsWith('asset:') ? uri.substring(6) : uri;
  for (final e in manifest.values) {
    if (e.path == p) return e;
  }
  return null;
}
