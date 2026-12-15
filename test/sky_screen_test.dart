import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:star_story/l10n/app_localizations.dart';
import 'package:star_story/sky/sky_data.dart';
import 'package:star_story/sky/sky_math.dart';
import 'package:star_story/sky/sky_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpSky(WidgetTester tester, SkyData data, {Locale locale = const Locale('ko')}) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SkyScreen(
          data: data,
          observer: Observer.seoul,
          clock: () => DateTime.utc(2026, 12, 15, 13), // 한국 22시
          autoRefresh: false,
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('밤하늘이 그려지고, 끌어서 돌리고 두 손가락으로 줌해도 오류가 없다', (tester) async {
    final data = (await tester.runAsync(SkyData.load))!;
    await pumpSky(tester, data);
    expect(find.text('오늘 밤 하늘'), findsOneWidget);
    expect(find.textContaining('서울'), findsOneWidget);
    expect(find.text('끌어서 하늘을 돌려 보고, 별자리를 눌러 보세요'), findsOneWidget);

    await tester.drag(find.byType(CustomPaint).last, const Offset(-150, 80));
    await tester.pump();

    final a = await tester.startGesture(const Offset(300, 700));
    final b = await tester.startGesture(const Offset(500, 700));
    await a.moveBy(const Offset(-80, 0));
    await b.moveBy(const Offset(80, 0));
    await tester.pump();
    await a.up();
    await b.up();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('별자리를 누르면 카드가 열리고 닫을 수 있다', (tester) async {
    final data = (await tester.runAsync(SkyData.load))!;
    await pumpSky(tester, data);
    // 화면을 여러 곳 눌러 별자리가 하나라도 잡히는지 본다 (남쪽 하늘이라 오리온 등이 보임).
    var opened = false;
    for (var y = 300.0; y < 1200 && !opened; y += 60) {
      for (var x = 100.0; x < 700 && !opened; x += 60) {
        await tester.tapAt(Offset(x, y));
        await tester.pump();
        opened = find.text('이 별자리의 이야기는 곧 준비돼요').evaluate().isNotEmpty;
      }
    }
    expect(opened, isTrue, reason: '별자리 선이나 이름표 근처를 누르면 카드가 떠야 한다');
    await tester.tap(find.byTooltip('닫기'));
    await tester.pump();
    expect(find.text('이 별자리의 이야기는 곧 준비돼요'), findsNothing);
  });

  testWidgets('영어 로케일에서도 열린다', (tester) async {
    final data = (await tester.runAsync(SkyData.load))!;
    await pumpSky(tester, data, locale: const Locale('en'));
    expect(find.text("Tonight's Sky"), findsOneWidget);
    expect(find.textContaining('Seoul'), findsOneWidget);
  });
}
