// Generates synthetic placeholder panoramas for every node in tour.json whose
// panorama_uri points at a bundled asset. Output is CC0 (our own work) and is
// NOT a photo of the museum. Run: dart run tools/gen_placeholders.dart
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;
import 'package:moaser_tour/domain/tour.dart';

void main() {
  final tour = parseTour(File('assets/tour/tour.json').readAsStringSync());
  for (final n in tour.nodes) {
    if (!n.panoramaUri.startsWith('asset:')) continue;
    final path = n.panoramaUri.substring(6);
    final out = n.panoramaType == PanoramaType.equirectangular ? _equirect(n) : _flat(n);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(img.encodeJpg(out, quality: 78));
    stdout.writeln('wrote $path (${out.width}x${out.height})');
  }
}

/// Box-shaped room rendered by ray casting from the centre.
img.Image _equirect(TourNode n) {
  const w = 2048, h = 1024;
  final im = img.Image(width: w, height: h);
  final tint = n.id.hashCode % 24;
  for (var y = 0; y < h; y++) {
    final pitch = (0.5 - y / h) * math.pi;
    for (var x = 0; x < w; x++) {
      final yaw = (x / w - 0.5) * 2 * math.pi;
      final dx = math.cos(pitch) * math.sin(yaw);
      final dy = math.sin(pitch);
      final dz = math.cos(pitch) * math.cos(yaw);
      im.setPixel(x, y, _room(dx, dy, dz, tint));
    }
  }
  for (final a in n.artworks) {
    _frame(im, (a.yaw + 180) / 360 * w, (90 - a.pitch) / 180 * h, w / 360 * 16, h / 180 * 20);
  }
  _label(im, 'PLACEHOLDER  ${n.id}', w ~/ 2, h ~/ 2 - 140);
  return im;
}

img.Color _room(double dx, double dy, double dz, int tint) {
  const half = 6.0, floorY = -1.6, ceilY = 3.0;
  double t = double.infinity;
  var kind = 0; // 0 wall-x, 1 wall-z, 2 floor, 3 ceiling
  if (dx.abs() > 1e-6) {
    final tx = half / dx.abs();
    if (tx < t) (t, kind) = (tx, 0);
  }
  if (dz.abs() > 1e-6) {
    final tz = half / dz.abs();
    if (tz < t) (t, kind) = (tz, 1);
  }
  if (dy < -1e-6) {
    final tf = floorY / dy;
    if (tf < t) (t, kind) = (tf, 2);
  }
  if (dy > 1e-6) {
    final tc = ceilY / dy;
    if (tc < t) (t, kind) = (tc, 3);
  }
  final px = dx * t, py = dy * t, pz = dz * t;
  switch (kind) {
    case 2:
      final grid = ((px * 1.5).floor() + (pz * 1.5).floor()).isEven;
      final v = (grid ? 58 : 50) - (t * 1.2).clamp(0, 20).toInt();
      return img.ColorRgb8(v, v + 2, v + 4);
    case 3:
      final beam = (px * 0.8 - px.floorToDouble() * 0.8).abs() < 0.08;
      final v = beam ? 150 : 120;
      return img.ColorRgb8(v, v, v - 4);
    default:
      final base = kind == 0 ? 138 : 120;
      final skirting = py < floorY + 0.15;
      final v = skirting ? 70 : base + tint - (t * 1.5).clamp(0, 20).toInt();
      return img.ColorRgb8(v, v - 1, v - 4 + (pz.isNegative ? 0 : 2));
  }
}

img.Image _flat(TourNode n) {
  const w = 1600, h = 1000;
  final im = img.Image(width: w, height: h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final cx = (x - w / 2).abs() / (w / 2);
      final floor = y > h * 0.62;
      final ceiling = y < h * 0.22;
      final corridor = cx < 0.25 + (y - h / 2).abs() / h * 0.6;
      final v = floor
          ? 52 + (y - h * 0.62) ~/ 40
          : ceiling
              ? 128
              : corridor
                  ? 150 - (cx * 60).toInt()
                  : 112;
      im.setPixel(x, y, img.ColorRgb8(v, v - 2, v - 8));
    }
  }
  _label(im, 'PLACEHOLDER  ${n.id}', w ~/ 2, h ~/ 2 - 60);
  return im;
}

void _frame(img.Image im, double cx, double cy, double fw, double fh) {
  img.fillRect(im,
      x1: (cx - fw / 2).round(), y1: (cy - fh / 2).round(),
      x2: (cx + fw / 2).round(), y2: (cy + fh / 2).round(),
      color: img.ColorRgb8(216, 210, 196));
  img.fillRect(im,
      x1: (cx - fw / 2 + 8).round(), y1: (cy - fh / 2 + 8).round(),
      x2: (cx + fw / 2 - 8).round(), y2: (cy + fh / 2 - 8).round(),
      color: img.ColorRgb8(156, 148, 131));
}

void _label(img.Image im, String text, int cx, int cy) {
  img.drawString(im, text, font: img.arial24, x: cx - text.length * 7, y: cy, color: img.ColorRgb8(30, 32, 34));
}
