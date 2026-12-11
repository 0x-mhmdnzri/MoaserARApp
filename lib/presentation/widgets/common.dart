import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

/// Design interaction: 72% opacity while pressed (120 ms), 2px focus ring,
/// keyboard/switch-access activation. Use for every custom tappable.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onTap,
    required this.child,
    this.label,
    this.selected,
    this.toggled,
    this.radius = 12,
  });

  final VoidCallback? onTap;
  final Widget child;

  /// Replaces child semantics when set (icon-only buttons).
  final String? label;
  final bool? selected;
  final bool? toggled;
  final double radius;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  bool _focus = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      selected: widget.selected,
      toggled: widget.toggled,
      excludeSemantics: widget.label != null,
      child: FocusableActionDetector(
        enabled: enabled,
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap?.call())},
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: enabled ? (_) => _set(true) : null,
          onTapUp: (_) => _set(false),
          onTapCancel: () => _set(false),
          child: AnimatedOpacity(
            opacity: _down ? 0.72 : 1,
            duration: const Duration(milliseconds: 120),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.radius),
                border: _focus ? Border.all(color: AppColors.text, width: 2) : null,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// 56dp white-on-black main action; grey when disabled.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 56,
    this.trailingArrow = false,
    this.enabled,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;

  /// Arrow after the label, pointing the reading direction ("start tour").
  final bool trailingArrow;

  /// Looks disabled but still calls [onPressed] (to explain why, e.g. shake
  /// the field). Defaults to `onPressed != null`.
  final bool? enabled;

  @override
  Widget build(BuildContext context) {
    final on = enabled ?? onPressed != null;
    final fg = on ? AppColors.ground : AppColors.text3;
    return Pressable(
      onTap: onPressed,
      radius: 12,
      child: AnimatedContainer(
        duration: Motion.of(context, 240),
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? AppColors.text : AppColors.surface2,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 20, color: fg), const SizedBox(width: 8)],
            Text(
              label,
              style: TextStyle(color: fg, fontSize: 17, fontWeight: FontWeight.w700),
            ),
            if (trailingArrow) ...[const SizedBox(width: 10), Icon(Icons.arrow_forward, size: 20, color: fg)],
          ],
        ),
      ),
    );
  }
}

/// 48dp round icon button used over panoramas and in headers.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.selected = false,
    this.background = AppColors.scrim,
    this.iconSize = 24,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool selected;
  final Color background;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Pressable(
        onTap: onPressed,
        label: label,
        toggled: selected ? true : null,
        radius: 24,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(shape: BoxShape.circle, color: selected ? AppColors.text : background),
          child: Icon(icon, size: iconSize, color: selected ? AppColors.ground : AppColors.text),
        ),
      ),
    );
  }
}

/// Header row: back arrow (mirrors in RTL) and 22pt title.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, required this.onBack, this.backLabel});
  final String title;
  final VoidCallback onBack;
  final String? backLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RoundIconButton(
          icon: Icons.arrow_back,
          label: backLabel ?? AppLocalizations.of(context).back,
          onPressed: onBack,
          background: Colors.transparent,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          ),
        ),
      ],
    );
  }
}

/// Small grey section heading.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.size = 14});
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: TextStyle(fontSize: size, color: AppColors.text3, fontWeight: FontWeight.w500),
    ),
  );
}

/// Segmented control: a white pill slides under the selected segment
/// (260 ms ease-out) and labels cross-fade between white and black.
class Segmented<T> extends StatelessWidget {
  const Segmented({
    super.key,
    required this.values,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.label,
    this.height = 44,
    this.fontSize = 14,
    this.background = AppColors.surface,
    this.padding = 4,
    this.radius = 12,
    this.segmentWidth,
  });

  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;
  final String? label;
  final double height;
  final double fontSize;
  final Color background;
  final double padding;
  final double radius;

  /// Fixed segment width; null = share the full width.
  final double? segmentWidth;

  @override
  Widget build(BuildContext context) {
    final n = values.length;
    final i = values.indexOf(selected);
    final d = Motion.of(context, 260);
    Widget row(double w) => Stack(
      children: [
        AnimatedPositionedDirectional(
          duration: d,
          curve: Motion.out,
          start: w * i,
          top: 0,
          width: w,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(color: AppColors.text, borderRadius: BorderRadius.circular(radius - 3)),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var k = 0; k < n; k++)
              SizedBox(
                width: w,
                child: Pressable(
                  onTap: () => onChanged(values[k]),
                  selected: k == i,
                  radius: radius - 3,
                  child: SizedBox(
                    height: height,
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: Motion.of(context, 200),
                        style: TextStyle(
                          fontFamily: 'Vazirmatn',
                          fontSize: fontSize,
                          fontWeight: FontWeight.w700,
                          color: k == i ? AppColors.ground : AppColors.text2,
                        ),
                        child: Text(labels[k], maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
    return Semantics(
      label: label,
      container: true,
      child: Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(radius)),
        child: segmentWidth != null ? row(segmentWidth!) : LayoutBuilder(builder: (context, c) => row(c.maxWidth / n)),
      ),
    );
  }
}

/// Settings row with the design's 48×28 switch: the knob springs across
/// (220 ms, small overshoot) and the track fades white when on.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.divider = true,
  });
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      child: Pressable(
        onTap: () => onChanged(!value),
        radius: 14,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: divider
              ? const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.surface2)),
                )
              : null,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 1),
                    Text(subtitle, style: const TextStyle(fontSize: 13, color: AppColors.text3)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ExcludeSemantics(
                child: AnimatedContainer(
                  duration: Motion.of(context, 200),
                  width: 48,
                  height: 28,
                  decoration: BoxDecoration(
                    color: value ? AppColors.text : AppColors.lineStrong,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: AnimatedAlign(
                    duration: Motion.of(context, 220),
                    curve: Motion.pop,
                    alignment: value ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                    child: AnimatedContainer(
                      duration: Motion.of(context, 200),
                      width: 22,
                      height: 22,
                      margin: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: value ? AppColors.ground : AppColors.text,
                      ),
                    ),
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

/// Small rounded tag (#27272A).
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.color = AppColors.text2, this.fontSize = 12, this.radius = 8});
  final String text;
  final Color color;
  final double fontSize;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: radius == 8 ? 8 : 12, vertical: radius == 8 ? 2 : 6),
    decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(radius)),
    child: Text(
      text,
      style: TextStyle(fontSize: fontSize, color: color),
    ),
  );
}

/// Error state with retry, for corrupt tour / missing image / no network.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40, color: AppColors.warn),
            const SizedBox(height: 12),
            Text(l.errorTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.text2, height: 1.8),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              SizedBox(
                width: 200,
                child: PrimaryButton(label: l.retry, onPressed: onRetry, height: 48),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Striped placeholder for unlicensed or missing images.
class StripedPlaceholder extends StatelessWidget {
  const StripedPlaceholder({super.key, this.child, this.radius = 12, this.stripe = 12, this.border = false});
  final Widget? child;
  final double radius;
  final double stripe;
  final bool border;

  @override
  Widget build(BuildContext context) {
    return Container(
      foregroundDecoration: border
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: AppColors.handle),
            )
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: CustomPaint(
          painter: _StripePainter(stripe),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _StripePainter extends CustomPainter {
  const _StripePainter(this.w);
  final double w;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.stripe);
    final p = Paint()
      ..color = AppColors.surface2
      ..strokeWidth = w;
    for (double x = -size.height; x < size.width + size.height; x += w * 2.83) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), p);
    }
  }

  @override
  bool shouldRepaint(_StripePainter old) => old.w != w;
}

/// The design's "i" glyph (stem + dot), drawn in [color].
class InfoGlyph extends StatelessWidget {
  const InfoGlyph({super.key, this.size = 24, this.color = AppColors.ground});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _InfoPainter(color));
}

class _InfoPainter extends CustomPainter {
  const _InfoPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final p = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(12, 11), const Offset(12, 17), p);
    canvas.drawLine(const Offset(12, 7), const Offset(12, 7.01), p);
  }

  @override
  bool shouldRepaint(_InfoPainter old) => old.color != color;
}

/// Plays once when first built, and again whenever [replay] changes:
/// fade in while rising [dy] px and growing from [scale] (design "fadeUp",
/// "popIn", "cardA/B" keyframes). Shows [child] as is under reduced motion.
class Entrance extends StatefulWidget {
  const Entrance({
    super.key,
    required this.child,
    this.delay = 0,
    this.duration = 420,
    this.dy = 12,
    this.dx = 0,
    this.scale = 1,
    this.curve = Motion.out,
    this.replay,
  });

  final Widget child;
  final int delay;
  final int duration;
  final double dy;
  final double dx;
  final double scale;
  final Curve curve;
  final Object? replay;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance> with SingleTickerProviderStateMixin {
  // The delay is part of the controller, so no timer outlives the widget.
  late final _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.delay + widget.duration),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _play();
    }
  }

  @override
  void didUpdateWidget(Entrance old) {
    super.didUpdateWidget(old);
    if (old.replay != widget.replay) _play();
  }

  void _play() {
    if (Motion.reduced(context)) {
      _c.value = 1;
      return;
    }
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final total = widget.delay + widget.duration;
        final p = ((_c.value * total - widget.delay) / widget.duration).clamp(0.0, 1.0);
        final t = widget.curve.transform(p);
        final dir = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
        return Opacity(
          opacity: p,
          alwaysIncludeSemantics: true, // screen readers get content before it fades in
          child: Transform.translate(
            offset: Offset(widget.dx * dir * (1 - t), widget.dy * (1 - t)),
            child: widget.scale == 1
                ? child
                : Transform.scale(scale: widget.scale + (1 - widget.scale) * t, child: child),
          ),
        );
      },
    );
  }
}

/// Shakes sideways (±[amount] px, 400 ms) each time [count] grows: the
/// design's error feedback on the phone field and code boxes.
class Shake extends StatefulWidget {
  const Shake({super.key, required this.count, required this.child, this.amount = 8});
  final int count;
  final double amount;
  final Widget child;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));

  @override
  void didUpdateWidget(Shake old) {
    super.didUpdateWidget(old);
    if (widget.count > old.count && !Motion.reduced(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) {
      // Two full swings that fade out: 0 → −a → a → −a → a → 0.
      final v = _c.isAnimating ? math.sin(_c.value * math.pi * 4) * widget.amount * (1 - _c.value * 0.3) : 0.0;
      return Transform.translate(offset: Offset(v, 0), child: child);
    },
  );
}

/// Small rotating arc (design "spin"): busy state inside buttons and rows.
class Spinner extends StatefulWidget {
  const Spinner({super.key, this.size = 16, this.color = AppColors.text3, this.stroke = 2.5, this.label});
  final double size;
  final Color color;
  final double stroke;
  final String? label;

  @override
  State<Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<Spinner> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A busy indicator must still read as busy with reduced motion: it then
    // rotates slowly instead of stopping.
    _c.duration = Duration(milliseconds: Motion.reduced(context) ? 2400 : 800);
    _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    child: RotationTransition(
      turns: _c,
      child: CustomPaint(size: Size.square(widget.size), painter: _ArcPainter(widget.color, widget.stroke)),
    ),
  );
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter(this.color, this.stroke);
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(size.width * 0.125);
    canvas.drawArc(
      r,
      -math.pi / 2,
      math.pi * 1.5,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke * size.width / 24
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.color != color || old.stroke != stroke;
}

OverlayEntry? _toast;

/// True while a toast is on screen (the viewer hides its credit line then).
final toastShowing = ValueNotifier<bool>(false);

/// The design's white toast pill: rises in near the bottom, stays 1.9 s,
/// replaces any toast already showing, and is read out by screen readers.
void showToast(BuildContext context, String text, {double bottom = 28}) {
  _toast?.remove();
  final overlay = Overlay.of(context);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => PositionedDirectional(
      start: 24,
      end: 24,
      bottom: bottom + MediaQuery.paddingOf(context).bottom,
      child: IgnorePointer(
        child: Center(
          child: Entrance(
            duration: 260,
            dy: 10,
            child: Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(color: AppColors.text, borderRadius: BorderRadius.circular(12)),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.ground,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  _toast = entry;
  overlay.insert(entry);
  toastShowing.value = true;
  Future<void>.delayed(const Duration(milliseconds: 1900), () {
    if (_toast == entry) {
      _toast = null;
      toastShowing.value = false;
    }
    if (entry.mounted) entry.remove();
  });
}

/// Short tick on a deliberate move (walking to a node, saving), when the
/// "haptic" setting is on.
void tapHaptic(bool enabled) {
  if (enabled) HapticFeedback.selectionClick();
}

/// Dashed rounded outline (design `border: 1px dashed`), painted over [child].
class DashedBorder extends StatelessWidget {
  const DashedBorder({super.key, required this.child, this.radius = 12, this.color = AppColors.lineStrong});
  final Widget child;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(foregroundPainter: _DashPainter(radius, color), child: child);
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.radius, this.color);
  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(0.5), Radius.circular(radius)));
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 7) {
        canvas.drawPath(m.extractPath(d, d + 4), p);
      }
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.radius != radius || old.color != color;
}
