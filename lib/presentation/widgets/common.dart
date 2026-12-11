import 'package:flutter/material.dart';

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
  const PrimaryButton({super.key, required this.label, required this.onPressed, this.icon, this.height = 56});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final on = onPressed != null;
    final fg = on ? AppColors.ground : AppColors.muted;
    return Pressable(
      onTap: onPressed,
      radius: 12,
      child: Container(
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

/// Segmented pill: selected segment white with black text.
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
    this.expand = true,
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
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final items = [
      for (var i = 0; i < values.length; i++)
        Pressable(
          onTap: () => onChanged(values[i]),
          selected: values[i] == selected,
          radius: radius - 1,
          child: Container(
            height: height,
            constraints: const BoxConstraints(minWidth: 48),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: values[i] == selected ? AppColors.text : Colors.transparent,
              borderRadius: BorderRadius.circular(radius - 1),
            ),
            child: Text(
              labels[i],
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                color: values[i] == selected ? AppColors.ground : AppColors.text2,
              ),
            ),
          ),
        ),
    ];
    return Semantics(
      label: label,
      container: true,
      child: Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(radius + 2)),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) SizedBox(width: expand ? 6 : 0),
              expand ? Expanded(child: items[i]) : items[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// Settings row with the design's 48×28 switch (white track when on).
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      child: Pressable(
        onTap: () => onChanged(!value),
        radius: 14,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(subtitle, style: const TextStyle(fontSize: 13, height: 1.6, color: AppColors.text3)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ExcludeSemantics(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 48,
                    height: 28,
                    padding: const EdgeInsets.all(3),
                    alignment: value ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                    decoration: BoxDecoration(
                      color: value ? AppColors.text : AppColors.lineStrong,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: value ? AppColors.ground : AppColors.text,
                      ),
                    ),
                  ),
                ),
              ],
            ),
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
