import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../widgets/common.dart';

/// Attribution for every asset in `assets_manifest.json`, plus artworks still
/// waiting for license review, plus Flutter's package license page.
class LicensesPage extends ConsumerWidget {
  const LicensesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final manifest = ref.watch(manifestProvider).value ?? const {};
    final tour = ref.watch(tourProvider).value;
    final pending = tour?.artworks.where((e) => !(manifest[e.$2.licenseId]?.displayable ?? false)).toList() ?? [];

    Widget title(String t) => Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 8),
          child: Semantics(
            header: true,
            child: Text(t, style: const TextStyle(fontSize: 13, color: AppColors.text3)),
          ),
        );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            PageHeader(title: l.licenses, onBack: () => context.pop()),
            title(l.contentLicenses),
            for (final e in manifest.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(e.attributionText, style: const TextStyle(fontSize: 14)),
                subtitle: Text(
                  '${e.license} · ${e.author}\n${e.sourceUrl}',
                  style: const TextStyle(fontSize: 12, color: AppColors.text3),
                ),
              ),
            if (pending.isNotEmpty) ...[
              title(l.licenseTodoTitle),
              for (final (_, a) in pending)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.hourglass_top, color: AppColors.warn),
                  title: Text(a.title),
                  subtitle: Text(a.id, style: const TextStyle(fontSize: 12, color: AppColors.text3)),
                ),
            ],
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => showLicensePage(context: context, applicationName: l.appTitleShort),
              child: Text(l.softwareLicenses),
            ),
          ],
        ),
      ),
    );
  }
}
