import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/tour_repository.dart';
import '../../domain/tour.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../widgets/common.dart';

/// Artwork details over a dimmed tour, with a floating close button (design).
Future<void> showArtworkSheet(BuildContext context, TourNode node, Artwork artwork) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: false,
    barrierColor: AppColors.barrier,
    backgroundColor: Colors.transparent,
    builder: (context) {
      final mq = MediaQuery.of(context);
      final height = math.min(mq.size.height * 680 / 844, mq.size.height - mq.padding.top - 64);
      return SizedBox(
        height: mq.size.height,
        child: Column(
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.pop(context),
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(start: 16, top: mq.padding.top + 8),
                    child: RoundIconButton(
                      icon: Icons.close,
                      label: AppLocalizations.of(context).close,
                      background: AppColors.scrimStrong,
                      iconSize: 20,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: height,
              child: ArtworkSheet(node: node, artwork: artwork),
            ),
          ],
        ),
      );
    },
  );
}

class ArtworkSheet extends ConsumerStatefulWidget {
  const ArtworkSheet({super.key, required this.node, required this.artwork});
  final TourNode node;
  final Artwork artwork;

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
    final approved = license != null && license.displayable;
    final showImage = approved && a.imageUri.isNotEmpty;

    return Semantics(
      label: l.artworkDetails,
      container: true,
      scopesRoute: true,
      explicitChildNodes: true,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: ListView(
          padding: EdgeInsets.fromLTRB(24, 12, 24, 28 + MediaQuery.paddingOf(context).bottom),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppColors.handle, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 196,
              child: showImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image(
                        image: imageFor(a.imageUri),
                        fit: BoxFit.contain,
                        semanticLabel: a.title,
                        errorBuilder: (_, _, _) => StripedPlaceholder(border: true, child: Text(l.errorImage)),
                      ),
                    )
                  : StripedPlaceholder(
                      border: true,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.lock_outline, size: 28, color: AppColors.text3),
                            const SizedBox(height: 8),
                            Text(
                              l.imagePending,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 14, height: 1.7, color: AppColors.text2),
                            ),
                          ],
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
                      Semantics(
                        header: true,
                        child: Text(
                          a.title,
                          style: const TextStyle(fontSize: 22, height: 1.5, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(a.artist, style: const TextStyle(fontSize: 15, color: AppColors.text2)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Segmented<String>(
                  label: l.descLang,
                  values: const ['fa', 'en'],
                  labels: const ['فا', 'EN'],
                  selected: lang,
                  onChanged: (v) => setState(() => _descLang = v),
                  height: 40,
                  padding: 3,
                  background: AppColors.ground,
                  expand: false,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Tag(l.yearLabel(a.year), fontSize: 13, radius: 10),
                Tag(
                  '${l.floorN(fmtNum(context, widget.node.floor))} · ${widget.node.title(appLang)}',
                  fontSize: 13,
                  radius: 10,
                ),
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
              text: approved ? l.licenseLine(license.license, license.attributionText) : l.licensePending,
              pending: !approved,
            ),
          ],
        ),
      ),
    );
  }
}

class _LicenseNote extends StatelessWidget {
  const _LicenseNote({required this.text, required this.pending});
  final String text;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final c = pending ? AppColors.warn : AppColors.here;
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
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Icon(pending ? Icons.error_outline : Icons.verified_outlined, size: 20, color: c),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, height: 1.7, color: pending ? AppColors.warnText : AppColors.text2),
            ),
          ),
        ],
      ),
    );
  }
}
