import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/tour_repository.dart';
import '../../domain/tour.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../widgets/common.dart';

/// Full artwork page: a sheet rises over the dimmed tour (460 ms) and its
/// parts follow in a short stagger. "Show in tour" returns to the node.
/// [fromTour]: the tour is underneath, so "show in tour" only closes.
Future<void> showArtworkSheet(BuildContext context, TourNode node, Artwork artwork, {bool fromTour = true}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: false,
    barrierColor: const Color(0x99000000),
    backgroundColor: Colors.transparent,
    sheetAnimationStyle: AnimationStyle(
      duration: Motion.of(context, 460),
      reverseDuration: Motion.of(context, 260),
      curve: Motion.sheet,
    ),
    builder: (context) {
      final mq = MediaQuery.of(context);
      final height = math.min(mq.size.height * 700 / 844, mq.size.height - mq.padding.top - 64);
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
                    child: Entrance(
                      delay: 200,
                      duration: 300,
                      dy: 0,
                      child: RoundIconButton(
                        icon: Icons.close,
                        label: AppLocalizations.of(context).closeToTour,
                        background: AppColors.scrimStrong,
                        iconSize: 20,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: height,
              child: ArtworkSheet(node: node, artwork: artwork, fromTour: fromTour),
            ),
          ],
        ),
      );
    },
  );
}

class ArtworkSheet extends ConsumerStatefulWidget {
  const ArtworkSheet({super.key, required this.node, required this.artwork, this.fromTour = true});
  final TourNode node;
  final Artwork artwork;
  final bool fromTour;

  @override
  ConsumerState<ArtworkSheet> createState() => _ArtworkSheetState();
}

class _ArtworkSheetState extends ConsumerState<ArtworkSheet> {
  String? _descLang;
  bool _big = false;

  void _showInTour() {
    final router = GoRouter.of(context);
    Navigator.pop(context);
    if (widget.fromTour) return;
    ref.read(currentNodeProvider.notifier).go(widget.node.id);
    router.go('/tour');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final appLang = Localizations.localeOf(context).languageCode;
    final lang = _descLang ?? appLang;
    final a = widget.artwork;
    final license = ref.watch(manifestProvider).value?[a.licenseId];
    final approved = license != null && license.displayable;
    final showImage = approved && a.imageUri.isNotEmpty;
    final dir = lang == 'en' ? TextDirection.ltr : TextDirection.rtl;

    return Semantics(
      label: l.artworkDetails,
      container: true,
      scopesRoute: true,
      explicitChildNodes: true,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ListView(
          padding: EdgeInsets.fromLTRB(24, 12, 24, 32 + MediaQuery.paddingOf(context).bottom),
          children: [
            const _Handle(),
            const SizedBox(height: 16),
            Entrance(
              delay: 220,
              child: SizedBox(
                height: 180,
                child: showImage
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image(
                          image: imageFor(a.imageUri),
                          fit: BoxFit.contain,
                          semanticLabel: a.title,
                          errorBuilder: (_, _, _) => StripedPlaceholder(border: true, child: Text(l.errorImage)),
                        ),
                      )
                    : DashedBorder(
                        radius: 14,
                        color: AppColors.handle,
                        child: StripedPlaceholder(
                          radius: 14,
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
              ),
            ),
            const SizedBox(height: 16),
            Entrance(
              delay: 280,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Entrance(
                      replay: lang,
                      duration: 260,
                      dy: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              a.title,
                              textDirection: dir,
                              style: const TextStyle(fontSize: 22, height: 1.5, fontWeight: FontWeight.w800),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            a.artist,
                            textDirection: dir,
                            style: const TextStyle(fontSize: 15, color: AppColors.text2),
                          ),
                        ],
                      ),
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
                    segmentWidth: 48,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Entrance(
              delay: 340,
              child: Wrap(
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
            ),
            const SizedBox(height: 16),
            Entrance(
              replay: lang,
              duration: 260,
              dy: 6,
              child: AnimatedDefaultTextStyle(
                duration: Motion.of(context, 200),
                style: TextStyle(fontFamily: 'Vazirmatn', fontSize: _big ? 18 : 15, height: 1.9, color: AppColors.body),
                child: Text(a.description(lang), textDirection: dir),
              ),
            ),
            const SizedBox(height: 16),
            Entrance(
              delay: 400,
              child: Row(
                children: [
                  SaveButton(artworkId: a.id, radius: 12),
                  const SizedBox(width: 10),
                  _OutlineBox(
                    label: _big ? l.textSmaller : l.textBigger,
                    onTap: () => setState(() => _big = !_big),
                    child: Text(_big ? 'آ−' : 'آ+', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PrimaryButton(label: l.showInTour, onPressed: _showInTour, height: 48),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            LicenseNote(
              text: approved ? l.licenseLine(license.license, license.attributionText) : l.licensePending,
              pending: !approved,
            ),
          ],
        ),
      ),
    );
  }
}

/// In-viewer artwork sheet: peeks 250 dp above the bottom, "read more" or
/// the handle expands it to 600 dp, a downward swipe or the scrim closes it.
class ArtworkPeek extends StatelessWidget {
  const ArtworkPeek({
    super.key,
    required this.node,
    required this.artwork,
    required this.full,
    required this.onToggle,
    required this.onClose,
  });

  final TourNode node;
  final Artwork artwork;
  final bool full;
  final VoidCallback onToggle;
  final VoidCallback onClose;

  static const height = 600.0;
  static const peek = 250.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final a = artwork;
    final lang = Localizations.localeOf(context).languageCode;
    return GestureDetector(
      onVerticalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v > 300) full ? onToggle() : onClose();
        if (v < -300 && !full) onToggle();
      },
      child: Semantics(
        label: l.artworkDetails,
        container: true,
        explicitChildNodes: true,
        child: Container(
          height: height,
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 32),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Pressable(
                  onTap: onToggle,
                  label: full ? l.collapse : l.expand,
                  child: const SizedBox(width: 64, height: 24, child: Center(child: _Handle())),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const ExcludeSemantics(child: SizedBox(width: 64, height: 64, child: StripedPlaceholder(stripe: 8))),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${a.artist} · ${l.yearLabel(a.year)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14, color: AppColors.text2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SaveButton(artworkId: a.id, radius: 24, toastBottom: 28),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(label: full ? l.less : l.readMore, onPressed: onToggle, height: 48),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _OutlineBox(
                      label: l.fullPage,
                      expand: true,
                      onTap: () => showArtworkSheet(context, node, a),
                      child: Text(l.fullPage, style: const TextStyle(fontSize: 15)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  physics: full ? null : const NeverScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        a.description(lang),
                        style: const TextStyle(fontSize: 15, height: 1.9, color: AppColors.body),
                      ),
                      const SizedBox(height: 16),
                      LicenseNote(text: l.licensePendingShort, pending: true, icon: false),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Heart toggle for "my collection": fills red and pops (320 ms, overshoot),
/// confirms with a toast and a haptic tick.
class SaveButton extends ConsumerStatefulWidget {
  const SaveButton({super.key, required this.artworkId, this.radius = 12, this.toastBottom = 104});
  final String artworkId;
  final double radius;
  final double toastBottom;

  @override
  ConsumerState<SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends ConsumerState<SaveButton> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 320));
  static final _pop = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35), weight: 40),
    TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0), weight: 60),
  ]).chain(CurveTween(curve: Motion.pop));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _toggle() {
    final l = AppLocalizations.of(context);
    final now = ref.read(savedProvider.notifier).toggle(widget.artworkId);
    tapHaptic(ref.read(settingsProvider).haptic);
    if (!Motion.reduced(context)) _c.forward(from: 0);
    showToast(context, now ? l.savedAdded : l.savedRemoved, bottom: widget.toastBottom);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final saved = ref.watch(savedProvider).contains(widget.artworkId);
    return Pressable(
      onTap: _toggle,
      label: l.saveToCollection,
      toggled: saved,
      radius: widget.radius,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(color: AppColors.lineStrong),
        ),
        child: ScaleTransition(
          scale: _c.drive(_pop),
          child: Icon(
            saved ? Icons.favorite : Icons.favorite_border,
            size: 22,
            color: saved ? AppColors.danger : AppColors.text,
          ),
        ),
      ),
    );
  }
}

class _OutlineBox extends StatelessWidget {
  const _OutlineBox({required this.label, required this.onTap, required this.child, this.expand = false});
  final String label;
  final VoidCallback onTap;
  final Widget child;
  final bool expand;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    label: label,
    child: Container(
      width: expand ? null : 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lineStrong),
      ),
      child: child,
    ),
  );
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(color: AppColors.handle, borderRadius: BorderRadius.circular(2)),
    ),
  );
}

/// Amber "license pending" (or turquoise "approved") note.
class LicenseNote extends StatelessWidget {
  const LicenseNote({super.key, required this.text, required this.pending, this.icon = true});
  final String text;
  final bool pending;
  final bool icon;

  @override
  Widget build(BuildContext context) {
    final c = pending ? AppColors.warn : AppColors.here;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.1),
        border: Border.all(color: c.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon) ...[
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(pending ? Icons.error_outline : Icons.verified_outlined, size: 20, color: c),
            ),
            const SizedBox(width: 10),
          ],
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
