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
            loading: () => const Center(child: Spinner(size: 28, color: AppColors.text2)),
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

class _MapState extends ConsumerState<_Map> with SingleTickerProviderStateMixin {
  late String _sel;
  int _picks = 0; // replays the card text animation
  int _floorPicks = 0; // replays the route + points animation
  late final _route = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void initState() {
    super.initState();
    _sel = ref.read(currentNodeProvider) ?? widget.tour.startNodeId;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_route.value == 0 && !_route.isAnimating) _drawRoute();
  }

  @override
  void dispose() {
    _route.dispose();
    super.dispose();
  }

  void _drawRoute() {
    if (Motion.reduced(context)) {
      _route.value = 1;
      return;
    }
    _route.value = 0;
    Future<void>.delayed(const Duration(milliseconds: 200), () => mounted ? _route.forward(from: 0) : null);
  }

  void _pickFloor(int f) {
    final cur = ref.read(currentNodeProvider);
    final onFloor = widget.tour.onFloor(f);
    setState(() {
      _sel = onFloor.any((n) => n.id == cur) ? cur! : onFloor.first.id;
      _floorPicks++;
    });
    _drawRoute();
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
    final last = ref.watch(currentNodeProvider);
    final points = tour.onFloor(floor).toList();
    final floors = tour.floors.reversed.toList();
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
            label: l.mapA11y(l.floorN(fmtNum(context, floor)), fmtNum(context, points.length)),
            container: true,
            child: LayoutBuilder(
              builder: (context, box) {
                final size = Size(box.maxWidth, box.maxHeight);
                final room = FloorPlanPainter.roomOf(size, large: true);
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _route,
                        builder: (context, _) => CustomPaint(
                          painter: FloorPlanPainter(
                            tour: tour,
                            floor: floor,
                            current: _sel,
                            large: true,
                            routeT: Motion.out.transform(_route.value),
                          ),
                        ),
                      ),
                    ),
                    for (var i = 0; i < points.length; i++)
                      Positioned(
                        left: planPoint(points[i], room).dx - 22,
                        top: planPoint(points[i], room).dy - 22,
                        width: 44,
                        height: 44,
                        child: Entrance(
                          key: ValueKey('${points[i].id}$_floorPicks'),
                          delay: 500 + i * 70,
                          duration: 320,
                          dy: 0,
                          scale: 0.3,
                          curve: Motion.pop,
                          child: _Point(
                            selected: points[i].id == _sel,
                            here: points[i].id == last,
                            hereLabel: l.lastPlace,
                            label: points[i].title(lang),
                            onTap: () => setState(() {
                              _sel = points[i].id;
                              _picks++;
                            }),
                          ),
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
                        Flexible(
                          child: Text(
                            l.mapSearch,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 15, color: AppColors.text3),
                          ),
                        ),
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
            decoration: BoxDecoration(color: AppColors.rail, borderRadius: BorderRadius.circular(12)),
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
        // Floor rail, top floor first; a white block slides to the selection.
        PositionedDirectional(
          top: top + 92,
          end: 12,
          child: Semantics(
            label: l.floor,
            container: true,
            child: Container(
              width: 48,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: AppColors.rail, borderRadius: BorderRadius.circular(14)),
              child: Stack(
                children: [
                  AnimatedPositioned(
                    duration: Motion.of(context, 280),
                    curve: Motion.out,
                    top: 48.0 * floors.indexOf(floor),
                    left: 0,
                    right: 0,
                    height: 48,
                    child: const ColoredBox(color: AppColors.text),
                  ),
                  Column(
                    children: [
                      for (final f in floors)
                        Pressable(
                          onTap: () => _pickFloor(f),
                          label: l.floorN(fmtNum(context, f)),
                          selected: f == floor,
                          radius: 0,
                          child: SizedBox(
                            height: 48,
                            width: 48,
                            child: Center(
                              child: AnimatedDefaultTextStyle(
                                duration: Motion.of(context, 200),
                                style: TextStyle(
                                  fontFamily: 'Vazirmatn',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: f == floor ? AppColors.ground : AppColors.text2,
                                ),
                                child: Text(fmtNum(context, f)),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        // Selected point card: rises once, then its text swaps per pick.
        Positioned(
          left: 12,
          right: 12,
          bottom: 28 + MediaQuery.paddingOf(context).bottom,
          child: _Rise(
            child: _PointCard(node: sel, replay: '$_picks/$_floorPicks', resume: sel.id == last, onEnter: _enter),
          ),
        ),
      ],
    );
  }
}

/// Slides its child up from below the screen edge once (460 ms, +300 ms).
class _Rise extends StatefulWidget {
  const _Rise({required this.child});
  final Widget child;

  @override
  State<_Rise> createState() => _RiseState();
}

class _RiseState extends State<_Rise> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 460));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.value > 0 || _c.isAnimating) return;
    if (Motion.reduced(context)) {
      _c.value = 1;
    } else {
      Future<void>.delayed(const Duration(milliseconds: 300), () => mounted ? _c.forward() : null);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SlideTransition(
    position: Tween(
      begin: const Offset(0, 1.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _c, curve: Motion.sheet)),
    child: widget.child,
  );
}

class _Point extends StatefulWidget {
  const _Point({
    required this.selected,
    required this.here,
    required this.hereLabel,
    required this.label,
    required this.onTap,
  });
  final bool selected;
  final bool here;
  final String hereLabel;
  final String label;
  final VoidCallback onTap;

  @override
  State<_Point> createState() => _PointState();
}

class _PointState extends State<_Point> with SingleTickerProviderStateMixin {
  late final _ring = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.selected) _pulse();
  }

  @override
  void didUpdateWidget(_Point old) {
    super.didUpdateWidget(old);
    if (widget.selected && !old.selected) _pulse();
  }

  Future<void> _pulse() async {
    if (Motion.reduced(context) || _ring.isAnimating) return;
    for (var i = 0; i < 2 && mounted && widget.selected; i++) {
      await _ring.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sel = widget.selected;
    return Pressable(
      onTap: widget.onTap,
      label: widget.here ? '${widget.label}، ${widget.hereLabel}' : widget.label,
      selected: sel,
      radius: 22,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          AnimatedBuilder(
            animation: _ring,
            builder: (context, _) => _ring.isAnimating
                ? Opacity(
                    opacity: 0.7 * (1 - _ring.value),
                    child: Transform.scale(
                      scale: 1 + 1.6 * Curves.easeOut.transform(_ring.value),
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.here, width: 2),
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          AnimatedScale(
            duration: Motion.of(context, 220),
            curve: Motion.pop,
            scale: sel ? 1.4 : 1,
            child: AnimatedContainer(
              duration: Motion.of(context, 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: sel ? AppColors.here : AppColors.text,
                border: Border.all(color: AppColors.ground, width: 3),
                boxShadow: [BoxShadow(color: sel ? AppColors.here : AppColors.route, spreadRadius: 2)],
              ),
            ),
          ),
          if (widget.here)
            Positioned(
              top: -18,
              child: ExcludeSemantics(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                  decoration: BoxDecoration(color: AppColors.here, borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    widget.hereLabel,
                    maxLines: 1,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.ground),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PointCard extends StatelessWidget {
  const _PointCard({required this.node, required this.replay, required this.resume, required this.onEnter});
  final TourNode node;
  final Object replay;
  final bool resume;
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
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 104,
                  height: 76,
                  child: AnimatedSwitcher(
                    duration: Motion.of(context, 240),
                    child: Image(
                      key: ValueKey(node.id),
                      image: ResizeImage(imageFor(node.panoramaUri), width: 416),
                      fit: BoxFit.cover,
                      width: 104,
                      height: 76,
                      semanticLabel: l.preview,
                      errorBuilder: (_, _, _) => Container(
                        color: pano ? AppColors.thumbPano : AppColors.thumbFlat,
                        alignment: Alignment.center,
                        child: Text(l.preview, style: const TextStyle(fontSize: 12, color: AppColors.text2)),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Entrance(
                  replay: replay,
                  duration: 280,
                  dy: 10,
                  child: Semantics(
                    liveRegion: true,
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
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: resume ? l.resumeHere : (pano ? l.enterTour : l.enterFlat),
            icon: Icons.language,
            height: 52,
            onPressed: onEnter,
          ),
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
    final p = Paint()..color = AppColors.stripe;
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
