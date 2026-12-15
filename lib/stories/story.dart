// 별자리 이야기 모델. assets/stories/<언어>/*.json 은 tool/stories/build_stories.py 가
// content/stories/<언어>/*.md 에서 만든다 — JSON 을 직접 고치지 않는다.

enum StoryCulture { western, korean }

/// 한 장면이 하늘 화면에 보여 줄 것.
class SkyCue {
  const SkyCue({required this.constellations, required this.stars, required this.caption, this.time});

  /// 강조할 별자리(IAU 약호).
  final List<String> constellations;

  /// 고리로 표시할 별(히파르코스 번호).
  final List<int> stars;

  /// 하늘 화면 아래에 붙는 한 줄 설명. 없으면 빈 문자열.
  final String caption;

  /// 이 장면의 하늘을 그릴 날짜와 시각 ("월-일 시:분", 관측지 현지 시각). 없으면 이야기 전체의 [Story.skyTime].
  final String? time;

  factory SkyCue.fromJson(Map<String, dynamic> j) => SkyCue(
        constellations: (j['constellations'] as List<dynamic>).cast<String>(),
        stars: (j['stars'] as List<dynamic>).cast<num>().map((n) => n.toInt()).toList(),
        caption: j['caption'] as String? ?? '',
        time: j['time'] as String?,
      );
}

class StoryScene {
  const StoryScene({required this.title, required this.text, required this.sky});

  final String title;

  /// 문단들. 낭독은 문단 순서대로 한 목소리로 읽는다.
  final List<String> text;
  final SkyCue sky;

  factory StoryScene.fromJson(Map<String, dynamic> j) => StoryScene(
        title: j['title'] as String,
        text: (j['text'] as List<dynamic>).cast<String>(),
        sky: SkyCue.fromJson(j['sky'] as Map<String, dynamic>),
      );
}

/// 낭독 뒤 부모가 읽는 칸의 한 항목 (원전과 다른 점, 실제 하늘 이야기, 출처 등).
class ParentNote {
  const ParentNote({required this.title, required this.body});

  final String title;
  final List<String> body;

  factory ParentNote.fromJson(Map<String, dynamic> j) =>
      ParentNote(title: j['title'] as String, body: (j['body'] as List<dynamic>).cast<String>());
}

/// 목록에 보이는 이야기 정보. 본문은 [Story] 가 따로 읽는다.
class StoryMeta {
  const StoryMeta({
    required this.id,
    required this.title,
    required this.culture,
    required this.constellations,
    required this.minutes,
    required this.rev,
    required this.file,
  });

  final String id;
  final String title;
  final StoryCulture culture;

  /// 이야기가 다루는 별자리(IAU 약호).
  final List<String> constellations;
  final int minutes;

  /// 이야기 글이 바뀔 때마다 오르는 판 번호 — 나중에 새 판을 알아보는 데 쓴다.
  final int rev;
  final String file;

  factory StoryMeta.fromJson(Map<String, dynamic> j) => StoryMeta(
        id: j['id'] as String,
        title: j['title'] as String,
        culture: _culture(j['culture'] as String),
        constellations: (j['constellations'] as List<dynamic>).cast<String>(),
        minutes: (j['minutes'] as num).toInt(),
        rev: (j['rev'] as num).toInt(),
        file: j['file'] as String,
      );
}

class Story {
  const Story({
    required this.id,
    required this.title,
    required this.culture,
    required this.constellations,
    required this.minutes,
    required this.rev,
    required this.scenes,
    required this.parents,
    this.skyTime,
  });

  final String id;
  final String title;
  final StoryCulture culture;
  final List<String> constellations;
  final int minutes;
  final int rev;

  /// 이야기의 하늘을 그릴 기본 날짜·시각 ("월-일 시:분"). 별자리가 잘 보이는 때로 정한다. 없으면 지금 시각.
  final String? skyTime;
  final List<StoryScene> scenes;
  final List<ParentNote> parents;

  factory Story.fromJson(Map<String, dynamic> j) => Story(
        id: j['id'] as String,
        title: j['title'] as String,
        culture: _culture(j['culture'] as String),
        constellations: (j['constellations'] as List<dynamic>).cast<String>(),
        minutes: (j['minutes'] as num).toInt(),
        rev: (j['rev'] as num).toInt(),
        skyTime: j['skyTime'] as String?,
        scenes: [for (final s in (j['scenes'] as List<dynamic>).cast<Map<String, dynamic>>()) StoryScene.fromJson(s)],
        parents: [for (final p in (j['parents'] as List<dynamic>).cast<Map<String, dynamic>>()) ParentNote.fromJson(p)],
      );
}

StoryCulture _culture(String name) => switch (name) {
      'western' => StoryCulture.western,
      'korean' => StoryCulture.korean,
      _ => throw FormatException('알 수 없는 문화: $name'),
    };
