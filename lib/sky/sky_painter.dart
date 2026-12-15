// 밤하늘 그리기: 배경, 지평선과 동서남북, 별자리 선, 별, 별자리 이름.
// 하늘은 테마와 관계없이 항상 어둡게 그린다 (밤 시력 보호 — 흰 화면을 피한다).

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals, setEquals;
import 'package:flutter/widgets.dart';

import 'constellation_art.dart';
import 'sky_math.dart';
import 'sky_scene.dart';
import 'sky_transform.dart';

/// B−V 색지수 → 별 색 (푸른 흰색 → 흰색 → 노랑 → 주황).
Color starColor(double bv) {
  const stops = <(double, Color)>[
    (-0.3, Color(0xFF9BB0FF)),
    (0.0, Color(0xFFFFFFFF)),
    (0.6, Color(0xFFFFF1B8)),
    (1.0, Color(0xFFFFD08A)),
    (1.6, Color(0xFFFFA070)),
  ];
  if (bv <= stops.first.$1) return stops.first.$2;
  for (var i = 1; i < stops.length; i++) {
    if (bv <= stops[i].$1) {
      final (b0, c0) = stops[i - 1];
      final (b1, c1) = stops[i];
      return Color.lerp(c0, c1, (bv - b0) / (b1 - b0))!;
    }
  }
  return stops.last.$2;
}

class SkyPainter extends CustomPainter {
  SkyPainter({
    required this.scene,
    required this.time,
    required this.observer,
    required this.azimuth,
    required this.altitude,
    required this.fov,
    required this.constellationLabels,
    required this.selectedLabel,
    required this.directionLabels,
    this.highlighted = const {},
    this.markedStars = const [],
    this.showBelowHorizon = false,
    this.maxMagnitude = 6.0,
    this.art,
    this.artIds = const [],
    this.artAlpha = 1,
  });

  final SkyScene scene;
  final DateTime time;
  final Observer observer;
  final double azimuth;
  final double altitude;
  final double fov;

  /// 별자리마다 이름표(배치 끝난 TextPainter). 인덱스는 `scene.data.constellations`와 같다.
  final List<TextPainter> constellationLabels;
  final List<TextPainter> selectedLabel;

  /// 북·동·남·서 순서.
  final List<TextPainter> directionLabels;

  /// 강조할 별자리 인덱스들 (선택한 별자리, 또는 이야기 장면이 가리키는 별자리).
  final Set<int> highlighted;

  /// 고리로 표시할 별의 인덱스(`scene.data.stars` 기준).
  final List<int> markedStars;

  /// 지평선 아래도 그린다. 이야기 화면에서 그 장면의 별자리가 지금 하늘에 없어도 보이게 한다.
  final bool showBelowHorizon;
  final double maxMagnitude;

  /// 별자리 그림 모음과, 지금 보여 줄 그림들의 별자리 id, 나타남 정도(0~1).
  final ArtLibrary? art;
  final List<String> artIds;
  final double artAlpha;

  static const _sky = [Color(0xFF050A1A), Color(0xFF0B1636)];
  static const _accent = Color(0xFFFFC857);

  @override
  void paint(Canvas canvas, Size size) {
    final lst = localSiderealDegrees(time, observer.longitude);
    final t = SkyTransform(
      lstDegrees: lst,
      latitude: observer.latitude,
      azimuth: azimuth,
      altitude: altitude,
      fov: fov,
      size: size,
    );
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _sky,
        ).createShader(rect),
    );
    canvas.clipRect(rect);

    _paintHorizon(canvas, t, size);
    _paintArt(canvas, t);
    _paintLines(canvas, t, selected: false);
    if (highlighted.isNotEmpty) _paintLines(canvas, t, selected: true);
    _paintStars(canvas, t, size);
    _paintMarkers(canvas, t);
    _paintLabels(canvas, t);
  }

  /// 별자리 그림을 선·별 아래에 깐다. 기준 별들이 화면에서 있는 곳에 맞춰 회전·확대해 놓는다.
  void _paintArt(Canvas canvas, SkyTransform t) {
    final lib = art;
    if (lib == null || artIds.isEmpty || artAlpha <= 0) return;
    for (final id in artIds) {
      final a = lib[id];
      if (a == null) continue;
      final screen = <int, ({double x, double y})>{};
      for (final anchor in a.anchors) {
        final i = scene.starIndexByHip[anchor.hip];
        if (i == null) continue;
        final v = scene.starVectors;
        if (t.mapEq(v[i * 3], v[i * 3 + 1], v[i * 3 + 2])) screen[anchor.hip] = (x: t.sx, y: t.sy);
      }
      final f = ConstellationArt.fit(a.anchors, screen);
      if (f == null) continue;
      canvas.saveLayer(null, Paint()..color = Color.fromRGBO(255, 255, 255, artAlpha));
      canvas.transform(ConstellationArt.matrix(f));
      canvas.drawPicture(a.picture);
      canvas.restore();
    }
  }

  void _paintHorizon(Canvas canvas, SkyTransform t, Size size) {
    final path = Path();
    var pen = false;
    for (var az = 0; az <= 360; az += 3) {
      if (t.mapHorizontal(az.toDouble(), 0)) {
        pen ? path.lineTo(t.sx, t.sy) : path.moveTo(t.sx, t.sy);
        pen = true;
      } else {
        pen = false;
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0x66FFFFFF),
    );
    for (var i = 0; i < 4; i++) {
      if (!t.mapHorizontal(i * 90.0, 4)) continue;
      final label = directionLabels[i];
      if (t.sx < -40 || t.sx > size.width + 40 || t.sy < -40 || t.sy > size.height + 40) continue;
      label.paint(canvas, Offset(t.sx - label.width / 2, t.sy - label.height));
    }
  }

  void _paintLines(Canvas canvas, SkyTransform t, {required bool selected}) {
    final path = Path();
    final constellations = scene.lineVectors;
    for (var c = 0; c < constellations.length; c++) {
      if (selected != highlighted.contains(c)) continue;
      for (final line in constellations[c]) {
        double? px, py;
        var pUp = 0.0;
        for (var j = 0; j < line.length; j += 3) {
          if (!t.mapEq(line[j], line[j + 1], line[j + 2])) {
            px = null;
            continue;
          }
          if (px != null && py != null && (showBelowHorizon || t.up > -0.04 || pUp > -0.04)) {
            path.moveTo(px, py);
            path.lineTo(t.sx, t.sy);
          }
          px = t.sx;
          py = t.sy;
          pUp = t.up;
        }
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = selected ? 2.6 : 1.1
        ..color = selected ? _accent : const Color(0x558FB4FF),
    );
  }

  void _paintStars(Canvas canvas, SkyTransform t, Size size) {
    final stars = scene.data.stars;
    final v = scene.starVectors;
    final paint = Paint();
    final glow = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    // 확대하면 별을 조금 크게 — 보기 편하게 완만하게.
    final zoom = math.pow(90 / fov, 0.35).toDouble();
    for (var i = 0; i < stars.length; i++) {
      final star = stars[i];
      if (star.mag > maxMagnitude) break; // 밝은 순으로 정렬돼 있다.
      if (!t.mapEq(v[i * 3], v[i * 3 + 1], v[i * 3 + 2]) || (t.up < 0 && !showBelowHorizon)) continue;
      if (t.sx < -12 || t.sx > size.width + 12 || t.sy < -12 || t.sy > size.height + 12) continue;
      final bright = (6.6 - star.mag).clamp(0.0, 8.0);
      final radius = (0.55 + bright * 0.36) * zoom;
      final alpha = (0.35 + bright * 0.11).clamp(0.0, 1.0);
      final color = starColor(star.bv);
      if (star.mag < 2.0) {
        glow.color = color.withValues(alpha: 0.30);
        canvas.drawCircle(Offset(t.sx, t.sy), radius * 2.6, glow);
      }
      paint.color = color.withValues(alpha: alpha);
      canvas.drawCircle(Offset(t.sx, t.sy), radius, paint);
    }
  }

  void _paintMarkers(Canvas canvas, SkyTransform t) {
    if (markedStars.isEmpty) return;
    final v = scene.starVectors;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = _accent;
    for (final i in markedStars) {
      if (!t.mapEq(v[i * 3], v[i * 3 + 1], v[i * 3 + 2])) continue;
      canvas.drawCircle(Offset(t.sx, t.sy), 15, ring);
    }
  }

  void _paintLabels(Canvas canvas, SkyTransform t) {
    final v = scene.labelVectors;
    for (var c = 0; c < constellationLabels.length; c++) {
      if (!t.mapEq(v[c * 3], v[c * 3 + 1], v[c * 3 + 2]) || (t.up < 0.03 && !showBelowHorizon)) continue;
      final label = highlighted.contains(c) ? selectedLabel[c] : constellationLabels[c];
      label.paint(canvas, Offset(t.sx - label.width / 2, t.sy - label.height / 2));
    }
  }

  @override
  bool shouldRepaint(SkyPainter old) =>
      old.scene != scene ||
      old.time != time ||
      old.azimuth != azimuth ||
      old.altitude != altitude ||
      old.fov != fov ||
      !setEquals(old.highlighted, highlighted) ||
      !listEquals(old.markedStars, markedStars) ||
      old.showBelowHorizon != showBelowHorizon ||
      old.art != art ||
      old.artAlpha != artAlpha ||
      !listEquals(old.artIds, artIds) ||
      old.constellationLabels != constellationLabels ||
      old.directionLabels != directionLabels;
}
