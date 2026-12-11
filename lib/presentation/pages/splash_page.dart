import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../widgets/common.dart';

/// Splash: the logo draws itself, the title rises in, a short "preparing"
/// bar fills while the tour loads, then the start button replaces it.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> with TickerProviderStateMixin {
  late final _draw = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  // shortcut: the bar shows a fixed 1.1 s fill, not real load progress (the
  // bundled tour loads in well under that); wire to download progress when
  // the tour is fetched remotely.
  late final _bar = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  bool _barDone = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_draw.isAnimating || _draw.isCompleted) return;
    if (Motion.reduced(context)) {
      _draw.value = 1;
      _barDone = true;
      return;
    }
    _draw.forward();
    Future<void>.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _bar.forward().whenComplete(() => mounted ? setState(() => _barDone = true) : null);
    });
  }

  @override
  void dispose() {
    _draw.dispose();
    _bar.dispose();
    super.dispose();
  }

  void _start() {
    if (ref.read(authProvider) == null) return context.go('/login');
    context.go(ref.read(settingsProvider).onboarded ? '/map' : '/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final tour = ref.watch(tourProvider);
    final ready = tour.hasValue && _barDone;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 420,
            child: ExcludeSemantics(
              child: Entrance(
                duration: 900,
                dy: 16,
                child: Opacity(opacity: 0.5, child: CustomPaint(painter: _GridPainter())),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 48, 32, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Semantics(
                          label: l.logoLabel,
                          image: true,
                          child: AnimatedBuilder(
                            animation: _draw,
                            builder: (context, _) => CustomPaint(
                              size: const Size.square(112),
                              painter: _LogoPainter(Motion.out.transform(_draw.value)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Entrance(
                          delay: 250,
                          duration: 600,
                          dy: 16,
                          child: Column(
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  l.appTitle,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 28, height: 1.5, fontWeight: FontWeight.w800),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                l.appTitleShort,
                                textDirection: TextDirection.ltr,
                                style: const TextStyle(
                                  fontSize: 13,
                                  letterSpacing: 2.08,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.text3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        Entrance(
                          delay: 400,
                          duration: 600,
                          dy: 16,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 290),
                            child: Text(
                              l.splashTagline,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 15, height: 1.9, color: AppColors.text2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 150),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (tour.hasError)
                          ErrorView(message: l.errorTour, onRetry: () => ref.invalidate(tourProvider))
                        else if (!ready)
                          Entrance(
                            delay: 500,
                            duration: 400,
                            child: Semantics(
                              liveRegion: true,
                              label: l.splashLoading,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      const Spinner(),
                                      const SizedBox(width: 8),
                                      Text(
                                        l.splashLoading,
                                        style: const TextStyle(fontSize: 13, color: AppColors.text3),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(2),
                                    child: SizedBox(
                                      height: 4,
                                      child: AnimatedBuilder(
                                        animation: _bar,
                                        builder: (context, _) => LinearProgressIndicator(
                                          value: _bar.value,
                                          minHeight: 4,
                                          color: AppColors.text,
                                          backgroundColor: AppColors.surface2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else ...[
                          Entrance(
                            child: PrimaryButton(label: l.splashStart, onPressed: _start, trailingArrow: true),
                          ),
                          const SizedBox(height: 14),
                          Entrance(
                            delay: 80,
                            child: Text(
                              l.splashDemoNote,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12, color: AppColors.muted),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Faint architectural grid behind the logo.
class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFF1F1F23)
      ..strokeWidth = 1;
    for (double y = 60; y < size.height; y += 60) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
    final step = size.width / 6;
    for (double x = step; x < size.width - 1; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}

/// Museum facade with two towers, drawn as one white outline that traces
/// itself ([t] 0..1), then the photo sphere rises into the door.
class _LogoPainter extends CustomPainter {
  const _LogoPainter(this.t);
  final double t;

  static final Path _outline = Path()
    ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(8, 40, 96, 64), const Radius.circular(4)))
    ..addRect(const Rect.fromLTWH(22, 12, 20, 40))
    ..addRect(const Rect.fromLTWH(70, 12, 20, 40))
    ..moveTo(26, 20)
    ..lineTo(38, 20)
    ..moveTo(26, 28)
    ..lineTo(38, 28)
    ..moveTo(74, 20)
    ..lineTo(86, 20)
    ..moveTo(74, 28)
    ..lineTo(86, 28);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 112);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round
      ..color = AppColors.text;
    // Same effect as the design's stroke-dasharray 320 per sub-path.
    final drawn = Path();
    for (final PathMetric m in _outline.computeMetrics()) {
      drawn.addPath(m.extractPath(0, 320 * t), Offset.zero);
    }
    canvas.drawPath(drawn, stroke);

    // Sphere: 500 ms after start, 500 ms long → 0.55..1.0 of the 900 ms draw.
    final s = ((t - 0.55) / 0.45).clamp(0.0, 1.0);
    if (s == 0) return;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = AppColors.text.withValues(alpha: s);
    canvas.save();
    canvas.translate(0, 16 * (1 - s));
    canvas.drawCircle(const Offset(56, 74), 16, ring..strokeWidth = 3);
    canvas.drawOval(Rect.fromCenter(center: const Offset(56, 74), width: 12, height: 32), ring..strokeWidth = 2);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.t != t;
}
