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

class NodeViewState extends State<NodeView> with SingleTickerProviderStateMixin {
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

  // Drives animated view changes (face north, zoom steps).
  late final _move = AnimationController(vsync: this);
  VoidCallback? _tick;

  @override
  void dispose() {
    _move.dispose();
    _pano.dispose();
    _flat.dispose();
    super.dispose();
  }

  /// Runs [step] with t 0..1 over [ms] (ease-out), or once at t = 1 under
  /// reduced motion.
  void _animate(int ms, void Function(double t) step) {
    if (_tick != null) _move.removeListener(_tick!);
    _move.stop();
    if (Motion.reduced(context)) return step(1);
    _tick = () => step(Motion.out.transform(_move.value));
    _move
      ..duration = Duration(milliseconds: ms)
      ..addListener(_tick!)
      ..forward(from: 0);
  }

  bool get _isPano => widget.node.panoramaType == PanoramaType.equirectangular;

  static const minZoom = 1.0, maxZoom = 2.5;

  /// Current zoom factor (1 = no zoom).
  double get zoom => _isPano ? _pano.getZoom() : _flat.value.getMaxScaleOnAxis();

  static const _chip = Size(240, 48);
  double _flatWidth = 0;
  double _viewWidth = 0;

  /// Compass tap: turn to yaw 0 (map up) along the shorter way (480 ms).
  void faceNorth() {
    if (_isPano) {
      final lon0 = _pano.getLongitude(), lat0 = _pano.getLatitude();
      final d = ((0 - lon0 + 540) % 360) - 180;
      _animate(480, (t) => _pano.setView(lat0 * (1 - t), lon0 + d * t));
    } else if (_flatWidth > 0) {
      final s = _flat.value.getMaxScaleOnAxis();
      final x = (_flatWidth * s / 2 - _viewWidth / 2).clamp(0.0, math.max(0.0, _flatWidth * s - _viewWidth));
      _flat.value = Matrix4.translationValues(-x.toDouble(), _flat.value.getTranslation().y, 0)
        ..scaleByDouble(s, s, 1, 1);
      widget.onYaw(0);
    }
  }

  /// One zoom step (±0.5, within [minZoom]..[maxZoom]), eased over 260 ms.
  /// Returns the new zoom factor.
  double zoomStep(int dir) {
    final from = zoom;
    final to = ((from * 2).round() / 2 + 0.5 * dir).clamp(minZoom, maxZoom);
    if (_isPano) {
      _animate(260, (t) => _pano.setZoom(from + (to - from) * t));
    } else {
      final m = _flat.value.clone();
      final c = (context.size ?? Size.zero).center(Offset.zero);
      _animate(260, (t) {
        final k = (from + (to - from) * t) / from;
        _flat.value = Matrix4.translationValues(c.dx, c.dy, 0)
          ..scaleByDouble(k, k, 1, 1)
          ..translateByDouble(-c.dx, -c.dy, 0, 1)
          ..multiply(m);
      });
    }
    return to;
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
          return ColoredBox(
            color: AppColors.ground,
            child: Center(
              child: Spinner(size: 28, color: AppColors.text2, label: l.loadingPlace),
            ),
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
      maxZoom: maxZoom,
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
          minScale: minZoom,
          maxScale: maxZoom,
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

/// Artwork marker on the photo: white info dot + title pill (design). It
/// rises in with the node and its dot sends out two soft pulses.
class ArtworkChip extends StatelessWidget {
  const ArtworkChip({super.key, required this.artwork, required this.onTap});
  final Artwork artwork;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Entrance(
      delay: 160,
      duration: 360,
      dy: 10,
      child: Pressable(
        onTap: onTap,
        label: AppLocalizations.of(context).artworkInfo(artwork.title),
        radius: 28,
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 14, 4),
          decoration: BoxDecoration(color: AppColors.scrim, borderRadius: BorderRadius.circular(28)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _PulseDot(),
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
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot();

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context) || _c.isAnimating) return;
    Future<void>.delayed(const Duration(milliseconds: 600), () async {
      for (var i = 0; i < 2 && mounted; i++) {
        await _c.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, child) {
      final v = Curves.easeOut.transform(_c.value);
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.text,
          boxShadow: _c.isAnimating
              ? [
                  BoxShadow(
                    color: AppColors.text.withValues(alpha: 0.6 * (1 - v)),
                    spreadRadius: 18 * v,
                  ),
                ]
              : null,
        ),
        child: child,
      );
    },
    child: const InfoGlyph(size: 20),
  );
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
                      painter: _RingPainter(center: c, k: k),
                    ),
                  ),
                ),
                for (var i = 0; i < hotspots.length; i++)
                  Positioned(
                    left: at(rel[i]).dx - 32,
                    top: at(rel[i]).dy - 32,
                    width: 64,
                    height: 64,
                    child: Entrance(
                      delay: 120 + i * 70,
                      duration: 360,
                      dy: 10,
                      child: Pressable(
                        onTap: () => onTap(hotspots[i]),
                        label: l.goTo(hotspots[i].label),
                        radius: 32,
                        child: Transform.rotate(
                          angle: rel[i],
                          child: const CustomPaint(painter: GroundArrowPainter()),
                        ),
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
                        child: Entrance(
                          delay: 120,
                          duration: 360,
                          dy: 10,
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
  const _RingPainter({required this.center, required this.k});
  final Offset center;
  final double k;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 300 * k, height: 88 * k),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.center != center || old.k != k;
}

/// Forward chevron from the design (64×44 glyph), centred in its box.
class GroundArrowPainter extends CustomPainter {
  const GroundArrowPainter();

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
  bool shouldRepaint(GroundArrowPainter old) => false;
}
