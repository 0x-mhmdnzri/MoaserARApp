import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../domain/tour.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../viewer/artwork_sheet.dart';
import '../widgets/common.dart';

class ExplorePage extends ConsumerStatefulWidget {
  const ExplorePage({super.key});

  @override
  ConsumerState<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends ConsumerState<ExplorePage> {
  String _query = '';
  int? _floor;

  void _back() => context.canPop() ? context.pop() : context.go('/map');

  void _open(TourNode n) {
    ref.read(currentNodeProvider.notifier).go(n.id);
    context.go('/tour');
  }

  bool _match(String s) => s.toLowerCase().contains(_query.trim().toLowerCase());

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final tour = ref.watch(tourProvider).value;
    final online = ref.watch(onlineProvider).value ?? true;
    if (tour == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final current = tour.node(ref.watch(currentNodeProvider) ?? tour.startNodeId);
    final floor = _floor ?? current.floor;
    final searching = _query.trim().isNotEmpty;
    final nodes = searching
        ? tour.nodes.where((n) => _match(n.titleFa) || _match(n.titleEn)).toList()
        : tour.onFloor(floor).toList();
    final artworks = tour.artworks
        .where((e) => searching ? _match(e.$2.title) || _match(e.$2.artist) : e.$1.floor == floor)
        .toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            PageHeader(title: l.exploreTitle, onBack: _back),
            const SizedBox(height: 16),
            Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 20, color: AppColors.text3),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      label: l.search,
                      child: TextField(
                        onChanged: (v) => setState(() => _query = v),
                        textInputAction: TextInputAction.search,
                        style: const TextStyle(fontSize: 15),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          isCollapsed: true,
                          hintText: l.searchHint,
                          hintStyle: const TextStyle(color: AppColors.muted),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (!searching) ...[
              const SizedBox(height: 16),
              Segmented<int>(
                label: l.floorSelect,
                values: tour.floors,
                labels: [for (final f in tour.floors) l.floorN(fmtNum(context, f))],
                selected: floor,
                onChanged: (f) => setState(() => _floor = f),
              ),
            ],
            if (!online) ...[
              const SizedBox(height: 16),
              Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.lineStrong),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.wifi_off, size: 20, color: AppColors.text),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l.offline,
                          style: const TextStyle(fontSize: 13, height: 1.6, color: AppColors.text2),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            SectionTitle(searching ? l.exploreTitle : l.placesOf(l.floorN(fmtNum(context, floor)))),
            const SizedBox(height: 10),
            if (nodes.isEmpty && artworks.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  l.noResults,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.text3),
                ),
              ),
            for (final n in nodes) _NodeTile(node: n, lang: lang, onTap: () => _open(n)),
            if (artworks.isNotEmpty) ...[
              const SizedBox(height: 10),
              SectionTitle(l.artworks),
              const SizedBox(height: 10),
              for (final (node, a) in artworks)
                _Tile(
                  leading: const SizedBox.square(dimension: 56, child: StripedPlaceholder(stripe: 8)),
                  title: a.title,
                  subtitle: Text(
                    '${a.artist} · ${a.licenseId.isEmpty ? l.licenseWaiting : a.licenseId}',
                    style: const TextStyle(fontSize: 13, color: AppColors.text3),
                  ),
                  onTap: () => showArtworkSheet(context, node, a),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NodeTile extends ConsumerWidget {
  const _NodeTile({required this.node, required this.lang, required this.onTap});
  final TourNode node;
  final String lang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final saved = ref.watch(offlineAvailableProvider(node.panoramaUri)).value ?? false;
    final pano = node.panoramaType == PanoramaType.equirectangular;
    return Opacity(
      opacity: saved ? 1 : 0.6,
      child: _Tile(
        leading: Container(
          width: 72,
          height: 56,
          decoration: BoxDecoration(
            color: pano ? AppColors.thumbPano : AppColors.thumbFlat,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        title: node.title(lang),
        subtitle: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            Tag(pano ? l.badge360 : l.badgeFlat, color: pano ? AppColors.here : AppColors.warn),
            Tag(saved ? l.statusSaved : l.statusNeedsNet),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.leading, required this.title, required this.subtitle, required this.onTap});
  final Widget leading;
  final String title;
  final Widget subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Pressable(
      onTap: onTap,
      radius: 14,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            ExcludeSemantics(child: leading),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  subtitle,
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
