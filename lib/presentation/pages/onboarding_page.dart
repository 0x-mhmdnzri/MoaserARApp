import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../widgets/common.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _pages = PageController();
  int _step = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _finish() {
    ref.read(settingsProvider.notifier).update((s) => s.copyWith(onboarded: true));
    context.go('/tour');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l.onboardingStep(fmtNum(context, _step + 1), fmtNum(context, 2)),
                    style: const TextStyle(fontSize: 14, color: AppColors.text3),
                  ),
                  Pressable(
                    onTap: _finish,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                      child: Center(child: Text(l.skip, style: const TextStyle(fontSize: 15))),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (i) => setState(() => _step = i),
                  children: [
                    _Step(
                      art: const CustomPaint(size: Size(342, 240), painter: _LookAroundPainter()),
                      title: l.ob1Title,
                      body: l.ob1Body,
                      footer: Row(
                        children: [
                          _Hint(l.ob1Drag, l.ob1DragSub),
                          const SizedBox(width: 12),
                          _Hint(l.ob1Pinch, l.ob1PinchSub),
                          const SizedBox(width: 12),
                          _Hint(l.ob1Gyro, l.ob1GyroSub),
                        ],
                      ),
                    ),
                    _Step(
                      art: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _ArtIcon(Icons.arrow_upward, l.ob2Arrow, filled: false),
                          const SizedBox(width: 40),
                          _ArtIcon(null, l.ob2Dot, filled: true),
                        ],
                      ),
                      title: l.ob2Title,
                      body: l.ob2Body,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 2; i++)
                      AnimatedContainer(
                        duration: Duration(milliseconds: reduce ? 0 : 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _step ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _step ? AppColors.text : AppColors.lineStrong,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: _step == 0 ? l.next : l.ob2Enter,
                onPressed: _step == 0
                    ? () => _pages.nextPage(
                        duration: Duration(milliseconds: reduce ? 1 : 300),
                        curve: Curves.easeOut,
                      )
                    : _finish,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.art, required this.title, required this.body, this.footer});
  final Widget art;
  final String title;
  final String body;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Container(
              height: 240,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.line),
              ),
              child: Center(child: FittedBox(child: art)),
            ),
          ),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(title, style: const TextStyle(fontSize: 26, height: 1.5, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 12),
          Text(body, style: const TextStyle(fontSize: 16, height: 1.9, color: AppColors.text2)),
          if (footer != null) ...[const SizedBox(height: 24), footer!],
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.title, this.sub);
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            Text(sub, style: const TextStyle(fontSize: 13, color: AppColors.text2, height: 1.7)),
          ],
        ),
      ),
    );
  }
}

class _ArtIcon extends StatelessWidget {
  const _ArtIcon(this.icon, this.label, {required this.filled});
  final IconData? icon;
  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? AppColors.text : AppColors.scrim,
            border: filled ? null : Border.all(color: AppColors.text, width: 2),
            boxShadow: filled ? [BoxShadow(color: AppColors.text.withValues(alpha: 0.15), spreadRadius: 10)] : null,
          ),
          child: icon == null ? const Center(child: InfoGlyph(size: 26)) : Icon(icon, color: AppColors.text, size: 28),
        ),
        const SizedBox(height: 10),
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.text2)),
      ],
    );
  }
}

/// Dashed orbit with side arrows and a hand in the middle (design SVG).
class _LookAroundPainter extends CustomPainter {
  const _LookAroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const c = Offset(171, 120);
    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppColors.lineStrong;
    final oval = Path()..addOval(Rect.fromCenter(center: c, width: 260, height: 92));
    for (final m in oval.computeMetrics()) {
      for (double d = 0; d < m.length; d += 14) {
        canvas.drawPath(m.extractPath(d, d + 6), dash);
      }
    }
    final fill = Paint()..color = AppColors.text;
    canvas.drawPath(
      Path()
        ..moveTo(60, 120)
        ..relativeLineTo(-14, -10)
        ..relativeLineTo(0, 20)
        ..close()
        ..moveTo(282, 120)
        ..relativeLineTo(14, -10)
        ..relativeLineTo(0, 20)
        ..close(),
      fill,
    );
    canvas.drawCircle(c, 30, Paint()..color = AppColors.surface2);
    canvas.drawCircle(
      c,
      30,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.text,
    );
    const icon = Icons.touch_app;
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(fontSize: 30, fontFamily: icon.fontFamily, package: icon.fontPackage, color: AppColors.text),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_LookAroundPainter old) => false;
}
