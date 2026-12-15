import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:star_story/sky/sky_data.dart';
import 'package:star_story/sky/sky_math.dart';
import 'package:star_story/sky/sky_scene.dart';
import 'package:star_story/sky/sky_transform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  focusViewTests();

  test('율리우스 일: J2000.0 = 2451545.0', () {
    expect(julianDate(DateTime.utc(2000, 1, 1, 12)), 2451545.0);
    expect(julianDate(DateTime.utc(1970, 1, 1)), 2440587.5);
  });

  test('그리니치 항성시: J2000.0 정오에 280.46°', () {
    expect(gmstDegrees(2451545.0), closeTo(280.46, 0.01));
  });

  test('세차: J2000 에서는 그대로, 시리우스는 27년 뒤 적경이 약 0.30° 늘어난다', () {
    final same = precess(101.29, -16.72, 2451545.0);
    expect(same.ra, closeTo(101.29, 1e-6));
    expect(same.dec, closeTo(-16.72, 1e-6));
    final later = precess(101.29, -16.72, julianDate(DateTime.utc(2026, 12, 15)));
    // 연간 (m + n·sinα·tanδ) = 0.01281 + 0.005567·0.981·(−0.3005) ≈ 0.01117°, × 26.96년.
    expect(later.ra - 101.29, closeTo(0.30, 0.01));
    // 북극성(적위 89.26°)은 세차로 적위가 0.1° 쯤 오른다 (2026년경 약 89.36°).
    final polaris = precess(37.95, 89.264, julianDate(DateTime.utc(2026, 12, 15)));
    expect(polaris.dec, closeTo(89.36, 0.05));
  });

  test('항성시와 같은 적경에 위도와 같은 적위의 별은 천정에 있다', () {
    final time = DateTime.utc(2026, 12, 15, 13);
    const o = Observer.seoul;
    final lst = localSiderealDegrees(time, o.longitude);
    final h = toHorizontal(ra: lst, dec: o.latitude, lstDegrees: lst, latitude: o.latitude);
    expect(h.altitude, closeTo(90, 1e-6));
  });

  test('북극 가까운 별의 고도는 위도와 같고 방위는 북쪽이다', () {
    final lst = localSiderealDegrees(DateTime.utc(2026, 12, 15, 13), Observer.seoul.longitude);
    final h = toHorizontal(ra: 0, dec: 90, lstDegrees: lst, latitude: 37.5665);
    expect(h.altitude, closeTo(37.5665, 1e-6));
    expect(h.azimuth < 1 || h.azimuth > 359, isTrue);
  });

  test('자오선 위의 적도 별은 정남쪽, 고도 90°−위도', () {
    final h = toHorizontal(ra: 100, dec: 0, lstDegrees: 100, latitude: 37.5665);
    expect(h.azimuth, closeTo(180, 1e-6));
    expect(h.altitude, closeTo(90 - 37.5665, 1e-6));
  });

  test('시간각 −90°의 적도 별은 정동쪽 지평선에서 뜬다', () {
    final h = toHorizontal(ra: 180, dec: 0, lstDegrees: 90, latitude: 37.5665);
    expect(h.azimuth, closeTo(90, 1e-6));
    expect(h.altitude, closeTo(0, 1e-6));
  });

  test('시간각 −30°의 적도 별은 남동쪽 (방위 약 137°)', () {
    final h = toHorizontal(ra: 120, dec: 0, lstDegrees: 90, latitude: 37.5665);
    expect(h.azimuth, closeTo(136.56, 0.05));
  });

  group('SkyTransform', () {
    SkyTransform at(double az, double alt, {double fov = 90}) => SkyTransform(
      lstDegrees: 0,
      latitude: 37.5665,
      azimuth: az,
      altitude: alt,
      fov: fov,
      size: const Size(400, 800),
    );

    test('바라보는 방향이 화면 가운데에 놓인다', () {
      final t = at(120, 35);
      expect(t.mapHorizontal(120, 35), isTrue);
      expect(t.sx, closeTo(200, 1e-6));
      expect(t.sy, closeTo(400, 1e-6));
    });

    test('북쪽을 볼 때 동쪽은 오른쪽, 위쪽 하늘은 화면 위쪽', () {
      final t = at(0, 30);
      t.mapHorizontal(20, 30);
      expect(t.sx, greaterThan(200));
      t.mapHorizontal(0, 50);
      expect(t.sy, lessThan(400));
    });

    test('남쪽을 볼 때는 동쪽이 왼쪽', () {
      final t = at(180, 30);
      t.mapHorizontal(160, 30);
      expect(t.sx, lessThan(200));
    });

    test('짧은 변의 절반이 fov/2 각도', () {
      final t = at(0, 0, fov: 60);
      t.mapHorizontal(30, 0);
      expect((t.sx - 200).abs(), closeTo(200, 2));
    });

    test('등 뒤는 투영되지 않는다', () {
      expect(at(0, 0).mapHorizontal(180, 0), isFalse);
    });
  });

  test('SkyScene.hitTest: 별자리 선 위를 누르면 그 별자리가 잡힌다', () {
    final data = SkyData.parse(
      starsJson: '{"v":1,"stars":[]}',
      starNamesJson: '{}',
      constellationsJson: '[{"id":"Tst","la":"Test","en":"Test","ko":"시험자리","ra":0,"dec":0,"lines":[[[0,0],[10,0]]]}]',
    );
    final date = DateTime.utc(2000, 1, 1, 12);
    final scene = SkyScene(data: data, date: date);
    // 적경 0~10°, 적위 0°의 선이 보이도록 LST 가 5° 인 시각, 위도 0°에서 천정 가까이를 본다.
    final t = SkyTransform(lstDegrees: 5, latitude: 0, azimuth: 0, altitude: 90, fov: 60, size: const Size(400, 400));
    expect(t.mapEq(1, 0, 0), isTrue);
    final hit = scene.hitTest(t, Offset(t.sx + 30, t.sy));
    expect(hit, isNotNull);
    expect(math.max(0, hit!), 0);
    expect(scene.hitTest(t, const Offset(5, 5)), isNull);
  });
}

void focusViewTests() {
  group('SkyScene.focusView', () {
    late SkyData data;
    late SkyScene scene;
    final time = DateTime.utc(2026, 12, 15, 13);
    setUpAll(() async {
      data = await SkyData.load();
      scene = SkyScene(data: data, date: time);
    });

    test('거문고자리를 비추면 시야 가운데 가까이에 그 별자리 이름표가 온다', () {
      final lst = localSiderealDegrees(time, Observer.seoul.longitude);
      final v = scene.focusView(
        const SkyFocus(constellations: {'Lyr'}),
        lstDegrees: lst,
        latitude: Observer.seoul.latitude,
      );
      expect(v.fov, inInclusiveRange(40, 110));
      final t = SkyTransform(
        lstDegrees: lst,
        latitude: Observer.seoul.latitude,
        azimuth: v.azimuth,
        altitude: v.altitude,
        fov: v.fov,
        size: const Size(400, 400),
      );
      final i = scene.constellationIndexById['Lyr']!;
      expect(t.mapEq(scene.labelVectors[i * 3], scene.labelVectors[i * 3 + 1], scene.labelVectors[i * 3 + 2]), isTrue);
      expect((Offset(t.sx, t.sy) - const Offset(200, 200)).distance, lessThan(120));
    });

    test('별 하나만 비추면 그 별이 정확히 가운데에 온다', () {
      final lst = localSiderealDegrees(time, Observer.seoul.longitude);
      final v = scene.focusView(
        const SkyFocus(stars: {32349}),
        lstDegrees: lst,
        latitude: Observer.seoul.latitude,
      );
      final t = SkyTransform(
        lstDegrees: lst,
        latitude: Observer.seoul.latitude,
        azimuth: v.azimuth,
        altitude: v.altitude,
        fov: v.fov,
        size: const Size(400, 400),
      );
      final i = scene.starIndexByHip[32349]!;
      t.mapEq(scene.starVectors[i * 3], scene.starVectors[i * 3 + 1], scene.starVectors[i * 3 + 2]);
      expect(t.sx, closeTo(200, 0.5));
      expect(t.sy, closeTo(200, 0.5));
    });

    test('SkyFocus 는 같은 내용이면 같다', () {
      expect(
        const SkyFocus(constellations: {'A', 'B'}, stars: {1}),
        const SkyFocus(constellations: {'B', 'A'}, stars: {1}),
      );
      expect(const SkyFocus(constellations: {'A'}) == const SkyFocus(constellations: {'B'}), isFalse);
    });
  });
}
