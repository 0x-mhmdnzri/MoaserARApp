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
      final s = ref.read(settingsProvider);
      final authed = ref.read(authProvider) != null;
      context.go(!s.onboarded ? '/onboarding' : (authed ? '/tour' : '/login'));
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 48, 32, 32),
          child: Column(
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
                    Text(
                      l.appTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 26, height: 1.5, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l.appTitleShort,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontSize: 14, letterSpacing: 1.7, color: AppColors.text3),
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
                  children: [
                    Text(l.splashLoading, style: const TextStyle(fontSize: 13, color: AppColors.text3)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: tour.hasValue ? 1 : null,
                    minHeight: 6,
                    backgroundColor: AppColors.surface2,
                    semanticsLabel: l.splashLoading,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: tour.hasValue ? start : null, child: Text(l.splashStart)),
              ],
              const SizedBox(height: 16),
              Text(l.splashDemoNote, style: const TextStyle(fontSize: 12, color: AppColors.text3)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Museum facade + panorama ring, drawn from the design's SVG logo.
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
    for (final x in [22.0, 70.0]) {
      final r = Rect.fromLTWH(x, 12, 20, 40);
      canvas.drawRect(r, Paint()..color = AppColors.surface2);
      canvas.drawRect(r, stroke);
      final accent = Paint()
        ..color = AppColors.accent
        ..strokeWidth = 2;
      canvas.drawLine(Offset(x + 4, 20), Offset(x + 16, 20), accent);
      canvas.drawLine(Offset(x + 4, 28), Offset(x + 16, 28), accent);
    }
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = AppColors.accent;
    canvas.drawCircle(const Offset(56, 74), 16, ring);
    canvas.drawOval(Rect.fromCenter(center: const Offset(56, 74), width: 12, height: 32), ring..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_LogoPainter old) => false;
}
