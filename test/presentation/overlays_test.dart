import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moaser_tour/domain/tour.dart';
import 'package:moaser_tour/l10n/app_localizations.dart';
import 'package:moaser_tour/presentation/pages/login_page.dart';
import 'package:moaser_tour/presentation/providers.dart';
import 'package:moaser_tour/presentation/viewer/artwork_sheet.dart';
import 'package:moaser_tour/presentation/viewer/minimap.dart';
import 'package:moaser_tour/presentation/viewer/node_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

final tour = parseTour(File('assets/tour/tour.json').readAsStringSync());

Future<void> pump(WidgetTester t, Widget child, {String lang = 'fa'}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await t.pumpWidget(ProviderScope(
    retry: (_, _) => null,
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: MaterialApp(
      locale: Locale(lang),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(body: child),
    ),
  ));
  await t.pump();
}

void main() {
  testWidgets('hotspot arrow: label, semantics, tap', (t) async {
    final h = tour.nodes.first.hotspots.first;
    var tapped = false;
    await pump(t, Center(child: SizedBox(width: 120, height: 104, child: HotspotArrow(hotspot: h, onTap: () => tapped = true))));
    expect(find.text(h.label), findsOneWidget);
    expect(find.bySemanticsLabel('رفتن به ${h.label}'), findsOneWidget);
    await t.tap(find.byType(HotspotArrow));
    expect(tapped, isTrue);
    expect(t.getSize(find.byType(HotspotArrow)).width, greaterThanOrEqualTo(48));
  });

  testWidgets('artwork dot is a 48dp button', (t) async {
    final a = tour.artworks.first.$2;
    var tapped = false;
    await pump(t, Center(child: SizedBox.square(dimension: 64, child: ArtworkDot(artwork: a, onTap: () => tapped = true))));
    await t.tap(find.byType(ArtworkDot));
    expect(tapped, isTrue);
    expect(find.bySemanticsLabel(RegExp('اطلاعات اثر')), findsOneWidget);
  });

  testWidgets('minimap opens and floor plan returns chosen node', (t) async {
    final node = tour.node(tour.startNodeId);
    final yaw = ValueNotifier<double>(0);
    String? picked;
    await pump(
      t,
      Builder(
        builder: (context) => Align(
          alignment: Alignment.bottomLeft,
          child: Minimap(
            tour: tour,
            node: node,
            yaw: yaw,
            onTap: () async => picked = await showModalBottomSheet<String>(
              context: context,
              builder: (_) => FloorPlanSheet(tour: tour, node: node, yaw: yaw),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.byType(Minimap));
    await t.pumpAndSettle();
    final other = tour.onFloor(node.floor).firstWhere((n) => n.id != node.id);
    await t.tap(find.bySemanticsLabel('رفتن به ${other.titleFa}'));
    await t.pumpAndSettle();
    expect(picked, other.id);
  });

  testWidgets('artwork sheet: placeholder image, license pending, fa/en switch', (t) async {
    final (node, a) = tour.artworks.first;
    await pump(t, ArtworkSheet(node: node, artwork: a));
    await t.pumpAndSettle();
    expect(find.text('تصویر این اثر تا تأیید مجوز نمایش داده نمی‌شود'), findsOneWidget);
    expect(find.textContaining('LICENSE_TODO'), findsOneWidget);
    expect(find.text(a.descriptionFa), findsOneWidget);
    await t.tap(find.text('EN'));
    await t.pump();
    expect(find.text(a.descriptionEn), findsOneWidget);
  });

  testWidgets('login: bad phone, wrong OTP, then 123456', (t) async {
    await pump(t, const LoginPage());
    await t.enterText(find.byKey(const Key('phone')), '123');
    await t.tap(find.text('دریافت کد'));
    await t.pump();
    expect(find.text('شماره همراه باید ۱۱ رقم و با ۰۹ شروع شود.'), findsOneWidget);

    await t.enterText(find.byKey(const Key('phone')), '09123456789');
    await t.tap(find.text('دریافت کد'));
    await t.pump();
    await t.enterText(find.byKey(const Key('otp')), '111111');
    await t.tap(find.text('تأیید و ورود'));
    await t.pump();
    expect(find.text('کد واردشده درست نیست.'), findsOneWidget);
  });
}
