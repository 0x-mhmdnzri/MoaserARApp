import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/settings_store.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../widgets/common.dart';

enum _Cache { idle, ask, busy }

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  _Cache _cache = _Cache.idle;

  void _set(AppSettings Function(AppSettings) change, String toast) {
    ref.read(settingsProvider.notifier).update(change);
    showToast(context, toast, bottom: 32);
  }

  Future<void> _clearCache() async {
    final l = AppLocalizations.of(context);
    setState(() => _cache = _Cache.busy);
    await ref.read(repositoryProvider).cache.emptyCache();
    PaintingBinding.instance.imageCache.clear();
    ref
      ..invalidate(offlineAvailableProvider)
      ..invalidate(cacheSizeProvider);
    if (!mounted) return;
    setState(() => _cache = _Cache.idle);
    showToast(context, l.cacheCleared, bottom: 32);
  }

  Future<void> _confirmLogout() async {
    final l = AppLocalizations.of(context);
    final ok = await showModalBottomSheet<bool>(
      context: context,
      barrierColor: const Color(0x8C000000),
      sheetAnimationStyle: AnimationStyle(duration: Motion.of(context, 360), curve: Motion.sheet),
      builder: (context) => Container(
        padding: EdgeInsets.fromLTRB(24, 24, 24, 32 + MediaQuery.paddingOf(context).bottom),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(l.logoutTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 12),
            Text(l.logoutBody, style: const TextStyle(fontSize: 14, height: 1.8, color: AppColors.text2)),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _Outlined(label: l.cancel, height: 52, onTap: () => Navigator.pop(context, false)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Pressable(
                    onTap: () => Navigator.pop(context, true),
                    child: Container(
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(12)),
                      child: Text(
                        l.logoutConfirm,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ground),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (ok == true) ref.read(authProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    final phone = ref.watch(authProvider);
    final size = ref.watch(cacheSizeProvider).value ?? 0;
    const divider = Divider(height: 1, thickness: 1, color: AppColors.surface2);
    final mb = (size / (1 << 20)).toStringAsFixed(size < (10 << 20) ? 1 : 0);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            PageHeader(
              title: l.settingsTitle,
              backLabel: l.backLabel,
              onBack: () => context.canPop() ? context.pop() : context.go('/map'),
            ),
            _Section(l.language, [
              Segmented<String>(
                label: l.appLanguage,
                values: const ['fa', 'en'],
                labels: const ['فارسی', 'English'],
                selected: s.lang,
                height: 48,
                fontSize: 15,
                onChanged: (v) => ref.read(settingsProvider.notifier).update((x) => x.copyWith(lang: v)),
              ),
            ], card: false),
            _Section(l.tourAndData, [
              SwitchRow(
                title: l.gyro,
                subtitle: l.gyroSettingSub,
                value: s.gyro,
                onChanged: (v) => _set((x) => x.copyWith(gyro: v), v ? l.gyroOnShort : l.gyroOffToast),
              ),
              SwitchRow(
                title: l.wifiOnly,
                subtitle: l.wifiOnlySub,
                value: s.wifiOnly,
                onChanged: (v) => _set((x) => x.copyWith(wifiOnly: v), v ? l.wifiOnlyOn : l.wifiOnlyOff),
              ),
              SwitchRow(
                title: l.calmMotion,
                subtitle: l.calmMotionSub,
                value: s.calm,
                onChanged: (v) => _set((x) => x.copyWith(calm: v), v ? l.calmOn : l.calmOff),
              ),
              SwitchRow(
                title: l.haptics,
                subtitle: l.hapticsSub,
                value: s.haptic,
                onChanged: (v) {
                  tapHaptic(v);
                  _set((x) => x.copyWith(haptic: v), v ? l.hapticsOn : l.hapticsOff);
                },
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.offlineCache, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 1),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                _cache == _Cache.busy
                                    ? l.clearing
                                    : size == 0
                                    ? l.cacheEmpty
                                    : l.cacheSize(fmtDigits(context, mb)),
                                style: const TextStyle(fontSize: 13, color: AppColors.text3),
                              ),
                            ),
                          ],
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: Motion.of(context, 200),
                        transitionBuilder: (child, a) => FadeTransition(
                          opacity: a,
                          child: SlideTransition(
                            position: Tween(begin: const Offset(0, 0.2), end: Offset.zero).animate(a),
                            child: child,
                          ),
                        ),
                        child: switch (_cache) {
                          _Cache.idle => _Outlined(
                            key: const ValueKey('idle'),
                            label: l.clear,
                            onTap: size == 0 ? null : () => setState(() => _cache = _Cache.ask),
                          ),
                          _Cache.ask => Row(
                            key: const ValueKey('ask'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _Outlined(
                                label: l.cancel,
                                border: false,
                                onTap: () => setState(() => _cache = _Cache.idle),
                              ),
                              const SizedBox(width: 6),
                              Pressable(
                                onTap: _clearCache,
                                radius: 10,
                                child: Container(
                                  constraints: const BoxConstraints(minHeight: 44),
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.danger,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    l.clearConfirm,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ground,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          _Cache.busy => Spinner(
                            key: const ValueKey('busy'),
                            size: 24,
                            color: AppColors.text,
                            label: l.clearing,
                          ),
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ]),
            _Section(l.accountAbout, [
              _LinkRow(title: l.licenses, onTap: () => context.push('/licenses')),
              divider,
              _LinkRow(
                title: l.showGuide,
                onTap: () => context.push('/onboarding'),
                trailing: Text(l.appVersion, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              ),
              divider,
              _LinkRow(
                title: l.logout,
                color: AppColors.danger,
                trailing: phone == null
                    ? null
                    : Text(
                        fmtDigits(context, maskPhone(phone)),
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(fontSize: 13, color: AppColors.text3),
                      ),
                onTap: _confirmLogout,
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class _Outlined extends StatelessWidget {
  const _Outlined({super.key, required this.label, required this.onTap, this.border = true, this.height = 44});
  final String label;
  final VoidCallback? onTap;
  final bool border;
  final double height;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    radius: 10,
    child: Container(
      constraints: BoxConstraints(minHeight: height),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: border ? Border.all(color: AppColors.lineStrong) : null,
      ),
      child: Text(label, style: TextStyle(fontSize: 14, color: onTap == null ? AppColors.disabled : AppColors.text2)),
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children, {this.card = true});
  final String title;
  final List<Widget> children;
  final bool card;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(title, size: 13),
          const SizedBox(height: 10),
          if (card)
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
              child: Column(children: children),
            )
          else
            ...children,
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.title, required this.onTap, this.color = AppColors.text, this.trailing});
  final String title;
  final VoidCallback onTap;
  final Color color;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      radius: 0,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(title, style: TextStyle(fontSize: 15, color: color)),
            ),
            trailing ?? const Icon(Icons.chevron_right, size: 20, color: AppColors.text3),
          ],
        ),
      ),
    );
  }
}
