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
      backgroundColor: AppColors.viewerBg,
      body: ref
          .watch(tourProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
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
  // One key per node: during the crossfade the old and new views coexist.
  var _view = GlobalKey<NodeViewState>();
  String? _viewNode;

  @override
  void dispose() {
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

  void _go(String id) => ref.read(currentNodeProvider.notifier).go(id);
  void _toMap() => context.canPop() ? context.pop() : context.go('/map');

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final tour = widget.tour;
    final node = tour.node(ref.watch(currentNodeProvider) ?? tour.startNodeId);
    final settings = ref.watch(settingsProvider);
    final isPano = node.panoramaType == PanoramaType.equirectangular;
    final credit = licenseForUri(ref.watch(manifestProvider).value ?? const {}, node.panoramaUri);
    if (_viewNode != node.id) {
      _viewNode = node.id;
      _view = GlobalKey<NodeViewState>();
    }

    // Wi-Fi-only: a remote panorama that is not cached yet is blocked off Wi-Fi.
    String? blocked;
    if (settings.wifiOnly && isRemote(node.panoramaUri)) {
      final cached = ref.watch(offlineAvailableProvider(node.panoramaUri)).value ?? true;
      final wifi = ref.watch(onWifiProvider).value ?? true;
      if (!cached && !wifi) blocked = l.errorNeedsWifi;
    }

    final h = MediaQuery.sizeOf(context).height;
    final pad = MediaQuery.paddingOf(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedSwitcher(
          duration: Duration(milliseconds: reduce ? 0 : 450),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: ScaleTransition(scale: Tween(begin: 1.08, end: 1.0).animate(anim), child: child),
          ),
          child: KeyedSubtree(
            key: ValueKey(node.id),
            child: NodeView(
              key: _view,
              node: node,
              gyro: settings.gyro && isPano,
              blocked: blocked,
              onArtwork: (a) => showArtworkSheet(context, node, a),
              onYaw: _setYaw,
            ),
          ),
        ),
        if (blocked == null)
          Positioned(
            left: 0,
            right: 0,
            top: h * 0.64 - 100,
            height: 200,
            child: GroundNav(hotspots: node.hotspots, yaw: _yaw, onTap: (hs) => _go(hs.targetNodeId)),
          ),
        // Top bar.
        Positioned(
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
                      radius: 26,
                      child: Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        decoration: BoxDecoration(color: AppColors.scrim, borderRadius: BorderRadius.circular(26)),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              node.title(lang),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.3),
                            ),
                            Text(
                              l.nodeSubtitle(
                                l.floorN(fmtNum(context, node.floor)),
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
                  _Compass(yaw: _yaw, label: l.compass, onTap: () => _view.currentState?.faceNorth()),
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
        ),
        // Bottom controls.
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
                      onPressed: () => ref.read(settingsProvider.notifier).update((s) => s.copyWith(gyro: !s.gyro)),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Container(
                    width: 48,
                    decoration: BoxDecoration(color: AppColors.scrim, borderRadius: BorderRadius.circular(24)),
                    child: Column(
                      children: [
                        RoundIconButton(
                          icon: Icons.add,
                          label: l.zoomIn,
                          background: Colors.transparent,
                          onPressed: () => _view.currentState?.zoomBy(1.25),
                        ),
                        RoundIconButton(
                          icon: Icons.remove,
                          label: l.zoomOut,
                          background: Colors.transparent,
                          onPressed: () => _view.currentState?.zoomBy(0.8),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Minimap(tour: tour, node: node, yaw: _yaw, onTap: _toMap),
            ],
          ),
        ),
        // Image credit.
        if (credit != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: pad.bottom + 28,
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
      ],
    );
  }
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
