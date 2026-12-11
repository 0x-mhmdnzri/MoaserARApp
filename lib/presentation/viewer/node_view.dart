import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:panorama_viewer/panorama_viewer.dart' as pv;

import '../../core/theme.dart';
import '../../data/tour_repository.dart';
import '../../domain/tour.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/common.dart';

/// Renders one node: a 360° sphere (equirectangular) or a pan/zoom flat photo.
/// Both share the hotspot system (yaw/pitch in degrees).
class NodeView extends StatefulWidget {
  const NodeView({
    super.key,
    required this.node,
    required this.gyro,
    required this.blocked,
    required this.onArtwork,
    required this.onYaw,
  });

  final TourNode node;
  final bool gyro;

  /// Non-null: media may not be fetched (e.g. Wi-Fi only); shown as error.
  final String? blocked;
  final ValueChanged<Artwork> onArtwork;
  final ValueChanged<double> onYaw;

  @override
  State<NodeView> createState() => NodeViewState();
}

class NodeViewState extends State<NodeView> {
  final _pano = pv.PanoramaController();
  final _flat = TransformationController();
  late ImageProvider _image;
  Future<Size>? _size;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _image = imageFor(widget.node.panoramaUri);
    _size = widget.blocked == null ? _resolve(_image) : null;
  }

  @override
  void didUpdateWidget(NodeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.node.panoramaUri != widget.node.panoramaUri || oldWidget.blocked != widget.blocked) _load();
  }

  @override
  void dispose() {
    _pano.dispose();
    _flat.dispose();
    super.dispose();
  }

  static const _chip = Size(240, 48);
  double _flatWidth = 0;
  double _viewWidth = 0;

  /// Compass tap: look toward yaw 0 (map up).
  void faceNorth() {
    if (widget.node.panoramaType == PanoramaType.equirectangular) {
      _pano.setView(0, 0);
    } else if (_flatWidth > 0) {
      final s = _flat.value.getMaxScaleOnAxis();
      final x = (_flatWidth * s / 2 - _viewWidth / 2).clamp(0.0, math.max(0.0, _flatWidth * s - _viewWidth));
      _flat.value = Matrix4.translationValues(-x.toDouble(), _flat.value.getTranslation().y, 0)
        ..scaleByDouble(s, s, 1, 1);
      widget.onYaw(0);
    }
  }

  void zoomBy(double factor) {
    if (widget.node.panoramaType == PanoramaType.equirectangular) {
      _pano.setZoom((_pano.getZoom() * factor).clamp(1.0, 5.0));
    } else {
      final m = _flat.value.clone();
      final s = m.getMaxScaleOnAxis();
      final target = (s * factor).clamp(1.0, 4.0) / s;
      final c = (context.size ?? Size.zero).center(Offset.zero);
      _flat.value = Matrix4.translationValues(c.dx, c.dy, 0)
        ..scaleByDouble(target, target, 1, 1)
        ..translateByDouble(-c.dx, -c.dy, 0, 1)
        ..multiply(m);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (widget.blocked != null) {
      return ErrorView(message: widget.blocked!);
    }
    return FutureBuilder<Size>(
      future: _size,
      builder: (context, snap) {
        if (snap.hasError) {
          return ErrorView(message: l.errorImage, onRetry: () => setState(_load));
        }
        if (!snap.hasData) {
          return const ColoredBox(
            color: AppColors.viewerBg,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return widget.node.panoramaType == PanoramaType.equirectangular ? _sphere(l) : _flatPhoto(l, snap.data!);
      },
    );
  }

  Widget _sphere(AppLocalizations l) {
    final n = widget.node;
    return pv.PanoramaViewer(
      panoramaController: _pano,
      longitude: n.initialYaw,
      latitude: n.initialPitch,
      sensorControl: widget.gyro ? pv.SensorControl.orientation : pv.SensorControl.none,
      onViewChanged: (lon, lat, tilt) => widget.onYaw(lon),
      hotspots: [
        for (final a in n.artworks)
          pv.Hotspot(
            longitude: a.yaw,
            latitude: a.pitch,
            width: _chip.width,
            height: _chip.height,
            widget: Center(
              child: ArtworkChip(artwork: a, onTap: () => widget.onArtwork(a)),
            ),
          ),
      ],
      child: Image(image: _image),
    );
  }

  /// Fallback for nodes without a 360° image. yaw −180..180 maps across the
  /// image width, pitch 90..−90 top to bottom (same convention as equirect).
  Widget _flatPhoto(AppLocalizations l, Size img) {
    final n = widget.node;
    return LayoutBuilder(
      builder: (context, box) {
        final h = box.maxHeight;
        final w = h * img.width / img.height;
        _flatWidth = w;
        _viewWidth = box.maxWidth;
        Offset at(double yaw, double pitch) => Offset((yaw + 180) / 360 * w, (90 - pitch) / 180 * h);
        if (_flat.value.isIdentity()) {
          final start = at(n.initialYaw, 0).dx - box.maxWidth / 2;
          _flat.value = Matrix4.translationValues(-start.clamp(0.0, math.max(0.0, w - box.maxWidth)).toDouble(), 0, 0);
          widget.onYaw(n.initialYaw);
        }
        return InteractiveViewer(
          transformationController: _flat,
          constrained: false,
          minScale: 1,
          maxScale: 4,
          onInteractionUpdate: (_) {
            final left = -_flat.value.getTranslation().x / _flat.value.getMaxScaleOnAxis();
            final scale = _flat.value.getMaxScaleOnAxis();
            final centreX = left + box.maxWidth / 2 / scale;
            widget.onYaw(centreX / w * 360 - 180);
          },
          child: SizedBox(
            width: w,
            height: h,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image(image: _image, fit: BoxFit.fill),
                ),
                for (final a in n.artworks)
                  _place(
                    at(a.yaw, a.pitch),
                    _chip,
                    Center(
                      child: ArtworkChip(artwork: a, onTap: () => widget.onArtwork(a)),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _place(Offset c, Size s, Widget child) =>
      Positioned(left: c.dx - s.width / 2, top: c.dy - s.height / 2, width: s.width, height: s.height, child: child);
}

/// Loads the image fully (doubles as precache) and returns its pixel size.
Future<Size> _resolve(ImageProvider provider) {
  final done = Completer<Size>();
  final stream = provider.resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (info, _) {
      if (!done.isCompleted) {
        done.complete(Size(info.image.width.toDouble(), info.image.height.toDouble()));
      }
      stream.removeListener(listener);
    },
    onError: (e, s) {
      if (!done.isCompleted) done.completeError(e, s);
      stream.removeListener(listener);
    },
  );
  stream.addListener(listener);
  return done.future;
}

/// Artwork marker on the photo: white info dot + title pill (design).
class ArtworkChip extends StatelessWidget {
  const ArtworkChip({super.key, required this.artwork, required this.onTap});
  final Artwork artwork;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      label: AppLocalizations.of(context).artworkInfo(artwork.title),
      radius: 28,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 14, 4),
        decoration: BoxDecoration(color: AppColors.scrim, borderRadius: BorderRadius.circular(28)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.text),
              child: const InfoGlyph(size: 20),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 170),
              child: Text(
                artwork.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Street View-style ground navigation: a ring on the floor with one arrow
/// per hotspot, placed by its direction relative to the current view yaw.
/// Geometry is physical (not mirrored in RTL).
class GroundNav extends StatelessWidget {
  const GroundNav({super.key, required this.hotspots, required this.yaw, required this.onTap});
  final List<Hotspot> hotspots;
  final ValueListenable<double> yaw;
  final ValueChanged<Hotspot> onTap;

  /// Hotspot direction relative to view, in radians (−π..π, 0 = ahead).
  static double relative(double hotspotYaw, double viewYaw) {
    final d = ((hotspotYaw - viewYaw + 540) % 360) - 180;
    return d * math.pi / 180;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final k = math.min(1.0, box.maxWidth / 390);
        final c = Offset(box.maxWidth / 2, box.maxHeight / 2);
        final rx = 140 * k, ry = 64 * k;
        return ValueListenableBuilder<double>(
          valueListenable: yaw,
          builder: (context, y, _) {
            final rel = [for (final h in hotspots) relative(h.yaw, y)];
            var front = -1;
            for (var i = 0; i < rel.length; i++) {
              if (rel[i].abs() < math.pi / 4 && (front < 0 || rel[i].abs() < rel[front].abs())) front = i;
            }
            Offset at(double a) => c + Offset(rx * math.sin(a), -ry * math.cos(a));
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _RingPainter(center: c, k: k, ends: [for (final a in rel) at(a)]),
                    ),
                  ),
                ),
                for (var i = 0; i < hotspots.length; i++)
                  Positioned(
                    left: at(rel[i]).dx - 32,
                    top: at(rel[i]).dy - 32,
                    width: 64,
                    height: 64,
                    child: Pressable(
                      onTap: () => onTap(hotspots[i]),
                      label: l.goTo(hotspots[i].label),
                      radius: 32,
                      child: Transform.rotate(
                        angle: rel[i],
                        child: const CustomPaint(painter: _ChevronPainter()),
                      ),
                    ),
                  ),
                if (front >= 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: at(rel[front]).dy - 66,
                    child: ExcludeSemantics(
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                          decoration: BoxDecoration(color: AppColors.scrim, borderRadius: BorderRadius.circular(10)),
                          child: Text(
                            hotspots[front].label,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.center, required this.k, required this.ends});
  final Offset center;
  final double k;
  final List<Offset> ends;

  @override
  void paint(Canvas canvas, Size size) {
    final road = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 10 * k
      ..strokeCap = StrokeCap.round;
    for (final e in ends) {
      canvas.drawLine(center, e, road);
    }
    final ring = Rect.fromCenter(center: center, width: 300 * k, height: 88 * k);
    canvas.drawOval(
      ring.shift(const Offset(0, 2)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.black.withValues(alpha: 0.25),
    );
    canvas.drawOval(
      ring,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => true;
}

/// Forward chevron from the design (64×44 glyph), centred in its box.
class _ChevronPainter extends CustomPainter {
  const _ChevronPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2 - 32, size.height / 2 - 22);
    final p = Path()
      ..moveTo(6, 38)
      ..lineTo(32, 10)
      ..lineTo(58, 38)
      ..lineTo(46, 38)
      ..lineTo(32, 23)
      ..lineTo(18, 38)
      ..close();
    canvas.drawPath(p, Paint()..color = Colors.white);
    canvas.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.black.withValues(alpha: 0.45),
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter old) => false;
}
