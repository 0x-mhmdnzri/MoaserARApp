import 'dart:async';
import 'dart:math' as math;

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
    required this.onHotspot,
    required this.onArtwork,
    required this.onYaw,
  });

  final TourNode node;
  final bool gyro;

  /// Non-null: media may not be fetched (e.g. Wi-Fi only); shown as error.
  final String? blocked;
  final ValueChanged<Hotspot> onHotspot;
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
            color: AppColors.ground,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return widget.node.panoramaType == PanoramaType.equirectangular
            ? _sphere(l)
            : _flatPhoto(l, snap.data!);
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
        for (final h in n.hotspots)
          pv.Hotspot(
            longitude: h.yaw,
            latitude: h.pitch,
            width: 120,
            height: 104,
            widget: HotspotArrow(hotspot: h, onTap: () => widget.onHotspot(h)),
          ),
        for (final a in n.artworks)
          pv.Hotspot(
            longitude: a.yaw,
            latitude: a.pitch,
            width: 64,
            height: 64,
            widget: ArtworkDot(artwork: a, onTap: () => widget.onArtwork(a)),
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
                Positioned.fill(child: Image(image: _image, fit: BoxFit.fill)),
                for (final hs in n.hotspots)
                  _place(at(hs.yaw, hs.pitch), const Size(120, 104),
                      HotspotArrow(hotspot: hs, onTap: () => widget.onHotspot(hs))),
                for (final a in n.artworks)
                  _place(at(a.yaw, a.pitch), const Size(64, 64),
                      ArtworkDot(artwork: a, onTap: () => widget.onArtwork(a))),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _place(Offset c, Size s, Widget child) => Positioned(
        left: c.dx - s.width / 2,
        top: c.dy - s.height / 2,
        width: s.width,
        height: s.height,
        child: child,
      );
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

/// Navigation arrow (design: tilted ring + label).
class HotspotArrow extends StatelessWidget {
  const HotspotArrow({super.key, required this.hotspot, required this.onTap});
  final Hotspot hotspot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).goTo(hotspot.label),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.004)
                ..rotateX(0.6),
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.scrim,
                  border: Border.all(color: AppColors.accent, width: 2),
                ),
                child: const Icon(Icons.arrow_upward, color: AppColors.accent, size: 30),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(color: AppColors.scrim, borderRadius: BorderRadius.circular(10)),
              child: Text(
                hotspot.label,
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

/// White artwork dot (design: info glyph with halo).
class ArtworkDot extends StatelessWidget {
  const ArtworkDot({super.key, required this.artwork, required this.onTap});
  final Artwork artwork;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).artworkInfo(artwork.title),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.text,
              boxShadow: [BoxShadow(color: AppColors.text.withValues(alpha: 0.22), spreadRadius: 8)],
            ),
            child: const Icon(Icons.info_outline, color: AppColors.ground, size: 22),
          ),
        ),
      ),
    );
  }
}
