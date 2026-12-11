import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moaser_tour/core/theme.dart';
import 'package:moaser_tour/domain/tour.dart';
import 'package:moaser_tour/l10n/app_localizations.dart';
import 'package:moaser_tour/presentation/pages/login_page.dart';
import 'package:moaser_tour/presentation/pages/map_page.dart';
import 'package:moaser_tour/presentation/pages/otp_page.dart';
import 'package:moaser_tour/presentation/providers.dart';
import 'package:moaser_tour/presentation/viewer/artwork_sheet.dart';
import 'package:moaser_tour/presentation/viewer/node_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Fixed fixture: widget behaviour must not depend on the bundled content.
Map<String, dynamic> _node(
  String id,
  double x,
  List<Map<String, dynamic>> hotspots, [
  List<Map<String, dynamic>> art = const [],
]) => {
  'id': id,
  'title_fa': '[$id — TODO]',
  'title_en': '[$id — TODO]',
  'floor': 1,
  'panorama_uri': 'asset:x.webp',
  'panorama_type': 'equirectangular',
  'initial_yaw': 0,
  'initial_pitch': 0,
  'minimap_position': {'x': x, 'y': 0.5},
  'hotspots': hotspots,
  'artworks': art,
};

final tour = parseTour(
  jsonEncode({
    'schema_version': 1,
    'version': 't',
    'start_node_id': 'a',
    'nodes': [
      _node(
        'a',
        0.3,
        [
          {'target_node_id': 'b', 'yaw': 0, 'pitch': -15, 'label': '[b — TODO]'},
          {'target_node_id': 'c', 'yaw': 90, 'pitch': -15, 'label': '[c — TODO]'},
        ],
        [
          {
            'id': 'aw',
            'title': '[اثر — TODO]',
            'artist': '[هنرمند — TODO]',
            'year': 'TODO',
            'description_fa': '[توضیحات — TODO]',
            'description_en': '[Description — TODO]',
            'yaw': -60,
            'pitch': 5,
            'image_uri': '',
            'license_id': '',
          },
        ],
      ),
      _node('b', 0.6, [
        {'target_node_id': 'a', 'yaw': 180, 'pitch': -15, 'label': '[a — TODO]'},
      ]),
      _node('c', 0.8, [
        {'target_node_id': 'a', 'yaw': -90, 'pitch': -15, 'label': '[a — TODO]'},
      ]),
    ],
  }),
);

Future<void> pump(WidgetTester t, Widget child, {String lang = 'fa'}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await t.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        tourProvider.overrideWith((ref) => tour),
        manifestProvider.overrideWith((ref) => const {}),
      ],
      child: MaterialApp(
        theme: buildTheme(),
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
    ),
  );
  await t.pump();
}

void main() {
  test('ground nav: hotspot direction relative to view', () {
    expect(GroundNav.relative(90, 0), closeTo(math.pi / 2, 1e-9));
    expect(GroundNav.relative(-170, 170), closeTo(20 * math.pi / 180, 1e-9));
    expect(GroundNav.relative(0, 180).abs(), closeTo(math.pi, 1e-9));
  });

  testWidgets('ground nav: arrow placed by direction, front label, tap', (t) async {
    final node = tour.node(tour.startNodeId); // hotspots at yaw 0 and 90
    final yaw = ValueNotifier<double>(0);
    Hotspot? tapped;
    await pump(
      t,
      SizedBox(
        width: 390,
        height: 200,
        child: GroundNav(hotspots: node.hotspots, yaw: yaw, onTap: (h) => tapped = h),
      ),
    );
    await t.pumpAndSettle(); // arrows stagger in
    final ahead = node.hotspots[0], right = node.hotspots[1];
    expect(find.text(ahead.label), findsOneWidget);
    final a = t.getCenter(find.bySemanticsLabel('رفتن به ${ahead.label}'));
    final r = t.getCenter(find.bySemanticsLabel('رفتن به ${right.label}'));
    expect(a.dy, lessThan(r.dy)); // ahead is up the ring
    expect(r.dx, greaterThan(a.dx)); // yaw +90 is on the right, also in RTL
    await t.tap(find.bySemanticsLabel('رفتن به ${right.label}'));
    expect(tapped, right);

    yaw.value = 90; // turn right: that hotspot is now ahead
    await t.pump();
    expect(find.text(right.label), findsOneWidget);
  });

  testWidgets('artwork chip: title, semantics, tap', (t) async {
    final a = tour.artworks.first.$2;
    var tapped = false;
    await pump(
      t,
      Center(
        child: ArtworkChip(artwork: a, onTap: () => tapped = true),
      ),
    );
    await t.pumpAndSettle(); // chip fades in, dot pulses twice
    expect(find.bySemanticsLabel('اطلاعات اثر: ${a.title}'), findsOneWidget);
    await t.tap(find.byType(ArtworkChip));
    expect(tapped, isTrue);
    expect(t.getSize(find.byType(ArtworkChip)).height, greaterThanOrEqualTo(48));
  });

  testWidgets('map: picking a point updates the card', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await pump(t, const MapPage());
    await t.pumpAndSettle();
    final start = tour.node(tour.startNodeId);
    expect(find.text(start.titleFa), findsOneWidget);
    final other = tour.onFloor(start.floor).firstWhere((n) => n.id != start.id);
    await t.tap(find.bySemanticsLabel(other.titleFa));
    await t.pump();
    expect(find.text(other.titleFa), findsOneWidget);
    expect(
      find.text('ورود به تور ۳۶۰°').evaluate().isNotEmpty || find.text('مشاهده‌ی عکس').evaluate().isNotEmpty,
      isTrue,
    );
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

  testWidgets('login: live validation explains what is wrong', (t) async {
    await pump(t, const LoginPage());
    await t.enterText(find.byKey(const Key('phone')), '123');
    await t.tap(find.text('دریافت کد تأیید'));
    await t.pump();
    expect(find.text('شماره‌ی موبایل باید با ۹ شروع شود.'), findsOneWidget);
    await t.enterText(find.byKey(const Key('phone')), '0912');
    await t.pump();
    expect(find.text('شماره باید ۱۰ رقم باشد؛ ۷ رقم دیگر.'), findsOneWidget);
    await t.enterText(find.byKey(const Key('phone')), '09123456789');
    await t.pump();
    expect(find.text('شماره درست است.'), findsOneWidget);
    await t.pumpAndSettle();
  });

  testWidgets('otp: masked phone, wrong code rejected, 123456 signs in', (t) async {
    await pump(t, const OtpPage(phone: '09123456789'));
    expect(find.textContaining('۰۹۱۲ ••• ۶۷۸۹'), findsOneWidget);

    await t.enterText(find.byKey(const Key('otp')), '111111');
    await t.pump();
    expect(find.text('در حال بررسی کد…'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 900));
    expect(find.text('کد اشتباه است. ۲ تلاش دیگر دارید.'), findsOneWidget);

    final container = ProviderScope.containerOf(t.element(find.byType(OtpPage)));
    expect(container.read(authProvider), isNull);
    await t.enterText(find.byKey(const Key('otp')), '۱۲۳۴۵۶');
    await t.pump();
    await t.pump(const Duration(milliseconds: 900));
    expect(container.read(authProvider), '09123456789');
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('خوش آمدید!'), findsOneWidget);
  });
}
