// 관측 날짜로 세차 보정한 별·별자리 단위벡터를 미리 만들어 둔다.
// 화면이 갱신될 때마다 삼각함수를 쓰지 않으려는 것이다.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/foundation.dart' show setEquals;

import 'sky_data.dart';
import 'sky_math.dart';
import 'sky_transform.dart';

/// 이야기 장면이 하늘에서 비추는 곳: 강조할 별자리와 고리를 두를 별.
class SkyFocus {
  const SkyFocus({this.constellations = const {}, this.stars = const {}});

  final Set<String> constellations;

  /// 히파르코스 번호.
  final Set<int> stars;

  @override
  bool operator ==(Object other) =>
      other is SkyFocus && setEquals(other.constellations, constellations) && setEquals(other.stars, stars);

  @override
  int get hashCode => Object.hash(Object.hashAllUnordered(constellations), Object.hashAllUnordered(stars));
}

/// 시야 중심(방위·고도)과 시야각(°).
typedef FocusView = ({double azimuth, double altitude, double fov});

class SkyScene {
  SkyScene({required this.data, required DateTime date})
      : starVectors = Float64List(data.stars.length * 3),
        labelVectors = Float64List(data.constellations.length * 3),
        lineVectors = [] {
    final jd = julianDate(date);
    void fill(double ra, double dec, Float64List out, int at) {
      final p = precess(ra, dec, jd);
      final r = p.ra * degToRad, d = p.dec * degToRad;
      out[at] = math.cos(d) * math.cos(r);
      out[at + 1] = math.cos(d) * math.sin(r);
      out[at + 2] = math.sin(d);
    }

    for (var i = 0; i < data.stars.length; i++) {
      fill(data.stars[i].ra, data.stars[i].dec, starVectors, i * 3);
    }
    for (var i = 0; i < data.constellations.length; i++) {
      final c = data.constellations[i];
      fill(c.labelRa, c.labelDec, labelVectors, i * 3);
      final polylines = <Float64List>[];
      for (final line in c.lines) {
        final out = Float64List(line.length * 3);
        for (var j = 0; j < line.length; j++) {
          fill(line[j].ra, line[j].dec, out, j * 3);
        }
        polylines.add(out);
      }
      lineVectors.add(polylines);
    }
  }

  final SkyData data;

  late final Map<int, int> starIndexByHip = {for (var i = 0; i < data.stars.length; i++) data.stars[i].hip: i};
  late final Map<String, int> constellationIndexById = {
    for (var i = 0; i < data.constellations.length; i++) data.constellations[i].id: i,
  };

  /// 별마다 (x, y, z) — 관측 날짜 분점의 적도 단위벡터.
  final Float64List starVectors;

  /// 별자리마다 이름표 위치 (x, y, z).
  final Float64List labelVectors;

  /// 별자리 → 꺾은선 → 점 (x, y, z 연속).
  final List<List<Float64List>> lineVectors;

  /// [focus] 를 한눈에 보이게 하는 시야. 대상 점들의 방향 평균을 가운데로 두고,
  /// 가장 먼 점이 들어오도록 시야각을 정한다.
  FocusView focusView(SkyFocus focus, {required double lstDegrees, required double latitude}) {
    final lst = lstDegrees * degToRad;
    final cosL = math.cos(lst), sinL = math.sin(lst);
    final phi = latitude * degToRad;
    final cosPhi = math.cos(phi), sinPhi = math.sin(phi);
    final points = <List<double>>[];
    void add(double vx, double vy, double vz) {
      final x = cosL * vx + sinL * vy;
      final y = -sinL * vx + cosL * vy;
      points.add([y, -x * sinPhi + vz * cosPhi, x * cosPhi + vz * sinPhi]); // 동, 북, 천정
    }

    for (final id in focus.constellations) {
      final c = constellationIndexById[id];
      if (c == null) continue;
      for (final line in lineVectors[c]) {
        for (var j = 0; j < line.length; j += 3) {
          add(line[j], line[j + 1], line[j + 2]);
        }
      }
    }
    for (final hip in focus.stars) {
      final i = starIndexByHip[hip];
      if (i != null) add(starVectors[i * 3], starVectors[i * 3 + 1], starVectors[i * 3 + 2]);
    }
    if (points.isEmpty) return (azimuth: 180, altitude: 40, fov: 90);
    var e = 0.0, n = 0.0, u = 0.0;
    for (final p in points) {
      e += p[0];
      n += p[1];
      u += p[2];
    }
    final norm = math.sqrt(e * e + n * n + u * u);
    if (norm < 1e-9) return (azimuth: 180, altitude: 40, fov: 110);
    e /= norm;
    n /= norm;
    u /= norm;
    var spread = 0.0;
    for (final p in points) {
      spread = math.max(spread, math.acos((p[0] * e + p[1] * n + p[2] * u).clamp(-1.0, 1.0)));
    }
    return (
      azimuth: math.atan2(e, n) * radToDeg % 360.0,
      altitude: math.asin(u.clamp(-1.0, 1.0)) * radToDeg,
      // 가장 먼 점이 화면 가장자리 안쪽에 오도록 여유를 둔다.
      fov: (spread * radToDeg * 2 * 1.35 + 12).clamp(40.0, 110.0),
    );
  }

  /// [point] 가까이 지나는 별자리의 인덱스. 선에서 [maxDistance] 픽셀 안이거나
  /// 이름표 가까이면 그 별자리이고, 아무것도 없으면 null.
  int? hitTest(SkyTransform t, Offset point, {double maxDistance = 28}) {
    int? best;
    var bestDistance = maxDistance;
    for (var c = 0; c < lineVectors.length; c++) {
      for (final line in lineVectors[c]) {
        double? px, py;
        var pUp = 0.0;
        for (var j = 0; j < line.length; j += 3) {
          if (!t.mapEq(line[j], line[j + 1], line[j + 2])) {
            px = null;
            continue;
          }
          final x = t.sx, y = t.sy, up = t.up;
          if (px != null && py != null && (up > -0.04 || pUp > -0.04)) {
            final d = _distanceToSegment(point, px, py, x, y);
            if (d < bestDistance) {
              bestDistance = d;
              best = c;
            }
          }
          px = x;
          py = y;
          pUp = up;
        }
      }
      if (t.mapEq(labelVectors[c * 3], labelVectors[c * 3 + 1], labelVectors[c * 3 + 2]) && t.up > 0) {
        final d = (Offset(t.sx, t.sy) - point).distance;
        if (d < bestDistance) {
          bestDistance = d;
          best = c;
        }
      }
    }
    return best;
  }

  static double _distanceToSegment(Offset p, double ax, double ay, double bx, double by) {
    final dx = bx - ax, dy = by - ay;
    final len2 = dx * dx + dy * dy;
    var u = len2 == 0 ? 0.0 : ((p.dx - ax) * dx + (p.dy - ay) * dy) / len2;
    u = u.clamp(0.0, 1.0);
    final cx = ax + u * dx, cy = ay + u * dy;
    return math.sqrt((p.dx - cx) * (p.dx - cx) + (p.dy - cy) * (p.dy - cy));
  }
}
