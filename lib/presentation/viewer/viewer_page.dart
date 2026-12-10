import 'package:flutter/material.dart';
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
      body: ref.watch(tourProvider).when(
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

  void _go(String id) => ref.read(currentNodeProvider.notifier).go(id);

  Future<void> _openPlan(TourNode node) async {
    final id = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (_) => FloorPlanSheet(tour: widget.tour, node: node, yaw: _yaw),
    );
    if (id != null) _go(id);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final tour = widget.tour;
    final node = tour.node(ref.watch(currentNodeProvider) ?? tour.startNodeId);
    final settings = ref.watch(settingsProvider);
    final isPano = node.panoramaType == PanoramaType.equirectangular;
    final floorNodes = tour.onFloor(node.floor).toList();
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

    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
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
              onHotspot: (h) => _go(h.targetNodeId),
              onArtwork: (a) => showArtworkSheet(context, node, a),
              onYaw: (y) => _yaw.value = y,
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    RoundIconButton(icon: Icons.search, label: l.searchLabel, onPressed: () => context.push('/explore')),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        decoration: BoxDecoration(color: AppColors.scrim, borderRadius: BorderRadius.circular(24)),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(node.title(lang),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.3)),
                            Text(
                              '${l.floorN(fmtNum(context, node.floor))} · '
                              '${l.nodeOfTotal(fmtNum(context, floorNodes.indexOf(node) + 1), fmtNum(context, floorNodes.length))}',
                              style: const TextStyle(fontSize: 12, color: AppColors.text2, height: 1.3),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    RoundIconButton(icon: Icons.settings_outlined, label: l.settings, onPressed: () => context.push('/settings')),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.scrim, borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    isPano ? l.badge360 : l.badgeFlat,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isPano ? AppColors.accent : AppColors.warn,
                    ),
                  ),
                ),
                const Spacer(),
                Row(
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
                            onPressed: () => ref
                                .read(settingsProvider.notifier)
                                .update((s) => s.copyWith(gyro: !s.gyro)),
                          ),
                          const SizedBox(height: 10),
                        ],
                        DecoratedBox(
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
                    Minimap(tour: tour, node: node, yaw: _yaw, onTap: () => _openPlan(node)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
