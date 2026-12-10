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

  void _back() => context.canPop() ? context.pop() : context.go('/tour');

  void _open(TourNode n) {
    ref.read(currentNodeProvider.notifier).go(n.id);
    _back();
  }

  bool _match(String s) => s.toLowerCase().contains(_query.toLowerCase());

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
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            PageHeader(title: l.exploreTitle, onBack: _back),
            const SizedBox(height: 16),
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: AppColors.text3),
                labelText: l.search,
                hintText: l.searchHint,
                floatingLabelBehavior: FloatingLabelBehavior.never,
              ),
            ),
            const SizedBox(height: 16),
            if (!searching)
              Semantics(
                label: l.floorSelect,
                child: SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: [
                    for (final f in tour.floors) ButtonSegment(value: f, label: Text(l.floorN(fmtNum(context, f)))),
                  ],
                  selected: {floor},
                  onSelectionChanged: (s) => setState(() => _floor = s.first),
                ),
              ),
            if (!online) ...[
              const SizedBox(height: 16),
              Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.infoBg,
                    border: Border.all(color: AppColors.infoBorder),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.cloud_off, size: 18, color: AppColors.accent),
                      const SizedBox(width: 10),
                      Expanded(child: Text(l.offline, style: const TextStyle(fontSize: 13, height: 1.6))),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            _SectionTitle(searching ? l.exploreTitle : l.placesOf(l.floorN(fmtNum(context, floor)))),
            if (nodes.isEmpty && artworks.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(l.noResults, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.text3)),
              ),
            for (final n in nodes) _NodeTile(node: n, lang: lang, onTap: () => _open(n)),
            if (artworks.isNotEmpty) ...[
              const SizedBox(height: 12),
              _SectionTitle(l.artworks),
              for (final (node, a) in artworks)
                _Tile(
                  leading: const SizedBox.square(dimension: 56, child: StripedPlaceholder(radius: 12)),
                  title: a.title,
                  subtitle: Text('${a.artist} · ${a.licenseId.isEmpty ? l.licenseWaiting : a.licenseId}',
                      style: const TextStyle(fontSize: 13, color: AppColors.text3)),
                  onTap: () => showArtworkSheet(context, node, a),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Semantics(
          header: true,
          child: Text(text, style: const TextStyle(fontSize: 14, color: AppColors.text3, fontWeight: FontWeight.w500)),
        ),
      );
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
    Widget chip(String t, Color c) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(8)),
          child: Text(t, style: TextStyle(fontSize: 11, color: c)),
        );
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
          children: [
            chip(pano ? l.badge360 : l.badgeFlat, pano ? AppColors.accent : AppColors.warn),
            chip(saved ? l.statusSaved : l.statusNeedsNet, AppColors.text2),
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
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(10),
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
        ),
      );
}
