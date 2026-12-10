import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../domain/tour.dart';
import '../../l10n/app_localizations.dart';

/// Floor plan: nodes at `minimap_position` (0..1), links from hotspots,
/// current node with a facing cone. Map up = yaw 0. Geometry is never mirrored
/// in RTL: it is a plan, not text.
class FloorPlanPainter extends CustomPainter {
  FloorPlanPainter({
    required this.tour,
    required this.floor,
    required this.current,
    required this.yaw,
  }) : super(repaint: yaw);

  final Tour tour;
  final int floor;
  final String current;
  final ValueNotifier<double> yaw;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = AppColors.muted;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(6)),
      frame,
    );

    Offset at(TourNode n) =>
        Offset(n.minimapX * size.width, n.minimapY * size.height);
    final nodes = tour.onFloor(floor).toList();
    final link = Paint()
      ..color = AppColors.mapLink
      ..strokeWidth = 1.5;
    for (final n in nodes) {
      for (final h in n.hotspots) {
        final t = tour.node(h.targetNodeId);
        if (t.floor == floor) canvas.drawLine(at(n), at(t), link);
      }
    }
    for (final n in nodes) {
      if (n.id == current) continue;
      canvas.drawCircle(at(n), 4, Paint()..color = AppColors.mapNode);
    }
    final cur = tour.node(current);
    if (cur.floor != floor) return;
    final c = at(cur);
    final a = (yaw.value - 90) * math.pi / 180;
    const spread = 0.45;
    final r = size.shortestSide * 0.3;
    final cone = Path()
      ..moveTo(c.dx, c.dy)
      ..lineTo(c.dx + r * math.cos(a - spread), c.dy + r * math.sin(a - spread))
      ..lineTo(c.dx + r * math.cos(a + spread), c.dy + r * math.sin(a + spread))
      ..close();
    canvas.drawPath(
      cone,
      Paint()..color = AppColors.accent.withValues(alpha: 0.35),
    );
    canvas.drawCircle(c, 6, Paint()..color = AppColors.ground);
    canvas.drawCircle(c, 5, Paint()..color = AppColors.accent);
  }

  @override
  bool shouldRepaint(FloorPlanPainter old) =>
      old.current != current || old.floor != floor || old.tour != tour;
}

/// Small overlay card; tap opens the full floor plan.
class Minimap extends StatelessWidget {
  const Minimap({
    super.key,
    required this.tour,
    required this.node,
    required this.yaw,
    required this.onTap,
  });

  final Tour tour;
  final TourNode node;
  final ValueNotifier<double> yaw;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final floor = l.floorN(fmtNum(context, node.floor));
    return Semantics(
      button: true,
      label: l.mapLabel(floor),
      excludeSemantics: true,
      child: Material(
        color: AppColors.scrim,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: SizedBox(
              width: 128,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l.map,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.text2,
                        ),
                      ),
                      Text(
                        floor,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.text2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  CustomPaint(
                    size: const Size(128, 100),
                    painter: FloorPlanPainter(
                      tour: tour,
                      floor: node.floor,
                      current: node.id,
                      yaw: yaw,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-size plan with 48dp node buttons. Pops with the chosen node id.
class FloorPlanSheet extends StatelessWidget {
  const FloorPlanSheet({
    super.key,
    required this.tour,
    required this.node,
    required this.yaw,
  });

  final Tour tour;
  final TourNode node;
  final ValueNotifier<double> yaw;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.floorN(fmtNum(context, node.floor)),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 128 / 100,
                  child: LayoutBuilder(
                    builder: (context, box) => Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: FloorPlanPainter(
                              tour: tour,
                              floor: node.floor,
                              current: node.id,
                              yaw: yaw,
                            ),
                          ),
                        ),
                        for (final n in tour.onFloor(node.floor))
                          Positioned(
                            left: n.minimapX * box.maxWidth - 24,
                            top: n.minimapY * box.maxHeight - 24,
                            width: 48,
                            height: 48,
                            child: Tooltip(
                              message: n.title(lang),
                              child: Semantics(
                                button: true,
                                selected: n.id == node.id,
                                label: l.goTo(n.title(lang)),
                                excludeSemantics: true,
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () => Navigator.pop(context, n.id),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
