import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/tour_repository.dart';
import '../../domain/tour.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../viewer/minimap.dart';
import '../widgets/common.dart';

/// Overview of all photo points on a floor (the hub screen). Pick a point,
/// then enter the 360° tour there.
class MapPage extends ConsumerWidget {
  const MapPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.mapBg,
      body: ref
          .watch(tourProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => ErrorView(message: l.errorTour, onRetry: () => ref.invalidate(tourProvider)),
            data: (tour) => _Map(tour: tour),
          ),
    );
  }
}

class _Map extends ConsumerStatefulWidget {
  const _Map({required this.tour});
  final Tour tour;

  @override
  ConsumerState<_Map> createState() => _MapState();
}

class _MapState extends ConsumerState<_Map> {
  late String _sel;

  @override
  void initState() {
    super.initState();
    _sel = ref.read(currentNodeProvider) ?? widget.tour.startNodeId;
  }

  void _pickFloor(int f) {
    final cur = ref.read(currentNodeProvider);
    final onFloor = widget.tour.onFloor(f);
    setState(() => _sel = onFloor.any((n) => n.id == cur) ? cur! : onFloor.first.id);
  }

  void _enter() {
    ref.read(currentNodeProvider.notifier).go(_sel);
    context.push('/tour');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(currentNodeProvider, (_, id) {
      if (id != null) setState(() => _sel = id);
    });
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final tour = widget.tour;
    final sel = tour.node(_sel);
    final floor = sel.floor;
    final floorName = l.floorN(fmtNum(context, floor));
    final top = MediaQuery.paddingOf(context).top;

    return Stack(
      children: [
        const Positioned.fill(
          child: ExcludeSemantics(child: CustomPaint(painter: _GridPainter())),
        ),
        // Plan with tappable photo points.
        Positioned(
          top: top + 110,
          left: 0,
          right: 0,
          bottom: 190,
          child: Semantics(
            label: l.mapA11y(floorName),
            container: true,
            child: LayoutBuilder(
              builder: (context, box) {
                final size = Size(box.maxWidth, box.maxHeight);
                final room = FloorPlanPainter.roomOf(size, large: true);
                return Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: FloorPlanPainter(tour: tour, floor: floor, current: _sel, large: true),
                      ),
                    ),
                    for (final n in tour.onFloor(floor))
                      Positioned(
                        left: planPoint(n, room).dx - 22,
                        top: planPoint(n, room).dy - 22,
                        width: 44,
                        height: 44,
                        child: _Point(
                          selected: n.id == _sel,
                          label: n.title(lang),
                          onTap: () => setState(() => _sel = n.id),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
        // Search + account.
        Positioned(
          top: top + 8,
          left: 16,
          right: 16,
          child: Row(
            children: [
              Expanded(
                child: Pressable(
                  onTap: () => context.push('/explore'),
                  radius: 26,
                  child: Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, size: 20, color: AppColors.text3),
                        const SizedBox(width: 10),
                        Text(l.mapSearch, style: const TextStyle(fontSize: 15, color: AppColors.text3)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              RoundIconButton(
                icon: Icons.person_outline,
                label: l.settings,
                background: AppColors.surface2,
                onPressed: () => context.push('/settings'),
              ),
            ],
          ),
        ),
        // Legend.
        PositionedDirectional(
          top: top + 72,
          start: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: AppColors.scrimStrong, borderRadius: BorderRadius.circular(12)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 18,
                  height: 5,
                  decoration: BoxDecoration(color: AppColors.route, borderRadius: BorderRadius.circular(3)),
                ),
                const SizedBox(width: 8),
                Text(l.routeLegend, style: const TextStyle(fontSize: 12, color: AppColors.text2)),
              ],
            ),
          ),
        ),
        // Floor rail, top floor first.
        PositionedDirectional(
          top: top + 92,
          end: 12,
          child: Semantics(
            label: l.floor,
            container: true,
            child: Container(
              width: 48,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: AppColors.scrimStrong, borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  for (final f in tour.floors.reversed)
                    Pressable(
                      onTap: () => _pickFloor(f),
                      label: l.floorN(fmtNum(context, f)),
                      selected: f == floor,
                      radius: 0,
                      child: Container(
                        height: 48,
                        alignment: Alignment.center,
                        color: f == floor ? AppColors.text : Colors.transparent,
                        child: Text(
                          fmtNum(context, f),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: f == floor ? AppColors.ground : AppColors.text2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        // Selected point card.
        Positioned(
          left: 12,
          right: 12,
          bottom: 28 + MediaQuery.paddingOf(context).bottom,
          child: _PointCard(node: sel, onEnter: _enter),
        ),
      ],
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.selected, required this.label, required this.onTap});
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final d = selected ? 22.0 : 16.0;
    final c = selected ? AppColors.here : AppColors.text;
    return Pressable(
      onTap: onTap,
      label: label,
      selected: selected,
      radius: 22,
      child: Center(
        child: Container(
          width: d + 10,
          height: d + 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: c,
            border: Border.all(color: AppColors.ground, width: 3),
            boxShadow: [BoxShadow(color: selected ? AppColors.here : AppColors.route, spreadRadius: 2)],
          ),
        ),
      ),
    );
  }
}

class _PointCard extends StatelessWidget {
  const _PointCard({required this.node, required this.onEnter});
  final TourNode node;
  final VoidCallback onEnter;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final pano = node.panoramaType == PanoramaType.equirectangular;
    final arts = node.artworks.length;
    final meta = [
      l.floorN(fmtNum(context, node.floor)),
      pano ? l.photo360 : l.badgeFlat,
      arts == 0 ? l.noArt : l.artCount(fmtNum(context, arts)),
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 104,
                  height: 76,
                  child: Image(
                    image: imageFor(node.panoramaUri),
                    fit: BoxFit.cover,
                    semanticLabel: l.preview,
                    errorBuilder: (_, _, _) => Container(
                      color: pano ? AppColors.thumbPano : AppColors.thumbFlat,
                      alignment: Alignment.center,
                      child: Text(l.preview, style: const TextStyle(fontSize: 12, color: AppColors.text2)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      node.title(lang),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(meta, style: const TextStyle(fontSize: 13, color: AppColors.text3)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          PrimaryButton(label: pano ? l.enterTour : l.enterFlat, icon: Icons.language, height: 52, onPressed: onEnter),
        ],
      ),
    );
  }
}

/// Faint 80dp grid behind the plan.
class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = AppColors.surface;
    for (double y = 40; y < size.height; y += 80) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
    for (double x = 40; x < size.width; x += 80) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}
