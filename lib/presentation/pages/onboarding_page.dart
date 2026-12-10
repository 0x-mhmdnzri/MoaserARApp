import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';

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
    // Router redirect sends signed-in users straight to the tour.
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l.onboardingStep(fmtNum(context, _step + 1)),
                      style: const TextStyle(fontSize: 14, color: AppColors.text3)),
                  TextButton(
                    style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                    onPressed: _finish,
                    child: Text(l.skip, style: const TextStyle(fontSize: 15)),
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
                      art: const _GestureArt(),
                      title: l.ob1Title,
                      body: l.ob1Body,
                      footer: Row(
                        children: [
                          _Chip(l.ob1Drag, l.ob1DragSub),
                          const SizedBox(width: 12),
                          _Chip(l.ob1Pinch, l.ob1PinchSub),
                          const SizedBox(width: 12),
                          _Chip(l.ob1Gyro, l.ob1GyroSub),
                        ],
                      ),
                    ),
                    _Step(
                      art: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _ArtIcon(Icons.arrow_upward, l.ob2Arrow, filled: false),
                          const SizedBox(width: 40),
                          _ArtIcon(Icons.info_outline, l.ob2Dot, filled: true),
                        ],
                      ),
                      title: l.ob2Title,
                      body: l.ob2Body,
                    ),
                  ],
                ),
              ),
              ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 2; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _step ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _step ? AppColors.accent : AppColors.lineStrong,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _step == 0
                    ? () => _pages.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut)
                    : _finish,
                child: Text(_step == 0 ? l.next : l.ob2Enter),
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
          Container(
            height: 240,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.line),
            ),
            child: Center(child: art),
          ),
          const SizedBox(height: 24),
          Text(title, style: const TextStyle(fontSize: 26, height: 1.5, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Text(body, style: const TextStyle(fontSize: 16, height: 1.9, color: AppColors.text2)),
          if (footer != null) ...[const SizedBox(height: 24), footer!],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.title, this.sub);
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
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
  final IconData icon;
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
            border: filled ? null : Border.all(color: AppColors.accent, width: 2),
          ),
          child: Icon(icon, color: filled ? AppColors.ground : AppColors.accent, size: 28),
        ),
        const SizedBox(height: 10),
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.text2)),
      ],
    );
  }
}

class _GestureArt extends StatelessWidget {
  const _GestureArt();

  @override
  Widget build(BuildContext context) {
    return const Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.threesixty, size: 160, color: AppColors.lineStrong),
        CircleAvatar(
          radius: 30,
          backgroundColor: AppColors.surface2,
          child: Icon(Icons.touch_app, color: AppColors.text, size: 30),
        ),
      ],
    );
  }
}
