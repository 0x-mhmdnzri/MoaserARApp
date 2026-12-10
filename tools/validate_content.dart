// Content pipeline check. Run from repo root: dart run tools/validate_content.dart
// Checks: tour.json parses against the model (schema v1, ids, hotspot targets),
// every bundled asset has a manifest record with a license, artworks without a
// usable license are listed for docs/LICENSE_TODO.md, and equirectangular
// panoramas are 2:1. Exit code 1 on any error.
import 'dart:convert';
import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:moaser_tour/domain/tour.dart';

void main(List<String> args) {
  final tourPath = args.isNotEmpty ? args[0] : 'assets/tour/tour.json';
  final manifestPath = args.length > 1 ? args[1] : 'assets/tour/assets_manifest.json';
  final errors = <String>[];
  final warnings = <String>[];

  final Tour tour;
  try {
    tour = parseTour(File(tourPath).readAsStringSync());
  } on Object catch (e) {
    stderr.writeln('ERROR $tourPath: $e');
    exit(1);
  }

  final manifest = <String, AssetLicense>{};
  final byPath = <String, AssetLicense>{};
  try {
    final raw = jsonDecode(File(manifestPath).readAsStringSync()) as List;
    for (final m in raw.cast<Map<String, dynamic>>()) {
      final e = AssetLicense.fromJson(m);
      for (final k in ['id', 'source_url', 'license', 'author', 'attribution_text', 'retrieved_at']) {
        if ((m[k] as String?)?.isEmpty ?? true) errors.add('manifest ${e.id}: "$k" is empty');
      }
      if (!AssetLicense.open.contains(e.license)) {
        warnings.add('manifest ${e.id}: license "${e.license}" is not in the open list; it will not be shown');
      }
      if (manifest.containsKey(e.id)) errors.add('manifest: duplicate id ${e.id}');
      manifest[e.id] = e;
      final p = m['path'] as String?;
      if (p != null) byPath[p] = e;
    }
  } on Object catch (e) {
    stderr.writeln('ERROR $manifestPath: $e');
    exit(1);
  }

  // Every bundled file needs a manifest record.
  for (final dir in ['assets/tour/panoramas', 'assets/fonts']) {
    final d = Directory(dir);
    if (!d.existsSync()) continue;
    for (final f in d.listSync().whereType<File>()) {
      final p = f.path.replaceAll(r'\', '/');
      if (!byPath.containsKey(p)) errors.add('$p has no assets_manifest.json entry');
    }
  }

  for (final n in tour.nodes) {
    final uri = n.panoramaUri;
    if (isRemote(uri)) {
      warnings.add('node ${n.id}: remote panorama not checked offline ($uri)');
      if (!manifest.values.any((m) => m.sourceUrl == uri)) {
        errors.add('node ${n.id}: remote panorama has no manifest entry with source_url = $uri');
      }
      continue;
    }
    final path = uri.startsWith('asset:') ? uri.substring(6) : uri;
    final file = File(path);
    if (!file.existsSync()) {
      errors.add('node ${n.id}: missing file $path');
      continue;
    }
    if (!byPath.containsKey(path)) errors.add('node ${n.id}: $path has no manifest entry');
    final bytes = file.readAsBytesSync();
    final decoded = img.findDecoderForData(bytes)?.startDecode(bytes);
    if (decoded == null) {
      errors.add('node ${n.id}: cannot read image header of $path');
      continue;
    }
    if (n.panoramaType == PanoramaType.equirectangular && decoded.width != decoded.height * 2) {
      errors.add('node ${n.id}: equirectangular must be 2:1, got ${decoded.width}x${decoded.height}');
    }
    if (decoded.width > 8192) warnings.add('node ${n.id}: ${decoded.width}px wide; >8192 may fail on GPUs');
  }

  final todo = [
    for (final (n, a) in tour.artworks)
      if (!(manifest[a.licenseId]?.displayable ?? false)) '${a.id} (node ${n.id})',
  ];

  for (final w in warnings) {
    stdout.writeln('WARN  $w');
  }
  for (final e in errors) {
    stderr.writeln('ERROR $e');
  }
  stdout.writeln('${tour.nodes.length} nodes, ${manifest.length} manifest entries, '
      '${todo.length} artworks need license review${todo.isEmpty ? '' : ': ${todo.join(', ')}'}');
  if (errors.isNotEmpty) exit(1);
  stdout.writeln('OK');
}
