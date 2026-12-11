import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../viewer/node_view.dart' show GroundArrowPainter;
import '../widgets/common.dart';

/// Two hands-on steps instead of slides: drag a practice panorama, then tap
/// a practice arrow and "walk". Each step confirms success with a turquoise
/// pill; the main button turns white once the visitor has tried it.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  int _step = 0;
  int _dir = 1;
  double _offset = -260;
  double _moved = 0;
  bool _animatePan = false;
  int _walks = 0;

  static const _sceneW = 1200.0;
  bool get _lookDone => _moved > 160;

  void _finish() {
    ref.read(settingsProvider.notifier).update((s) => s.copyWith(onboarded: true));
    context.go('/tour');
  }

  void _pan(double dx, double viewW, {bool animate = false}) {
    setState(() {
      _offset = (_offset + dx).clamp(-(_sceneW - viewW), 0);
      _moved += dx.abs();
      _animatePan = animate;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final first = _step == 0;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 48,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (first)
                      Text(
                        l.onboardingStep(fmtNum(context, 1), fmtNum(context, 2)),
                        style: const TextStyle(fontSize: 14, color: AppColors.text3),
                      )
                    else
                      Pressable(
                        onTap: () => setState(() {
                          _step = 0;
                          _dir = -1;
                        }),
                        child: SizedBox(
                          height: 48,
                          child: Row(
                            children: [
                              const Icon(Icons.arrow_back, size: 20),
                              const SizedBox(width: 6),
                              Text(l.previous, style: const TextStyle(fontSize: 15)),
                            ],
                          ),
                        ),
                      ),
                    Pressable(
                      onTap: _finish,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                        child: Center(
                          child: Text(l.skip, style: const TextStyle(fontSize: 15, color: AppColors.text2)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Entrance(
                    key: ValueKey(_step),
                    duration: 380,
                    dy: 0,
                    dx: 40.0 * _dir,
                    child: first ? _lookStep(l) : _walkStep(l),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _Dot(on: first),
                    const SizedBox(width: 8),
                    _Dot(on: !first),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (first)
                PrimaryButton(
                  label: _lookDone ? l.next : l.nextOrTry,
                  enabled: _lookDone,
                  onPressed: () => setState(() {
                    _step = 1;
                    _dir = 1;
                  }),
                )
              else
                PrimaryButton(label: l.ob2Enter, enabled: _walks > 0, onPressed: _finish),
            ],
          ),
        ),
      ),
    );
  }

  Widget _lookStep(AppLocalizations l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth;
            return Semantics(
              label: l.obPracticeLabel,
              child: GestureDetector(
                onHorizontalDragUpdate: (d) => _pan(d.delta.dx, w),
                child: Container(
                  height: 280,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Stack(
                    children: [
                      AnimatedPositioned(
                        duration: _animatePan ? Motion.of(context, 320) : Duration.zero,
                        curve: Motion.out,
                        left: _offset,
                        top: 0,
                        width: _sceneW,
                        height: 280,
                        child: const CustomPaint(painter: _GalleryWallPainter()),
                      ),
                      Positioned(
                        bottom: 24,
                        left: 0,
                        right: 0,
                        child: IgnorePointer(
                          child: AnimatedOpacity(
                            duration: Motion.of(context, 200),
                            opacity: _moved > 20 ? 0 : 1,
                            child: const Center(child: _SwipeHand()),
                          ),
                        ),
                      ),
                      if (_lookDone) PositionedDirectional(top: 14, start: 14, child: _DonePill(l.obLookDone)),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, c) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _OutlineIcon(
                icon: Icons.chevron_left,
                label: l.lookLeft,
                onTap: () => _pan(120, c.maxWidth, animate: true),
              ),
              const SizedBox(width: 12),
              _OutlineIcon(
                icon: Icons.chevron_right,
                label: l.lookRight,
                onTap: () => _pan(-120, c.maxWidth, animate: true),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text(l.ob1Title, style: const TextStyle(fontSize: 26, height: 1.5, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 10),
        Text(l.ob1Body, style: const TextStyle(fontSize: 16, height: 1.9, color: AppColors.text2)),
      ],
    );
  }

  Widget _walkStep(AppLocalizations l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 280,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.line),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: _Travel(
                  count: _walks,
                  child: const ExcludeSemantics(child: CustomPaint(painter: _CorridorPainter())),
                ),
              ),
              const Positioned(
                bottom: 10,
                left: 0,
                right: 0,
                height: 90,
                child: ExcludeSemantics(child: CustomPaint(painter: _RingPainter())),
              ),
              Positioned(
                bottom: 52,
                left: 0,
                right: 0,
                child: Center(
                  child: Pressable(
                    onTap: () {
                      tapHaptic(ref.read(settingsProvider).haptic);
                      setState(() => _walks++);
                    },
                    label: l.walkForward,
                    radius: 32,
                    child: const SizedBox(width: 64, height: 64, child: Center(child: _NudgeArrow())),
                  ),
                ),
              ),
              if (_walks > 0)
                PositionedDirectional(
                  top: 14,
                  start: 14,
                  child: _DonePill(l.obWalkDone, delay: 500, key: ValueKey(_walks)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text(l.ob2Title, style: const TextStyle(fontSize: 26, height: 1.5, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 10),
        Text(l.ob2Body, style: const TextStyle(fontSize: 16, height: 1.9, color: AppColors.text2)),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.on});
  final bool on;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: Motion.of(context, 240),
    curve: Motion.out,
    width: on ? 24 : 8,
    height: 8,
    decoration: BoxDecoration(
      color: on ? AppColors.text : AppColors.lineStrong,
      borderRadius: BorderRadius.circular(4),
    ),
  );
}

class _OutlineIcon extends StatelessWidget {
  const _OutlineIcon({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    label: label,
    radius: 24,
    child: Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.lineStrong),
      ),
      // Physical directions: the scene does not mirror in RTL.
      child: Directionality(textDirection: TextDirection.ltr, child: Icon(icon, size: 22)),
    ),
  );
}

/// Turquoise "well done" pill that pops in.
class _DonePill extends StatelessWidget {
  const _DonePill(this.text, {super.key, this.delay = 0});
  final String text;
  final int delay;

  @override
  Widget build(BuildContext context) => Entrance(
    delay: delay,
    duration: 260,
    dy: 0,
    scale: 0.7,
    curve: Motion.pop,
    child: Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 12, 6),
        decoration: BoxDecoration(color: AppColors.here, borderRadius: BorderRadius.circular(20)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check, size: 18, color: AppColors.ground),
            const SizedBox(width: 8),
            Text(
              text,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ground),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A hand that swipes side to side twice, hinting "drag".
class _SwipeHand extends StatefulWidget {
  const _SwipeHand();

  @override
  State<_SwipeHand> createState() => _SwipeHandState();
}

class _SwipeHandState extends State<_SwipeHand> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context) || _c.isAnimating) return;
    Future<void>.delayed(const Duration(milliseconds: 400), () async {
      for (var i = 0; i < 2 && mounted; i++) {
        await _c.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, child) {
      if (Motion.reduced(context)) return child!;
      final v = _c.value;
      // 50 → −50 → 50 px; fades in over the first and out over the last 15%.
      final x = 50 * math.cos(v * 2 * math.pi);
      final o = v < 0.15 ? v / 0.15 : (v > 0.85 ? (1 - v) / 0.15 : 1.0);
      return Opacity(
        opacity: _c.isAnimating ? o : 0,
        child: Transform.translate(offset: Offset(x, 0), child: child),
      );
    },
    child: const Icon(
      Icons.touch_app,
      size: 44,
      color: AppColors.text,
      shadows: [Shadow(color: AppColors.ground, blurRadius: 2)],
    ),
  );
}

/// The practice arrow bobs up three times to invite a tap.
class _NudgeArrow extends StatefulWidget {
  const _NudgeArrow();

  @override
  State<_NudgeArrow> createState() => _NudgeArrowState();
}

class _NudgeArrowState extends State<_NudgeArrow> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context) || _c.isAnimating) return;
    () async {
      for (var i = 0; i < 3 && mounted; i++) {
        await _c.forward(from: 0);
      }
    }();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, child) =>
        Transform.translate(offset: Offset(0, -8 * math.sin(_c.value * math.pi)), child: child),
    child: const CustomPaint(size: Size(60, 42), painter: GroundArrowPainter()),
  );
}

/// Walking: the scene zooms and fades out, then settles back in (700 ms),
/// each time [count] grows.
class _Travel extends StatefulWidget {
  const _Travel({required this.count, required this.child});
  final int count;
  final Widget child;

  @override
  State<_Travel> createState() => _TravelState();
}

class _TravelState extends State<_Travel> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  @override
  void didUpdateWidget(_Travel old) {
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
      final v = Curves.easeInOut.transform(_c.value);
      double scale = 1, op = 1;
      if (_c.isAnimating) {
        if (v < 0.45) {
          scale = 1 + 0.35 * v / 0.45;
          op = 1 - v / 0.45;
        } else if (v < 0.55) {
          scale = 1.08;
          op = 0;
        } else {
          final k = (v - 0.55) / 0.45;
          scale = 1.08 - 0.08 * k;
          op = k;
        }
      }
      return Opacity(
        opacity: op,
        child: Transform.scale(scale: scale, child: child),
      );
    },
  );
}

/// Practice wall with framed pictures (design SVG, 1200×280).
class _GalleryWallPainter extends CustomPainter {
  const _GalleryWallPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(const Rect.fromLTWH(0, 0, 1200, 190), Paint()..color = const Color(0xFF3A3A40));
    canvas.drawRect(const Rect.fromLTWH(0, 190, 1200, 90), Paint()..color = const Color(0xFF232327));
    canvas.drawLine(
      const Offset(0, 190),
      const Offset(1200, 190),
      Paint()
        ..color = const Color(0xFF55555C)
        ..strokeWidth = 2,
    );
    const frame = Color(0xFFC9C2B2);
    void art(Rect r, Color inner) {
      canvas.drawRect(r, Paint()..color = frame);
      canvas.drawRect(r.deflate(8), Paint()..color = inner);
    }

    art(const Rect.fromLTWH(60, 60, 110, 80), const Color(0xFF8D8573));
    art(const Rect.fromLTWH(260, 40, 70, 110), const Color(0xFF6E7A84));
    canvas.drawRect(const Rect.fromLTWH(420, 70, 140, 120), Paint()..color = AppColors.surface);
    art(const Rect.fromLTWH(650, 55, 130, 90), const Color(0xFF9A6F5A));
    art(const Rect.fromLTWH(880, 45, 80, 100), const Color(0xFF5E6B5B));
    canvas.drawRect(const Rect.fromLTWH(1040, 70, 120, 120), Paint()..color = AppColors.surface);
  }

  @override
  bool shouldRepaint(_GalleryWallPainter old) => false;
}

/// One-point-perspective corridor (design SVG, 342×280), scaled to fit.
class _CorridorPainter extends CustomPainter {
  const _CorridorPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 342, size.height / 280);
    void poly(List<Offset> p, int c) => canvas.drawPath(Path()..addPolygon(p, true), Paint()..color = Color(c));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 342, 280), Paint()..color = const Color(0xFF2A2A2E));
    poly(const [Offset(0, 0), Offset(342, 0), Offset(236, 110), Offset(106, 110)], 0xFF323237);
    poly(const [Offset(0, 0), Offset(106, 110), Offset(106, 190), Offset(0, 280)], 0xFF47474D);
    poly(const [Offset(342, 0), Offset(236, 110), Offset(236, 190), Offset(342, 280)], 0xFF3E3E44);
    canvas.drawRect(const Rect.fromLTWH(106, 110, 130, 80), Paint()..color = const Color(0xFF5A5A60));
    poly(const [Offset(0, 280), Offset(106, 190), Offset(236, 190), Offset(342, 280)], 0xFF1F1F23);
  }

  @override
  bool shouldRepaint(_CorridorPainter old) => false;
}

class _RingPainter extends CustomPainter {
  const _RingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawOval(
      Rect.fromCenter(center: size.center(Offset.zero), width: 240, height: 60),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0x8CFFFFFF),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => false;
}
