import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../domain/tour.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/common.dart';

/// Where a node sits inside [room]: `minimap_position` (0..1) with a 10% margin.
/// Geometry is never mirrored in RTL: it is a plan, not text.
Offset planPoint(TourNode n, Rect room) {
  final r = room.deflate(room.shortestSide * 0.1);
  return Offset(r.left + n.minimapX * r.width, r.top + n.minimapY * r.height);
}

/// Floor plan: room outline, captured routes (hotspot links, blue), photo
/// points (white) and the current point (turquoise) with a facing cone.
/// Map up = yaw 0. Inner walls are not drawn: no verified plan exists yet.
class FloorPlanPainter extends CustomPainter {
  FloorPlanPainter({
    required this.tour,
    required this.floor,
    required this.current,
    this.yaw,
    this.large = false,
    this.hereAt,
    this.routeT = 1,
  }) : super(repaint: yaw);

  final Tour tour;
  final int floor;
  final String? current;
  final ValueNotifier<double>? yaw;

  /// Full-screen map style (thicker lines; points are widgets instead).
  final bool large;

  /// Where to draw the current point (animated by [Minimap]); defaults to
  /// the current node's plan position.
  final Offset? hereAt;

  /// 0..1: how much of the route is drawn (the map draws it in on open).
  final double routeT;

  static Rect roomOf(Size size, {required bool large}) => (Offset.zero & size).deflate(large ? 24 : 4);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = roomOf(size, large: large);
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(large ? 2 : 6));
    canvas.drawRRect(rr, Paint()..color = large ? AppColors.mapRoom : AppColors.surface);
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = large ? 3 : 1.5
        ..color = large ? AppColors.mapWall : AppColors.handle,
    );

    final nodes = tour.onFloor(floor).toList();
    final route = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = large ? 7 : 4
      ..color = AppColors.route.withValues(alpha: large ? 0.85 : 0.8);
    // Each link once (A→B and B→A are one corridor), drawn in tour order so
    // the route grows like a walk.
    final seen = <String>{};
    final segs = <(Offset, Offset)>[];
    for (final n in nodes) {
      for (final h in n.hotspots) {
        final t = tour.node(h.targetNodeId);
        final key = ([n.id, t.id]..sort()).join('|');
        if (t.floor == floor && seen.add(key)) segs.add((planPoint(n, rect), planPoint(t, rect)));
      }
    }
    var budget = segs.fold<double>(0, (s, e) => s + (e.$2 - e.$1).distance) * routeT;
    for (final (a, b) in segs) {
      if (budget <= 0) break;
      final len = (b - a).distance;
      canvas.drawLine(a, len <= budget ? b : a + (b - a) * (budget / len), route);
      budget -= len;
    }
    if (large) return;

    for (final n in nodes) {
      if (n.id != current) canvas.drawCircle(planPoint(n, rect), 3.5, Paint()..color = AppColors.text);
    }
    final cur = current == null ? null : tour.node(current!);
    if (cur == null || cur.floor != floor) return;
    final c = hereAt ?? planPoint(cur, rect);
    if (yaw != null) {
      final a = (yaw!.value - 90) * math.pi / 180;
      const spread = 0.5;
      final r = size.shortestSide * 0.3;
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy)
          ..lineTo(c.dx + r * math.cos(a - spread), c.dy + r * math.sin(a - spread))
          ..lineTo(c.dx + r * math.cos(a + spread), c.dy + r * math.sin(a + spread))
          ..close(),
        Paint()..color = AppColors.here.withValues(alpha: 0.4),
      );
    }
    canvas.drawCircle(c, 7, Paint()..color = AppColors.ground);
    canvas.drawCircle(c, 5.5, Paint()..color = AppColors.here);
  }

  @override
  bool shouldRepaint(FloorPlanPainter old) =>
      old.current != current ||
      old.floor != floor ||
      old.tour != tour ||
      old.large != large ||
      old.hereAt != hereAt ||
      old.routeT != routeT;
}

/// Viewer's bottom map card (148dp); tap opens the Map screen.
class Minimap extends StatelessWidget {
  const Minimap({super.key, required this.tour, required this.node, required this.yaw, required this.onTap});

  final Tour tour;
  final TourNode node;
  final ValueNotifier<double> yaw;
  final VoidCallback onTap;

  static const _size = Size(128, 100);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Pressable(
      onTap: onTap,
      label: l.mapLabel,
      radius: 14,
      child: Container(
        width: 148,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: AppColors.scrimStrong, borderRadius: BorderRadius.circular(14)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l.map, style: const TextStyle(fontSize: 12, color: AppColors.text2)),
                Text(
                  l.floorN(fmtNum(context, node.floor)),
                  style: const TextStyle(fontSize: 12, color: AppColors.text2),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // The "you are here" dot glides to the new node (520 ms).
            TweenAnimationBuilder<Offset>(
              tween: Tween(end: planPoint(node, FloorPlanPainter.roomOf(_size, large: false))),
              duration: Motion.of(context, 520),
              curve: Motion.out,
              builder: (context, at, _) => RepaintBoundary(
                child: CustomPaint(
                  size: _size,
                  painter: FloorPlanPainter(tour: tour, floor: node.floor, current: node.id, yaw: yaw, hereAt: at),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
