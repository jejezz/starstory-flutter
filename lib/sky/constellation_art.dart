import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// 별자리 그림을 하늘에 겹쳐 그릴지. 그림 문제는 앱을 완성한 뒤 다시 정하기로 해서 끈다(도구와 자산은 남겨 둔다).
const bool showConstellationArt = false;

/// 별자리 그림 한 장. 별 위치 기준점(anchors)을 화면의 그 별들에 맞춰 놓는다.
class ConstellationArt {
  ConstellationArt({required this.id, required this.picture, required this.anchors});

  final String id;

  /// 그림 좌표(왼쪽 위가 원점)로 그려 둔 그림. SVG 일러스트 또는 옛 도판 PNG 를 그린 것.
  final ui.Picture picture;

  /// (히파르코스 번호, 그림 좌표 x, y). 그림 좌표는 viewBox 왼쪽 위가 원점이 되도록 옮겨 둔다.
  final List<({int hip, double x, double y})> anchors;

  /// 그림 좌표 -> 화면 좌표를 맞추는 닮음 변환(회전·균등 확대·이동). 점이 둘보다 적으면 null.
  /// [screen] 은 기준 별의 화면 좌표(hip -> (x, y)); 화면에 없는 별은 빠져 있다.
  static ({double a, double b, double tx, double ty})? fit(
    List<({int hip, double x, double y})> anchors,
    Map<int, ({double x, double y})> screen,
  ) {
    final z = <({double x, double y})>[], w = <({double x, double y})>[];
    for (final a in anchors) {
      final s = screen[a.hip];
      if (s == null) continue;
      z.add((x: a.x, y: a.y));
      w.add(s);
    }
    if (z.length < 2) return null;
    double zx = 0, zy = 0, wx = 0, wy = 0;
    for (var i = 0; i < z.length; i++) {
      zx += z[i].x;
      zy += z[i].y;
      wx += w[i].x;
      wy += w[i].y;
    }
    zx /= z.length;
    zy /= z.length;
    wx /= z.length;
    wy /= z.length;
    // 복소수 최소제곱: w - wm = c (z - zm),  c = a + bi
    double numR = 0, numI = 0, den = 0;
    for (var i = 0; i < z.length; i++) {
      final dx = z[i].x - zx, dy = z[i].y - zy;
      final ex = w[i].x - wx, ey = w[i].y - wy;
      numR += dx * ex + dy * ey;
      numI += dx * ey - dy * ex;
      den += dx * dx + dy * dy;
    }
    if (den == 0) return null;
    final a = numR / den, b = numI / den;
    return (a: a, b: b, tx: wx - (a * zx - b * zy), ty: wy - (b * zx + a * zy));
  }

  /// [fit] 결과를 캔버스 변환으로 적용하는 4x4 행렬(열 우선).
  static Float64List matrix(({double a, double b, double tx, double ty}) f) {
    final m = Float64List(16);
    m[0] = f.a;
    m[1] = f.b;
    m[4] = -f.b;
    m[5] = f.a;
    m[10] = 1;
    m[12] = f.tx;
    m[13] = f.ty;
    m[15] = 1;
    return m;
  }

  /// 그림의 크기(화면 픽셀)의 대략값: 확대율.
  static double scaleOf(({double a, double b, double tx, double ty}) f) => math.sqrt(f.a * f.a + f.b * f.b);
}

class ArtLibrary {
  ArtLibrary._(this._art);

  final Map<String, ConstellationArt> _art;

  ConstellationArt? operator [](String id) => _art[id];

  Iterable<String> get ids => _art.keys;

  static Future<ArtLibrary>? _shared;

  /// 이미 다 읽었으면 그 모음, 아니면 null. 화면을 다시 열 때 바로 그리기 위해 쓴다.
  static ArtLibrary? loaded;

  /// 번들된 그림을 모두 읽는다. 한 번만 읽고 앱이 끝날 때까지 들고 있는다 (화면을 다시 열 때마다 읽지 않는다).
  /// 그림 파일이 없으면 빈 모음을 돌려준다.
  static Future<ArtLibrary> load({AssetBundle? bundle}) => _shared ??= _read(bundle).then((lib) => loaded = lib);

  static Future<ArtLibrary> _read(AssetBundle? bundle) async {
    final b = bundle ?? rootBundle;
    final Map<String, dynamic> index;
    try {
      index = json.decode(await b.loadString('assets/data/art/art.json')) as Map<String, dynamic>;
    } on FlutterError {
      return ArtLibrary._({});
    }
    final defaultVb = (index['viewBox'] as List).map((e) => (e as num).toDouble()).toList();
    final art = <String, ConstellationArt>{};
    for (final e in (index['art'] as Map<String, dynamic>).entries) {
      final entry = e.value as Map<String, dynamic>;
      final vb = entry['viewBox'] == null
          ? defaultVb
          : (entry['viewBox'] as List).map((v) => (v as num).toDouble()).toList();
      final ui.Picture picture;
      if (entry['png'] == true) {
        final bytes = (await b.load('assets/art/${e.key}.png')).buffer.asUint8List();
        final codec = await ui.instantiateImageCodec(bytes);
        final image = (await codec.getNextFrame()).image;
        final rec = ui.PictureRecorder();
        ui.Canvas(rec).drawImageRect(
          image,
          ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
          ui.Rect.fromLTWH(0, 0, vb[2], vb[3]),
          ui.Paint()..filterQuality = ui.FilterQuality.medium,
        );
        picture = rec.endRecording();
      } else {
        final raw = await b.loadString('assets/art/${e.key}.svg');
        final svg =
            '<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" '
            'viewBox="${vb[0]} ${vb[1]} ${vb[2]} ${vb[3]}" width="${vb[2]}" height="${vb[3]}">$raw</svg>';
        picture = (await vg.loadPicture(SvgStringLoader(svg), null)).picture;
      }
      final anchors = [
        for (final a in (entry['anchors'] as List))
          (hip: (a[0] as num).toInt(), x: (a[1] as num).toDouble() - vb[0], y: (a[2] as num).toDouble() - vb[1]),
      ];
      art[e.key] = ConstellationArt(id: e.key, picture: picture, anchors: anchors);
    }
    return ArtLibrary._(art);
  }
}
