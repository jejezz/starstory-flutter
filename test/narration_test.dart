import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:star_story/l10n/app_localizations.dart';
import 'package:star_story/sky/sky_data.dart';
import 'package:star_story/stories/narrator.dart';
import 'package:star_story/stories/story_repository.dart';
import 'package:star_story/stories/story_screen.dart';

/// 읽은 글을 기록만 하는 가짜 낭독기. 문장마다 [gate] 를 풀어 주어야 다음으로 넘어간다.
class FakeNarrator implements Narrator {
  FakeNarrator({this.available = true});

  final bool available;
  final spoken = <String>[];
  Completer<void>? _pending;
  int stops = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> speak(String text) {
    spoken.add(text);
    _pending = Completer<void>();
    return _pending!.future.then((_) => true);
  }

  /// 지금 읽는 문장이 끝난 것으로 한다.
  void finish() => _pending?.complete();

  @override
  Future<void> stop() async {
    stops++;
    final p = _pending;
    if (p != null && !p.isCompleted) p.complete();
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget app(Widget home) => MaterialApp(
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      );

  Future<(StoryScreen, dynamic)> open(WidgetTester tester, Narrator narrator) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final data = (await tester.runAsync(SkyData.load))!;
    final repo = StoryRepository();
    final meta = (await tester.runAsync(repo.index))!.firstWhere((s) => s.id == 'gyeonu-jiknyeo');
    final story = (await tester.runAsync(() => repo.load(meta)))!;
    final screen = StoryScreen(
      meta: meta,
      data: data,
      story: story,
      clock: () => DateTime.utc(2026, 12, 15, 13),
      autoRefresh: false,
      narrator: narrator,
    );
    await tester.pumpWidget(app(screen));
    await tester.pump();
    return (screen, story);
  }

  testWidgets('낭독은 제목과 문단을 차례로 읽고 다음 장면으로 넘어간다', (tester) async {
    final n = FakeNarrator();
    final (_, story) = await open(tester, n);
    await tester.tap(find.byTooltip('이야기 들려주기'));
    await tester.pump();
    await tester.pump();
    final first = story.scenes[0];
    expect(n.spoken, [first.title]);
    expect(find.byTooltip('멈추기'), findsOneWidget);

    for (var i = 0; i < 1 + first.text.length; i++) {
      n.finish();
      await tester.pump();
      await tester.pump();
    }
    // 첫 장면을 다 읽으면 두 번째 장면 제목으로 넘어가 읽는다.
    await tester.pump(const Duration(milliseconds: 800));
    expect(n.spoken.last, story.scenes[1].title);
    expect(find.text('2 / ${story.scenes.length}'), findsOneWidget);
    expect(n.spoken, [first.title, ...first.text, story.scenes[1].title]);
  });

  testWidgets('멈추기를 누르면 더 읽지 않는다', (tester) async {
    final n = FakeNarrator();
    await open(tester, n);
    await tester.tap(find.byTooltip('이야기 들려주기'));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byTooltip('멈추기'));
    await tester.pump();
    final count = n.spoken.length;
    await tester.pump(const Duration(seconds: 1));
    expect(n.spoken.length, count);
    expect(find.byTooltip('이야기 들려주기'), findsOneWidget);
  });

  testWidgets('한국어 음성이 없으면 안내하고 읽지 않는다', (tester) async {
    final n = FakeNarrator(available: false);
    await open(tester, n);
    await tester.tap(find.byTooltip('이야기 들려주기'));
    await tester.pump();
    await tester.pump();
    expect(n.spoken, isEmpty);
    expect(find.textContaining('한국어 음성이 없어요'), findsOneWidget);
    expect(find.byTooltip('이야기 들려주기'), findsOneWidget);
  });

  testWidgets('낭독 중 직접 넘기면 그 장면부터 다시 읽는다', (tester) async {
    final n = FakeNarrator();
    final (_, story) = await open(tester, n);
    await tester.tap(find.byTooltip('이야기 들려주기'));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byTooltip('다음'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(n.spoken.last, story.scenes[1].title);
    expect(find.byTooltip('멈추기'), findsOneWidget);
  });
}
