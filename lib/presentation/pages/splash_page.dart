import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../widgets/common.dart';

class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final tour = ref.watch(tourProvider);

    void start() {
      if (ref.read(authProvider) == null) return context.go('/login');
      context.go(ref.read(settingsProvider).onboarded ? '/map' : '/onboarding');
    }

    return Scaffold(
      body: Stack(
        children: [
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 420,
            child: ExcludeSemantics(child: CustomPaint(painter: _GridPainter())),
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
                          child: const CustomPaint(size: Size.square(112), painter: _LogoPainter()),
                        ),
                        const SizedBox(height: 28),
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
                            fontSize: 14,
                            letterSpacing: 1.68,
                            fontWeight: FontWeight.w500,
                            color: AppColors.text3,
                          ),
                        ),
                        const SizedBox(height: 28),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 290),
                          child: Text(
                            l.splashTagline,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 15, height: 1.9, color: AppColors.text2),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (tour.hasError)
                    ErrorView(message: l.errorTour, onRetry: () => ref.invalidate(tourProvider))
                  else ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l.splashLoading, style: const TextStyle(fontSize: 13, color: AppColors.text3)),
                        if (tour.hasValue)
                          Text(
                            l.percent(fmtNum(context, 100)),
                            style: const TextStyle(fontSize: 13, color: AppColors.text3),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: tour.hasValue ? 1 : null,
                        minHeight: 6,
                        color: AppColors.text,
                        backgroundColor: AppColors.surface2,
                        semanticsLabel: l.splashProgress,
                      ),
                    ),
                    const SizedBox(height: 16),
                    PrimaryButton(label: l.splashStart, onPressed: tour.hasValue ? start : null),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    l.splashDemoNote,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: AppColors.muted),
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
      ..color = AppColors.line.withValues(alpha: 0.55)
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

/// Museum facade with two towers + photo-sphere ring (design SVG).
class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 112);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppColors.lineStrong;
    final body = RRect.fromRectAndRadius(const Rect.fromLTWH(8, 40, 96, 64), const Radius.circular(4));
    canvas.drawRRect(body, Paint()..color = AppColors.surface);
    canvas.drawRRect(body, stroke);
    final slit = Paint()
      ..color = AppColors.text
      ..strokeWidth = 2;
    for (final x in [22.0, 70.0]) {
      final r = Rect.fromLTWH(x, 12, 20, 40);
      canvas.drawRect(r, Paint()..color = AppColors.surface2);
      canvas.drawRect(r, stroke);
      canvas.drawLine(Offset(x + 4, 20), Offset(x + 16, 20), slit);
      canvas.drawLine(Offset(x + 4, 28), Offset(x + 16, 28), slit);
    }
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = AppColors.text;
    canvas.drawCircle(const Offset(56, 74), 16, ring);
    canvas.drawOval(Rect.fromCenter(center: const Offset(56, 74), width: 12, height: 32), ring..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_LogoPainter old) => false;
}
