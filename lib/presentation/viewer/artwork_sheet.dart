import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/tour_repository.dart';
import '../../domain/tour.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../widgets/common.dart';

Future<void> showArtworkSheet(BuildContext context, TourNode node, Artwork artwork) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      builder: (context, scroll) => ArtworkSheet(node: node, artwork: artwork, scroll: scroll),
    ),
  );
}

class ArtworkSheet extends ConsumerStatefulWidget {
  const ArtworkSheet({super.key, required this.node, required this.artwork, this.scroll});
  final TourNode node;
  final Artwork artwork;
  final ScrollController? scroll;

  @override
  ConsumerState<ArtworkSheet> createState() => _ArtworkSheetState();
}

class _ArtworkSheetState extends ConsumerState<ArtworkSheet> {
  String? _descLang;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final appLang = Localizations.localeOf(context).languageCode;
    final lang = _descLang ?? appLang;
    final a = widget.artwork;
    final license = ref.watch(manifestProvider).value?[a.licenseId];
    final showImage = license != null && license.displayable && a.imageUri.isNotEmpty;

    return Semantics(
      label: l.artworkDetails,
      container: true,
      child: ListView(
        controller: widget.scroll,
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
        children: [
          SizedBox(
            height: 196,
            child: showImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image(
                      image: imageFor(a.imageUri),
                      fit: BoxFit.contain,
                      semanticLabel: a.title,
                      errorBuilder: (_, _, _) => StripedPlaceholder(child: Text(l.errorImage)),
                    ),
                  )
                : StripedPlaceholder(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        l.imagePending,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14, height: 1.7, color: AppColors.text2),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.title, style: const TextStyle(fontSize: 22, height: 1.5, fontWeight: FontWeight.w800)),
                    Text(a.artist, style: const TextStyle(fontSize: 15, color: AppColors.text2)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Semantics(
                label: l.descLang,
                child: SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: 'fa', label: Text('فا')),
                    ButtonSegment(value: 'en', label: Text('EN')),
                  ],
                  selected: {lang},
                  onSelectionChanged: (s) => setState(() => _descLang = s.first),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Tag(l.yearLabel(a.year)),
              _Tag('${l.floorN(fmtNum(context, widget.node.floor))} · ${widget.node.title(appLang)}'),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            a.description(lang),
            textDirection: lang == 'en' ? TextDirection.ltr : TextDirection.rtl,
            style: const TextStyle(fontSize: 15, height: 1.9, color: AppColors.body),
          ),
          const SizedBox(height: 18),
          _LicenseNote(
            text: license != null && license.displayable
                ? l.licenseLine(license.license, license.attributionText)
                : l.licensePending,
            pending: license == null || !license.displayable,
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(10)),
        child: Text(text, style: const TextStyle(fontSize: 13, color: AppColors.text2)),
      );
}

class _LicenseNote extends StatelessWidget {
  const _LicenseNote({required this.text, required this.pending});
  final String text;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final c = pending ? AppColors.warn : AppColors.accent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.1),
        border: Border.all(color: c.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(pending ? Icons.hourglass_top : Icons.verified_outlined, size: 18, color: c),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13, height: 1.7, color: AppColors.text2))),
        ],
      ),
    );
  }
}
