import 'package:flutter_test/flutter_test.dart';
import 'package:star_story/sky/sky_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SkyData.parse', () {
    test('합쳐서 별·이름·별자리를 읽는다', () {
      final data = SkyData.parse(
        starsJson: '{"v":1,"stars":[[32349,101.2872,-16.7161,-1.44,0.01],[999,10,20,5.5,0]]}',
        starNamesJson: '{"32349":"Sirius"}',
        constellationsJson:
            '[{"id":"Ori","la":"Orion","en":"Orion","ko":"오리온자리","ra":84,"dec":13,"lines":[[[1,2],[3,4]]]}]',
      );
      expect(data.stars, hasLength(2));
      expect(data.stars.first.name, 'Sirius');
      expect(data.stars.first.mag, -1.44);
      expect(data.stars.last.name, isNull);
      final ori = data.constellation('Ori')!;
      expect(ori.koreanName, '오리온자리');
      expect(ori.lines.single.last, (ra: 3.0, dec: 4.0));
      expect(data.constellation('Xyz'), isNull);
    });
  });

  group('번들된 하늘 데이터', () {
    late SkyData data;
    setUpAll(() async => data = await SkyData.load());

    test('맨눈으로 보이는 별(6등급 이하) 5천여 개가 밝은 순으로 있다', () {
      expect(data.stars.length, inInclusiveRange(5000, 5100));
      expect(data.stars.first.name, 'Sirius');
      for (var i = 1; i < data.stars.length; i++) {
        expect(data.stars[i].mag, greaterThanOrEqualTo(data.stars[i - 1].mag));
      }
      expect(data.stars.last.mag, lessThanOrEqualTo(6.0));
    });

    test('좌표가 범위 안이고 시리우스·북극성 위치가 맞다', () {
      for (final s in data.stars) {
        expect(s.ra, inInclusiveRange(0, 360));
        expect(s.dec, inInclusiveRange(-90, 90));
      }
      final sirius = data.stars.firstWhere((s) => s.hip == 32349);
      expect(sirius.ra, closeTo(101.29, 0.05));
      expect(sirius.dec, closeTo(-16.72, 0.05));
      final polaris = data.stars.firstWhere((s) => s.name == 'Polaris');
      expect(polaris.dec, closeTo(89.26, 0.05));
    });

    test('IAU 별자리 88개가 모두 한국어 이름과 선을 가진다', () {
      expect(data.constellations, hasLength(88));
      for (final c in data.constellations) {
        expect(c.koreanName, endsWith('자리'), reason: c.id);
        expect(c.lines, isNotEmpty, reason: c.id);
        for (final line in c.lines) {
          expect(line.length, greaterThanOrEqualTo(2), reason: c.id);
        }
      }
      expect(data.constellation('UMa')!.koreanName, '큰곰자리');
    });
  });
}
