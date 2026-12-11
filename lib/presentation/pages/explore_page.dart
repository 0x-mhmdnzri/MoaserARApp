import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/tour_repository.dart';
import '../../domain/tour.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../viewer/artwork_sheet.dart';
import '../widgets/common.dart';

/// Search and browse: places of a floor, or (while typing) places and
/// artworks matching the query. Recent searches are one tap away.
class ExplorePage extends ConsumerStatefulWidget {
  const ExplorePage({super.key});

  @override
  ConsumerState<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends ConsumerState<ExplorePage> {
  final _q = TextEditingController();
  int? _floor;
  int _n = 0; // replays the list stagger on floor/query changes
  bool _offlineDismissed = false;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _back() => context.canPop() ? context.pop() : context.go('/map');

  void _remember() => ref.read(recentsProvider.notifier).add(_q.text);

  void _open(TourNode n) {
    _remember();
    ref.read(currentNodeProvider.notifier).go(n.id);
    context.go('/tour');
  }

  void _setQuery(String v) {
    _q.value = TextEditingValue(
      text: v,
      selection: TextSelection.collapsed(offset: v.length),
    );
    setState(() => _n++);
  }

  bool _match(String s, String q) => s.toLowerCase().contains(q.toLowerCase());

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final tour = ref.watch(tourProvider).value;
    final online = ref.watch(onlineProvider).value ?? true;
    final recents = ref.watch(recentsProvider);
    final q = _q.text.trim();
    final searching = q.isNotEmpty;

    final floor = _floor ?? (tour == null ? 1 : tour.node(ref.watch(currentNodeProvider) ?? tour.startNodeId).floor);
    final items = <Widget>[];
    if (tour != null) {
      final nodes = searching
          ? tour.nodes.where((n) => _match(n.titleFa, q) || _match(n.titleEn, q))
          : tour.onFloor(floor);
      for (final n in nodes) {
        items.add(_NodeTile(node: n, lang: lang, online: online, onTap: () => _open(n)));
      }
      if (searching) {
        for (final (node, a) in tour.artworks.where((e) => _match(e.$2.title, q) || _match(e.$2.artist, q))) {
          items.add(
            _Tile(
              thumb: const StripedPlaceholder(radius: 10, stripe: 8),
              title: '${a.title} · ${a.artist}',
              tags: [Tag(l.typeArtwork)],
              onTap: () {
                _remember();
                showArtworkSheet(context, node, a, fromTour: false);
              },
            ),
          );
        }
      }
    }

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              sliver: SliverList.list(
                children: [
                  PageHeader(title: l.exploreTitle, onBack: _back, backLabel: l.backToMap),
                  const SizedBox(height: 14),
                  _SearchField(
                    controller: _q,
                    hint: l.searchHint,
                    label: l.search,
                    clearLabel: l.clearSearch,
                    onChanged: (_) => setState(() => _n++),
                    onSubmitted: (_) => _remember(),
                    onClear: () => _setQuery(''),
                  ),
                  if (!searching) ...[
                    if (recents.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(l.recentSearches, style: const TextStyle(fontSize: 13, color: AppColors.text3)),
                          for (final r in recents)
                            Pressable(
                              onTap: () => _setQuery(r),
                              radius: 18,
                              child: Container(
                                constraints: const BoxConstraints(minHeight: 36),
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: AppColors.lineStrong),
                                ),
                                child: Text(r, style: const TextStyle(fontSize: 13, color: AppColors.text2)),
                              ),
                            ),
                        ],
                      ),
                    ],
                    if (tour != null && tour.floors.length > 1) ...[
                      const SizedBox(height: 14),
                      Segmented<int>(
                        label: l.floorSelect,
                        values: tour.floors,
                        labels: [for (final f in tour.floors) l.floorN(fmtNum(context, f))],
                        selected: floor,
                        onChanged: (f) => setState(() {
                          _floor = f;
                          _n++;
                        }),
                      ),
                    ],
                    if (!online && !_offlineDismissed) ...[
                      const SizedBox(height: 14),
                      _OfflineBanner(
                        text: l.offline,
                        closeLabel: l.dismiss,
                        onClose: () => setState(() => _offlineDismissed = true),
                      ),
                    ],
                  ],
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: SectionTitle(searching ? l.searchResults : l.placesOf(l.floorN(fmtNum(context, floor)))),
                      ),
                      if (tour != null)
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            l.itemCount(fmtNum(context, items.length)),
                            style: const TextStyle(fontSize: 13, color: AppColors.text3),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: tour == null
                  ? SliverList.builder(
                      itemCount: 4,
                      itemBuilder: (_, i) => _Skeleton(delay: i * 120, label: i == 0 ? l.loading : null),
                    )
                  : items.isEmpty && searching
                  ? SliverToBoxAdapter(
                      child: _Empty(query: q, l: l, onClear: () => _setQuery('')),
                    )
                  : SliverList.builder(
                      itemCount: items.length,
                      itemBuilder: (_, i) =>
                          Entrance(key: ValueKey('$_n/$i'), delay: i * 50, duration: 320, dy: 10, child: items[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.hint,
    required this.label,
    required this.clearLabel,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final String hint;
  final String label;
  final String clearLabel;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final has = controller.text.isNotEmpty;
    return AnimatedContainer(
      duration: Motion.of(context, 160),
      height: 52,
      padding: const EdgeInsetsDirectional.only(start: 16, end: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: has ? AppColors.text3 : AppColors.line),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 20, color: AppColors.text3),
          const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              label: label,
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                textInputAction: TextInputAction.search,
                style: const TextStyle(fontSize: 15),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isCollapsed: true,
                  hintText: hint,
                  hintStyle: const TextStyle(color: AppColors.muted),
                ),
              ),
            ),
          ),
          if (has)
            Entrance(
              duration: 160,
              dy: 4,
              child: Pressable(
                onTap: onClear,
                label: clearLabel,
                radius: 22,
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(Icons.close, size: 20, color: AppColors.text2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.text, required this.closeLabel, required this.onClose});
  final String text;
  final String closeLabel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.lineStrong),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, size: 20, color: AppColors.warn),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 13, height: 1.6, color: AppColors.text2)),
          ),
          Pressable(
            onTap: onClose,
            label: closeLabel,
            radius: 20,
            child: const SizedBox(width: 40, height: 40, child: Icon(Icons.close, size: 18, color: AppColors.text3)),
          ),
        ],
      ),
    ),
  );
}

class _NodeTile extends ConsumerWidget {
  const _NodeTile({required this.node, required this.lang, required this.online, required this.onTap});
  final TourNode node;
  final String lang;
  final bool online;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final saved = ref.watch(offlineAvailableProvider(node.panoramaUri)).value ?? false;
    final pano = node.panoramaType == PanoramaType.equirectangular;
    return _Tile(
      thumb: Image(
        image: ResizeImage(imageFor(node.panoramaUri), width: 288),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => ColoredBox(color: pano ? AppColors.thumbPano : AppColors.thumbFlat),
      ),
      title: node.title(lang),
      tags: [
        Tag(pano ? l.badge360 : l.badgeFlat, color: pano ? AppColors.here : AppColors.warn),
        Tag(
          saved ? l.statusSaved : (online ? l.statusOnline : l.statusNeedsNet),
          color: saved ? AppColors.text2 : AppColors.text3,
        ),
      ],
      onTap: onTap,
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.thumb, required this.title, required this.tags, required this.onTap});
  final Widget thumb;
  final String title;
  final List<Widget> tags;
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
            ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(width: 72, height: 56, child: thumb),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, runSpacing: 6, children: tags),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, size: 20, color: AppColors.disabled),
          ],
        ),
      ),
    ),
  );
}

/// Placeholder row that breathes (opacity .45 ↔ .9) while the tour loads.
class _Skeleton extends StatefulWidget {
  const _Skeleton({required this.delay, this.label});
  final int delay;
  final String? label;

  @override
  State<_Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<_Skeleton> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _c.value = 0.5;
    } else if (!_c.isAnimating) {
      Future<void>.delayed(Duration(milliseconds: widget.delay), () => mounted ? _c.repeat(reverse: true) : null);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget bar(double w, double h) => FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: w,
      child: Container(
        height: h,
        decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(h / 2)),
      ),
    );
    return Semantics(
      label: widget.label,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: FadeTransition(
          opacity: Tween(begin: 0.45, end: 0.9).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                Container(
                  width: 72,
                  height: 56,
                  decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(10)),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(children: [bar(0.6, 14), const SizedBox(height: 8), bar(0.35, 12)])),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.query, required this.l, required this.onClear});
  final String query;
  final AppLocalizations l;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Entrance(
    duration: 300,
    child: Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
        child: Column(
          children: [
            const Icon(Icons.search_off, size: 48, color: AppColors.disabled),
            const SizedBox(height: 10),
            Text(
              l.noResultsFor(query),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Text(
              l.noResultsHint,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, height: 1.8, color: AppColors.text3),
            ),
            const SizedBox(height: 16),
            Pressable(
              onTap: onClear,
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.lineStrong),
                ),
                child: Text(l.clearSearch, style: const TextStyle(fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
