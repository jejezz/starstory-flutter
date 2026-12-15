import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:star_story/sky/constellation_art.dart';
import 'package:star_story/sky/sky_data.dart';
import 'package:star_story/stories/story_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('기준 별 위치에서 회전·확대·이동을 정확히 되찾는다', () {
    const anchors = [(hip: 1, x: 0.0, y: 0.0), (hip: 2, x: 10.0, y: 0.0), (hip: 3, x: 0.0, y: 5.0)];
    // 그림 좌표를 30° 돌리고 2배 키우고 (100, 50) 만큼 옮긴 화면 좌표.
    final c = math.cos(math.pi / 6) * 2, s = math.sin(math.pi / 6) * 2;
    ({double x, double y}) map(double x, double y) => (x: c * x - s * y + 100, y: s * x + c * y + 50);
    final screen = {for (final a in anchors) a.hip: map(a.x, a.y)};
    final f = ConstellationArt.fit(anchors, screen)!;
    expect(f.a, closeTo(c, 1e-9));
    expect(f.b, closeTo(s, 1e-9));
    expect(f.tx, closeTo(100, 1e-9));
    expect(f.ty, closeTo(50, 1e-9));
    expect(ConstellationArt.scaleOf(f), closeTo(2, 1e-9));
  });

  test('화면에 보이는 기준 별이 둘보다 적으면 맞추지 않는다', () {
    const anchors = [(hip: 1, x: 0.0, y: 0.0), (hip: 2, x: 10.0, y: 0.0)];
    expect(ConstellationArt.fit(anchors, {1: (x: 0.0, y: 0.0)}), isNull);
  });

  test('이야기에 나오는 모든 별자리에 그림이 있고, 기준 별이 하늘 데이터에 있다', () async {
    final lib = await ArtLibrary.load();
    final sky = await SkyData.load();
    final hips = {for (final s in sky.stars) s.hip};
    final repo = StoryRepository();
    final used = <String>{};
    for (final m in await repo.index()) {
      used.addAll(m.constellations);
    }
    for (final id in used) {
      final art = lib[id];
      expect(art, isNotNull, reason: '$id 그림이 없다');
      expect(art!.anchors.length, greaterThanOrEqualTo(3), reason: id);
      for (final a in art.anchors) {
        expect(hips, contains(a.hip), reason: '$id 기준 별 ${a.hip}');
      }
    }
  });

  test('옛 도판 PNG 그림도 불러와 그려진다', () async {
    final lib = await ArtLibrary.load();
    for (final id in ['UMa', 'Leo', 'Peg']) {
      final art = lib[id];
      expect(art, isNotNull, reason: id);
      expect(art!.anchors.length, greaterThanOrEqualTo(3));
    }
  });
}
