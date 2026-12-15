import 'package:flutter_test/flutter_test.dart';
import 'package:star_story/sky/sky_data.dart';
import 'package:star_story/stories/story.dart';
import 'package:star_story/stories/story_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('번들된 이야기', () {
    late SkyData sky;
    late StoryRepository repo;
    late List<StoryMeta> index;
    setUpAll(() async {
      sky = await SkyData.load();
      repo = StoryRepository();
      index = await repo.index();
    });

    test('목록에 시범 이야기 두 편이 있다', () {
      expect(index.map((s) => s.id), containsAll(['perseus-andromeda', 'gyeonu-jiknyeo']));
      expect(index.firstWhere((s) => s.id == 'gyeonu-jiknyeo').culture, StoryCulture.korean);
      expect(index.firstWhere((s) => s.id == 'perseus-andromeda').culture, StoryCulture.western);
    });

    test('모든 이야기가 읽히고, 장면·부모 칸·하늘 표기가 하늘 데이터와 맞는다', () async {
      final hips = {for (final s in sky.stars) s.hip};
      for (final meta in index) {
        final story = await repo.load(meta);
        expect(story.id, meta.id);
        expect(story.rev, meta.rev);
        expect(story.scenes, isNotEmpty, reason: meta.id);
        expect(story.parents, isNotEmpty, reason: meta.id);
        for (final c in story.constellations) {
          expect(sky.constellation(c), isNotNull, reason: '${meta.id}: $c');
        }
        for (final scene in story.scenes) {
          expect(scene.text, isNotEmpty, reason: '${meta.id}/${scene.title}');
          for (final c in scene.sky.constellations) {
            expect(sky.constellation(c), isNotNull, reason: '${meta.id}: $c');
            expect(story.constellations, contains(c), reason: '장면의 별자리는 이야기의 별자리 목록에 있어야 한다: $c');
          }
          for (final h in scene.sky.stars) {
            expect(hips, contains(h), reason: '${meta.id}: HIP $h');
          }
        }
      }
    });

    test('낭독 규칙: 본문에 따옴표 대사나 괄호, 영문이 없다', () async {
      final forbidden = RegExp('["“”「」()（）]|[A-Za-z]');
      for (final meta in index) {
        final story = await repo.load(meta);
        for (final scene in story.scenes) {
          for (final p in scene.text) {
            expect(forbidden.hasMatch(p), isFalse, reason: '${meta.id}/${scene.title}: $p');
          }
        }
      }
    });

    test('별자리별로 이야기를 모은다', () {
      final map = StoryRepository.byConstellation(index);
      expect(map['Lyr']!.map((s) => s.id), ['gyeonu-jiknyeo']);
      expect(map['Per']!.map((s) => s.id), ['perseus-andromeda']);
      expect(map['Ori'], isNull);
    });
  });

  test('알 수 없는 문화는 오류', () {
    expect(
      () => StoryMeta.fromJson({
        'id': 'x', 'title': 't', 'culture': 'martian', 'constellations': [], 'minutes': 1, 'rev': 1, 'file': 'x.json',
      }),
      throwsFormatException,
    );
  });
}
