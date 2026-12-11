import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../domain/tour.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../widgets/common.dart';
import 'artwork_sheet.dart';
import 'minimap.dart';
import 'node_view.dart';

class ViewerPage extends ConsumerWidget {
  const ViewerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.ground,
      body: ref
          .watch(tourProvider)
          .when(
            loading: () => const Center(child: Spinner(size: 28, color: AppColors.text2)),
            error: (_, _) => ErrorView(message: l.errorTour, onRetry: () => ref.invalidate(tourProvider)),
            data: (tour) => _Viewer(tour: tour),
          ),
    );
  }
}

class _Viewer extends ConsumerStatefulWidget {
  const _Viewer({required this.tour});
  final Tour tour;

  @override
  ConsumerState<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends ConsumerState<_Viewer> {
  final _yaw = ValueNotifier<double>(0);
  // One key per node: during the cross-fade the old and new views coexist.
  var _view = GlobalKey<NodeViewState>();
  String? _viewNode;

  bool _moving = false; // turquoise progress bar while walking
  int _moves = 0;
  Timer? _moveTimer;
  bool _chrome = true; // false = immersive (controls hidden)
  late bool _coach = !ref.read(settingsStoreProvider).coachSeen;
  double _zoom = 1;
  Artwork? _art;
  bool _artFull = false;

  @override
  void dispose() {
    _moveTimer?.cancel();
    _yaw.dispose();
    super.dispose();
  }

  /// The renderer may report yaw while widgets build; listeners rebuild, so defer.
  void _setYaw(double y) {
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _yaw.value = y;
      });
    } else {
      _yaw.value = y;
    }
  }

  void _hideCoach() {
    if (!_coach) return;
    _coach = false;
    ref.read(settingsStoreProvider).setCoachSeen();
  }

  void _go(String id) {
    tapHaptic(ref.read(settingsProvider).haptic);
    _moveTimer?.cancel();
    setState(() {
      _hideCoach();
      _moving = !Motion.reduced(context);
      _moves++;
      _zoom = 1;
      _art = null;
    });
    _moveTimer = Timer(const Duration(milliseconds: 640), () => mounted ? setState(() => _moving = false) : null);
    ref.read(currentNodeProvider.notifier).go(id);
  }

  void _toMap() => context.canPop() ? context.pop() : context.go('/map');

  void _zoomStep(int dir) {
    final v = _view.currentState;
    if (v == null) return;
    final z = v.zoomStep(dir);
    setState(() => _zoom = z);
    final s = z == z.roundToDouble() ? fmtNum(context, z.round()) : fmtNum(context, z);
    showToast(context, AppLocalizations.of(context).zoomToast(s));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final tour = widget.tour;
    final node = tour.node(ref.watch(currentNodeProvider) ?? tour.startNodeId);
    final settings = ref.watch(settingsProvider);
    final isPano = node.panoramaType == PanoramaType.equirectangular;
    final credit = licenseForUri(ref.watch(manifestProvider).value ?? const {}, node.panoramaUri);
    if (_viewNode != node.id) {
      _viewNode = node.id;
      _view = GlobalKey<NodeViewState>();
    }
    final onFloor = tour.onFloor(node.floor).toList();
    final index = onFloor.indexWhere((n) => n.id == node.id) + 1;

    // Wi-Fi-only: a remote panorama that is not cached yet is blocked off Wi-Fi.
    String? blocked;
    if (settings.wifiOnly && isRemote(node.panoramaUri)) {
      final cached = ref.watch(offlineAvailableProvider(node.panoramaUri)).value ?? true;
      final wifi = ref.watch(onWifiProvider).value ?? true;
      if (!cached && !wifi) blocked = l.errorNeedsWifi;
    }

    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final sheetOpen = _art != null;
    final showCoach = _coach && _chrome && !sheetOpen && node.hotspots.isNotEmpty && blocked == null;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Walking: the old view zooms in and fades (260 ms), then the new one
        // settles from 1.08× (380 ms).
        AnimatedSwitcher(
          duration: Motion.of(context, 640),
          reverseDuration: Motion.of(context, 260),
          transitionBuilder: (child, anim) {
            final incoming = child.key == ValueKey(node.id);
            if (incoming) {
              final a = CurvedAnimation(
                parent: anim,
                curve: const Interval(0.4, 1, curve: Motion.out),
              );
              return FadeTransition(
                opacity: a,
                child: ScaleTransition(scale: Tween(begin: 1.08, end: 1.0).animate(a), child: child),
              );
            }
            final a = CurvedAnimation(parent: anim, curve: Motion.leave);
            return FadeTransition(
              opacity: a,
              child: ScaleTransition(scale: Tween(begin: 1.3, end: 1.0).animate(a), child: child),
            );
          },
          child: KeyedSubtree(
            key: ValueKey(node.id),
            child: NodeView(
              key: _view,
              node: node,
              gyro: settings.gyro && isPano,
              blocked: blocked,
              onArtwork: (a) => setState(() {
                _hideCoach();
                _art = a;
                _artFull = false;
              }),
              onYaw: _setYaw,
            ),
          ),
        ),
        if (_moving)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 3,
            child: Semantics(
              label: l.movingToNext,
              child: _ProgressBar(key: ValueKey(_moves)),
            ),
          ),
        // Everything below fades out together in immersive mode.
        IgnorePointer(
          ignoring: !_chrome,
          child: AnimatedOpacity(
            duration: Motion.of(context, 220),
            opacity: _chrome ? 1 : 0,
            child: AnimatedSlide(
              duration: Motion.of(context, 260),
              curve: Motion.out,
              offset: Offset(0, _chrome ? 0 : 8 / size.height),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (blocked == null)
                    Positioned(
                      left: 0,
                      right: 0,
                      top: size.height * 0.64 - 100,
                      height: 200,
                      child: GroundNav(
                        key: ValueKey(node.id),
                        hotspots: node.hotspots,
                        yaw: _yaw,
                        onTap: (hs) => _go(hs.targetNodeId),
                      ),
                    ),
                  if (showCoach)
                    Positioned(
                      top: size.height * 0.417,
                      left: 60,
                      right: 60,
                      child: Entrance(
                        delay: 700,
                        child: _Coach(text: l.coachArrow, ok: l.gotIt, onOk: () => setState(_hideCoach)),
                      ),
                    ),
                  _topBar(l, lang, node, index, onFloor.length, isPano, pad),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: pad.bottom + 68,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isPano) ...[
                              RoundIconButton(
                                icon: Icons.screen_rotation_alt,
                                label: l.gyro,
                                selected: settings.gyro,
                                onPressed: () {
                                  final on = !settings.gyro;
                                  ref.read(settingsProvider.notifier).update((s) => s.copyWith(gyro: on));
                                  showToast(context, on ? l.gyroOnToast : l.gyroOffToast);
                                },
                              ),
                              const SizedBox(height: 10),
                            ],
                            Container(
                              width: 48,
                              decoration: BoxDecoration(
                                color: AppColors.scrim,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Column(
                                children: [
                                  _ZoomButton(
                                    icon: Icons.add,
                                    label: l.zoomIn,
                                    enabled: _zoom < NodeViewState.maxZoom,
                                    onTap: () => _zoomStep(1),
                                  ),
                                  _ZoomButton(
                                    icon: Icons.remove,
                                    label: l.zoomOut,
                                    enabled: _zoom > NodeViewState.minZoom,
                                    onTap: () => _zoomStep(-1),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            RoundIconButton(
                              icon: Icons.fullscreen,
                              label: l.fullscreen,
                              onPressed: () => setState(() => _chrome = false),
                            ),
                          ],
                        ),
                        Minimap(tour: tour, node: node, yaw: _yaw, onTap: _toMap),
                      ],
                    ),
                  ),
                  if (credit != null && !sheetOpen)
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: pad.bottom + 28,
                      child: ValueListenableBuilder<bool>(
                        valueListenable: toastShowing,
                        builder: (context, toast, child) =>
                            AnimatedOpacity(duration: Motion.of(context, 160), opacity: toast ? 0 : 1, child: child),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(color: AppColors.scrim, borderRadius: BorderRadius.circular(12)),
                            child: Text(
                              l.attribution(credit.author, credit.license),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, color: AppColors.body),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (!_chrome)
          PositionedDirectional(
            top: pad.top + 8,
            end: 16,
            child: Entrance(
              delay: 200,
              duration: 300,
              child: Pressable(
                onTap: () => setState(() => _chrome = true),
                radius: 22,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: AppColors.scrim, borderRadius: BorderRadius.circular(22)),
                  child: Text(l.showControls, style: const TextStyle(fontSize: 13)),
                ),
              ),
            ),
          ),
        // Artwork sheet: scrim + peek/full sheet.
        IgnorePointer(
          ignoring: !sheetOpen,
          child: AnimatedOpacity(
            duration: Motion.of(context, 280),
            opacity: sheetOpen ? 1 : 0,
            child: Semantics(
              button: true,
              label: l.closeArtwork,
              child: GestureDetector(
                onTap: () => setState(() => _art = null),
                child: const ColoredBox(color: Color(0x80000000)),
              ),
            ),
          ),
        ),
        AnimatedPositioned(
          duration: Motion.of(context, 380),
          curve: Motion.sheet,
          left: 0,
          right: 0,
          height: ArtworkPeek.height + pad.bottom,
          bottom: !sheetOpen
              ? -(ArtworkPeek.height + pad.bottom)
              : _artFull
              ? 0
              : -(ArtworkPeek.height - ArtworkPeek.peek),
          child: _art == null
              ? const SizedBox.shrink()
              : ArtworkPeek(
                  node: node,
                  artwork: _art!,
                  full: _artFull,
                  onToggle: () => setState(() => _artFull = !_artFull),
                  onClose: () => setState(() => _art = null),
                ),
        ),
      ],
    );
  }

  Widget _topBar(AppLocalizations l, String lang, TourNode node, int index, int total, bool isPano, EdgeInsets pad) {
    return Positioned(
      top: pad.top + 8,
      left: 16,
      right: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RoundIconButton(icon: Icons.arrow_back, label: l.backToMap, onPressed: _toMap),
              const SizedBox(width: 10),
              Expanded(
                child: Pressable(
                  onTap: () => context.push('/explore'),
                  label: '${node.title(lang)}، ${l.searchPlaces}',
                  radius: 26,
                  child: Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(color: AppColors.scrim, borderRadius: BorderRadius.circular(26)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Entrance(
                          key: ValueKey(node.id),
                          duration: 320,
                          dy: 10,
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              node.title(lang),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.3),
                            ),
                          ),
                        ),
                        Text(
                          l.nodeSubtitle(
                            l.floorN(fmtNum(context, node.floor)),
                            fmtNum(context, index),
                            fmtNum(context, total),
                            node.capturedAt.isEmpty ? l.dateTodo : node.capturedAt,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: AppColors.text2, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _Compass(
                yaw: _yaw,
                label: l.compass,
                onTap: () {
                  _view.currentState?.faceNorth();
                  showToast(context, l.facingNorth);
                },
              ),
            ],
          ),
          if (!isPano) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: AppColors.scrim, borderRadius: BorderRadius.circular(12)),
              child: Text(
                l.badgeFlat,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.warn),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 3 px turquoise bar that fills across the top while walking (640 ms).
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({super.key});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Motion.of(context, 640),
    builder: (context, v, _) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: v,
        child: const ColoredBox(color: AppColors.here),
      ),
    ),
  );
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({required this.icon, required this.label, required this.enabled, required this.onTap});
  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: enabled ? onTap : null,
    label: label,
    radius: 24,
    child: SizedBox(
      width: 48,
      height: 48,
      child: AnimatedOpacity(
        duration: Motion.of(context, 160),
        opacity: enabled ? 1 : 0.4,
        child: Icon(icon, size: 24),
      ),
    ),
  );
}

/// One-time white hint card above the arrows.
class _Coach extends StatelessWidget {
  const _Coach({required this.text, required this.ok, required this.onOk});
  final String text;
  final String ok;
  final VoidCallback onOk;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 10, 10),
    decoration: BoxDecoration(color: AppColors.text, borderRadius: BorderRadius.circular(14)),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.ground),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Pressable(
          onTap: onOk,
          radius: 8,
          child: Container(
            constraints: const BoxConstraints(minHeight: 32, minWidth: 48),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: AppColors.ground, borderRadius: BorderRadius.circular(8)),
            child: Text(ok, style: const TextStyle(fontSize: 12)),
          ),
        ),
      ],
    ),
  );
}

/// North needle; turns with the view. Tap = face north.
class _Compass extends StatelessWidget {
  const _Compass({required this.yaw, required this.label, required this.onTap});
  final ValueNotifier<double> yaw;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      label: label,
      radius: 24,
      child: Container(
        width: 48,
        height: 48,
        decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.scrim),
        child: ValueListenableBuilder<double>(
          valueListenable: yaw,
          builder: (_, y, _) => Transform.rotate(
            angle: -y * math.pi / 180,
            child: const CustomPaint(painter: _NeedlePainter()),
          ),
        ),
      ),
    );
  }
}

class _NeedlePainter extends CustomPainter {
  const _NeedlePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2 - 15, size.height / 2 - 15);
    canvas.drawPath(
      Path()
        ..moveTo(15, 3)
        ..lineTo(19, 15)
        ..lineTo(11, 15)
        ..close(),
      Paint()..color = AppColors.north,
    );
    canvas.drawPath(
      Path()
        ..moveTo(15, 27)
        ..lineTo(19, 15)
        ..lineTo(11, 15)
        ..close(),
      Paint()..color = AppColors.text,
    );
  }

  @override
  bool shouldRepaint(_NeedlePainter old) => false;
}
