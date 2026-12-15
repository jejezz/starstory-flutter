import 'package:flutter_test/flutter_test.dart';
import 'package:star_story/stories/story_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('영어 이야기는 한국어 이야기와 같은 id·장면 수·하늘 표기를 갖는다', (tester) async {
    await tester.runAsync(() async {
      final ko = StoryRepository(language: 'ko');
      final en = StoryRepository(language: 'en');
      final koIndex = await ko.index();
      final enIndex = await en.index();
      expect(enIndex.map((m) => m.id).toList(), koIndex.map((m) => m.id).toList());
      for (var i = 0; i < koIndex.length; i++) {
        final a = await ko.load(koIndex[i]);
        final b = await en.load(enIndex[i]);
        expect(b.scenes.length, a.scenes.length, reason: a.id);
        for (var j = 0; j < a.scenes.length; j++) {
          expect(b.scenes[j].sky.constellations, a.scenes[j].sky.constellations, reason: '${a.id} $j');
          expect(b.scenes[j].sky.stars, a.scenes[j].sky.stars, reason: '${a.id} $j');
          expect(b.scenes[j].sky.time, a.scenes[j].sky.time, reason: '${a.id} $j');
        }
        expect(b.skyTime, a.skyTime);
        expect(b.parents.length, a.parents.length, reason: a.id);
      }
    });
  });

  testWidgets('지원하지 않는 언어는 한국어 이야기로 대신한다', (tester) async {
    final repo = StoryRepository(language: 'fr');
    final meta = (await tester.runAsync(repo.index))!.first;
    expect((await tester.runAsync(() => repo.load(meta)))!.lang, 'ko');
  });
}
