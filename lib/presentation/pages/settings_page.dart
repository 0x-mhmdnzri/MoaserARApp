import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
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

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            PageHeader(
              title: l.settings,
              onBack: () => context.canPop() ? context.pop() : context.go('/tour'),
            ),
            _Section(l.language, [
              Padding(
                padding: const EdgeInsets.all(4),
                child: SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: 'fa', label: Text('فارسی')),
                    ButtonSegment(value: 'en', label: Text('English')),
                  ],
                  selected: {s.lang},
                  onSelectionChanged: (v) => ctrl.update((x) => x.copyWith(lang: v.first)),
                ),
              ),
            ]),
            _Section(l.displayData, [
              SwitchListTile(
                value: s.gyro,
                onChanged: (v) => ctrl.update((x) => x.copyWith(gyro: v)),
                title: Text(l.gyroSetting),
                subtitle: Text(l.gyroSettingSub),
              ),
              SwitchListTile(
                value: s.wifiOnly,
                onChanged: (v) => ctrl.update((x) => x.copyWith(wifiOnly: v)),
                title: Text(l.wifiOnly),
                subtitle: Text(l.wifiOnlySub),
              ),
              ListTile(
                title: Text(l.offlineCache),
                subtitle: Text(l.offlineCacheSub),
                trailing: OutlinedButton(onPressed: clearCache, child: Text(l.clear)),
              ),
            ]),
            _Section(l.about, [
              ListTile(
                title: Text(l.licenses),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/licenses'),
              ),
              ListTile(
                title: Text(l.showGuide),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go('/onboarding'),
              ),
            ]),
            _Section(l.account, [
              ListTile(
                title: Text(phone ?? '', textDirection: TextDirection.ltr, textAlign: TextAlign.start),
                trailing: TextButton(
                  onPressed: () => ref.read(authProvider.notifier).logout(),
                  child: Text(l.logout),
                ),
              ),
            ]),
            const SizedBox(height: 24),
            Text(
              l.versionLine(version),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, height: 1.8, color: AppColors.text3),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: const TextStyle(fontSize: 13, color: AppColors.text3)),
          ),
          const SizedBox(height: 10),
          Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}
