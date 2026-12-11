import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/settings_store.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../widgets/common.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    final ctrl = ref.read(settingsProvider.notifier);
    final phone = ref.watch(authProvider);
    final version = ref.watch(tourProvider).value?.version ?? '—';

    Future<void> clearCache() async {
      await ref.read(repositoryProvider).cache.emptyCache();
      PaintingBinding.instance.imageCache.clear();
      ref.invalidate(offlineAvailableProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.cacheCleared)));
      }
    }

    const divider = Divider(height: 1, thickness: 1, color: AppColors.surface2);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              sliver: SliverList.list(
                children: [
                  PageHeader(
                    title: l.settingsTitle,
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
                      onChanged: (v) => ctrl.update((x) => x.copyWith(lang: v)),
                    ),
                  ], card: false),
                  _Section(l.displayData, [
                    SwitchRow(
                      title: l.gyroSetting,
                      subtitle: l.gyroSettingSub,
                      value: s.gyro,
                      onChanged: (v) => ctrl.update((x) => x.copyWith(gyro: v)),
                    ),
                    SwitchRow(
                      title: l.wifiOnly,
                      subtitle: l.wifiOnlySub,
                      value: s.wifiOnly,
                      onChanged: (v) => ctrl.update((x) => x.copyWith(wifiOnly: v)),
                    ),
                    divider,
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 72),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l.offlineCache,
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(l.offlineCacheSub, style: const TextStyle(fontSize: 13, color: AppColors.text3)),
                                ],
                              ),
                            ),
                            Pressable(
                              onTap: clearCache,
                              child: Container(
                                constraints: const BoxConstraints(minHeight: 44),
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.lineStrong),
                                ),
                                child: Text(l.clear, style: const TextStyle(fontSize: 14)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ]),
                  _Section(l.about, [
                    _LinkRow(title: l.licenses, onTap: () => context.push('/licenses')),
                    divider,
                    _LinkRow(title: l.showGuide, onTap: () => context.push('/onboarding')),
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
                      onTap: () => ref.read(authProvider.notifier).logout(),
                    ),
                  ]),
                ],
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  child: Text(
                    l.versionLine(version),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, height: 1.8, color: AppColors.muted),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children, {this.card = true});
  final String title;
  final List<Widget> children;
  final bool card;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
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
