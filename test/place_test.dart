import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:star_story/l10n/app_localizations.dart';
import 'package:star_story/settings/app_settings.dart';
import 'package:star_story/settings/settings_dialog.dart';
import 'package:star_story/sky/place.dart';
import 'package:star_story/sky/sky_data.dart';
import 'package:star_story/sky/sky_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('도시 id 는 겹치지 않고, 모르는 id 는 서울이다', () {
    expect({for (final p in Place.all) p.id}.length, Place.all.length);
    expect(Place.byId(null).id, 'seoul');
    expect(Place.byId('없는곳').id, 'seoul');
    expect(Place.byId('sydney').latitude, lessThan(0));
    expect(Place.all.first.id, Place.defaultId);
  });

  test('고른 도시는 저장되고 다시 읽힌다', () async {
    SharedPreferences.setMockInitialValues({});
    final a = await AppSettings.load();
    expect(a.place.id, 'seoul');
    await a.setPlace(Place.byId('busan'));
    final b = await AppSettings.load();
    expect(b.place.id, 'busan');
  });

  testWidgets('설정 창의 관측 장소 구역에서 도시를 고른다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final settings = await AppSettings.load();
    tester.view.physicalSize = const Size(1200, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AppSettingsScope(
        settings: settings,
        child: MaterialApp(
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(onPressed: () => showSettingsDialog(context), child: const Text('open')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('관측 장소'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('제주'));
    await tester.pumpAndSettle();
    expect(settings.place.id, 'jeju');
    expect(find.textContaining('이야기 속 하늘은 언제나 서울 기준'), findsOneWidget);
  });

  testWidgets('하늘 화면은 고른 도시 이름을 적고, 일광절약시간이 있는 곳은 시각을 적지 않는다', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final data = (await tester.runAsync(SkyData.load))!;
    Widget sky(Place p) => MaterialApp(
      locale: const Locale('ko'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SkyScreen(
        data: data,
        observer: p.observer,
        placeName: p.name('ko'),
        showLocalTime: p.utcOffsetHours != null,
        clock: () => DateTime.utc(2026, 12, 15, 13),
        autoRefresh: false,
      ),
    );
    await tester.pumpWidget(sky(Place.byId('tokyo')));
    await tester.pump();
    expect(find.textContaining('도쿄 · 12월 15일 22:00'), findsOneWidget);
    await tester.pumpWidget(sky(Place.byId('london')));
    await tester.pump();
    expect(find.text('런던 · 12월 15일'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
