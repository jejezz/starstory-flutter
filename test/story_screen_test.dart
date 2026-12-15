import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:star_story/l10n/app_localizations.dart';
import 'package:star_story/sky/sky_data.dart';
import 'package:star_story/sky/sky_math.dart';
import 'package:star_story/sky/sky_screen.dart';
import 'package:star_story/stories/story_repository.dart';
import 'package:star_story/stories/story_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget app(Widget home, {Locale locale = const Locale('ko')}) => MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );

  void bigScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
  }

  testWidgets('장면을 넘기며 읽고 마지막에 부모님 칸이 나온다', (tester) async {
    bigScreen(tester);
    final data = (await tester.runAsync(SkyData.load))!;
    final repo = StoryRepository();
    final meta = (await tester.runAsync(repo.index))!.firstWhere((s) => s.id == 'gyeonu-jiknyeo');
    final story = (await tester.runAsync(() => repo.load(meta)))!;

    await tester.pumpWidget(
      app(
        StoryScreen(
          meta: meta,
          data: data,
          story: story,
          observer: Observer.seoul,
          clock: () => DateTime.utc(2026, 12, 15, 13),
          autoRefresh: false,
        ),
      ),
    );
    await tester.pump();
    expect(find.text(story.scenes.first.title), findsOneWidget);
    expect(find.text('1 / ${story.scenes.length}'), findsOneWidget);
    expect(find.byTooltip('이전'), findsOneWidget);

    for (var i = 1; i < story.scenes.length; i++) {
      await tester.tap(find.byTooltip('다음'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 1000)); // 하늘이 움직이는 시간
      expect(find.text(story.scenes[i].title), findsOneWidget, reason: '장면 ${i + 1}');
    }
    await tester.tap(find.byTooltip('다음'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('부모님께'), findsWidgets);
    expect(find.text(story.parents.first.title), findsOneWidget);
    expect(tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.chevron_right_rounded)).onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('별자리 카드의 이야기 단추로 이야기 화면이 열린다', (tester) async {
    bigScreen(tester);
    final data = (await tester.runAsync(SkyData.load))!;
    await tester.pumpWidget(
      app(
        SkyScreen(
          data: data,
          observer: Observer.seoul,
          clock: () => DateTime.utc(2026, 12, 15, 13),
          autoRefresh: false,
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();

    // 이야기가 있는 별자리(페르세우스·안드로메다·고래 등)를 찾을 때까지 하늘을 누른다.
    var found = false;
    for (var y = 200.0; y < 1300 && !found; y += 50) {
      for (var x = 60.0; x < 760 && !found; x += 50) {
        await tester.tapAt(Offset(x, y));
        await tester.pump();
        found = find.textContaining('이야기 읽기').evaluate().isNotEmpty;
      }
    }
    expect(found, isTrue, reason: '이야기가 있는 별자리를 누르면 이야기 읽기 단추가 나와야 한다');
    await tester.tap(find.textContaining('이야기 읽기').first);
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('1 / 6'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('영어 로케일에서는 영어 이야기가 열리고 화면 문구도 영어다', (tester) async {
    bigScreen(tester);
    final data = (await tester.runAsync(SkyData.load))!;
    final repo = StoryRepository(language: 'en');
    final meta = (await tester.runAsync(repo.index))!.first;
    final story = (await tester.runAsync(() => repo.load(meta)))!;
    expect(story.scenes, isNotEmpty);
    expect(story.lang, 'en');
    expect(RegExp(r'[가-힣]').hasMatch(story.scenes.first.text.join()), isFalse);
    await tester.pumpWidget(
      app(
        StoryScreen(
          meta: meta,
          data: data,
          story: story,
          clock: () => DateTime.utc(2026, 12, 15, 13),
          autoRefresh: false,
        ),
        locale: const Locale('en'),
      ),
    );
    await tester.pump();
    expect(find.byTooltip('Next'), findsOneWidget);
    expect(find.text('1 / ${story.scenes.length}'), findsOneWidget);
  });
}
