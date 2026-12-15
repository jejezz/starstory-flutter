// 관측 날짜로 세차 보정한 별·별자리 단위벡터를 미리 만들어 둔다.
// 화면이 갱신될 때마다 삼각함수를 쓰지 않으려는 것이다.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'sky_data.dart';
import 'sky_math.dart';
import 'sky_transform.dart';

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

  /// 별마다 (x, y, z) — 관측 날짜 분점의 적도 단위벡터.
  final Float64List starVectors;

  /// 별자리마다 이름표 위치 (x, y, z).
  final Float64List labelVectors;

  /// 별자리 → 꺾은선 → 점 (x, y, z 연속).
  final List<List<Float64List>> lineVectors;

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
