import 'package:flutter_test/flutter_test.dart';
import 'package:star_story/sky/sky_data.dart';
import 'package:star_story/sky/sky_math.dart';
import 'package:star_story/sky/sky_scene.dart';
import 'package:star_story/stories/story.dart';
import 'package:star_story/stories/story_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  skyTimeTests();

  group('번들된 이야기', () {
    late SkyData sky;
    late StoryRepository repo;
    late List<StoryMeta> index;
    setUpAll(() async {
      sky = await SkyData.load();
      repo = StoryRepository();
      index = await repo.index();
    });

    test('목록에 이야기 스물한 편이 있고 서양 열여섯 한국 다섯으로 나뉜다', () {
      expect(index, hasLength(21));
      expect(index.where((s) => s.culture == StoryCulture.western), hasLength(16));
      expect(
        index.where((s) => s.culture == StoryCulture.korean).map((s) => s.id),
        unorderedEquals(['gyeonu-jiknyeo', 'bukdu-namdu', 'jomsaengi-star', 'dakbyeol', 'chilseong-brothers']),
      );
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
      expect(map['Lyr']!.map((s) => s.id), containsAll(['gyeonu-jiknyeo', 'lyra-orpheus']));
      expect(map['Per']!.map((s) => s.id), contains('perseus-andromeda'));
      expect(map['Ori']!.map((s) => s.id), contains('orion-scorpius'));
      expect(map['Sgr']!.map((s) => s.id), ['bukdu-namdu']);
      expect(map['UMa']!.map((s) => s.id), containsAll(['ursa-major-minor', 'bukdu-namdu', 'chilseong-brothers']));
      expect(map['Tau']!.map((s) => s.id), containsAll(['taurus-europa', 'pleiades-seven-sisters', 'jomsaengi-star']));
      expect(map['Vul'], isNull, reason: '이야기가 없는 별자리');
    });
  });

  test('알 수 없는 문화는 오류', () {
    expect(
      () => StoryMeta.fromJson({
        'id': 'x',
        'title': 't',
        'culture': 'martian',
        'constellations': [],
        'minutes': 1,
        'rev': 1,
        'file': 'x.json',
      }),
      throwsFormatException,
    );
  });
}

void skyTimeTests() {
  group('이야기가 정한 하늘 때', () {
    test('월-일 시:분을 서울 현지 시각으로 읽어 UTC 로 바꾼다', () {
      final t = parseSkyTime('01-15 22:00', year: 2026, observer: Observer.seoul)!;
      expect(t, DateTime.utc(2026, 1, 15, 13, 0));
      expect(parseSkyTime('01-15 02:30', year: 2026, observer: Observer.seoul), DateTime.utc(2026, 1, 14, 17, 30));
      expect(parseSkyTime(null, year: 2026, observer: Observer.seoul), isNull);
      expect(parseSkyTime('엉터리', year: 2026, observer: Observer.seoul), isNull);
    });

    test('모든 이야기에 기본 하늘 때가 있고, 모든 장면의 별자리가 그 때 지평선 위에서 보인다', () async {
      final sky = await SkyData.load();
      final repo = StoryRepository();
      final scene = SkyScene(data: sky, date: DateTime.utc(2026, 6, 1));
      const o = Observer.seoul;
      for (final meta in await repo.index()) {
        final story = await repo.load(meta);
        expect(story.skyTime, isNotNull, reason: '${meta.id}: 하늘 때가 필요하다');
        for (var i = 0; i < story.scenes.length; i++) {
          final cue = story.scenes[i].sky;
          final time = parseSkyTime(cue.time ?? story.skyTime, year: 2026, observer: o);
          expect(time, isNotNull, reason: '${meta.id} #${i + 1}');
          final view = scene.focusView(
            SkyFocus(constellations: cue.constellations.toSet(), stars: cue.stars.toSet()),
            lstDegrees: localSiderealDegrees(time!, o.longitude),
            latitude: o.latitude,
          );
          expect(view.altitude, greaterThan(5), reason: '${meta.id} #${i + 1} ${cue.constellations}: 시야 중심이 지평선 아래');
        }
      }
    });
  });
}
