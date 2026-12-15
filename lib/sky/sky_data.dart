// 하늘 데이터: 별 카탈로그, 별 이름, 별자리(선·이름).
// assets/data/*.json 은 tool/stars/build_star_data.py 가 만든다 — 직접 고치지 않는다.
// 좌표는 모두 적도 좌표(적경 RA, 적위 Dec), 단위는 도(°), 분점 J2000.

import 'dart:convert';

import 'package:flutter/services.dart';

/// 하늘의 한 점 (적경, 적위 — 도).
typedef SkyPoint = ({double ra, double dec});

class Star {
  const Star({
    required this.hip,
    required this.ra,
    required this.dec,
    required this.mag,
    required this.bv,
    this.name,
  });

  /// 히파르코스 카탈로그 번호.
  final int hip;
  final double ra;
  final double dec;

  /// 겉보기 등급 (작을수록 밝다, 시리우스 약 −1.4).
  final double mag;

  /// B−V 색지수 (푸른 별 음수, 붉은 별 1 이상). 모르면 0.
  final double bv;

  /// IAU 고유 이름(영문). 없으면 null.
  final String? name;
}

class Constellation {
  const Constellation({
    required this.id,
    required this.latinName,
    required this.englishName,
    required this.koreanName,
    required this.labelRa,
    required this.labelDec,
    required this.lines,
  });

  /// IAU 3글자 약호 (예: `Ori`).
  final String id;
  final String latinName;
  final String englishName;
  final String koreanName;

  /// 이름표를 놓을 위치.
  final double labelRa;
  final double labelDec;

  /// 별자리 선. 이어진 꺾은선 여러 개.
  final List<List<SkyPoint>> lines;
}

class SkyData {
  const SkyData({required this.stars, required this.constellations});

  /// 밝은 별부터 어두운 별 순.
  final List<Star> stars;
  final List<Constellation> constellations;

  static const starsAsset = 'assets/data/stars.json';
  static const starNamesAsset = 'assets/data/star_names.json';
  static const constellationsAsset = 'assets/data/constellations.json';

  static Future<SkyData> load([AssetBundle? bundle]) async {
    final b = bundle ?? rootBundle;
    final texts = await Future.wait([
      b.loadString(starsAsset),
      b.loadString(starNamesAsset),
      b.loadString(constellationsAsset),
    ]);
    return SkyData.parse(starsJson: texts[0], starNamesJson: texts[1], constellationsJson: texts[2]);
  }

  factory SkyData.parse({
    required String starsJson,
    required String starNamesJson,
    required String constellationsJson,
  }) {
    final names = (jsonDecode(starNamesJson) as Map<String, dynamic>).cast<String, String>();
    final starRows = (jsonDecode(starsJson) as Map<String, dynamic>)['stars'] as List<dynamic>;
    final stars = [
      for (final row in starRows.cast<List<dynamic>>())
        Star(
          hip: (row[0] as num).toInt(),
          ra: (row[1] as num).toDouble(),
          dec: (row[2] as num).toDouble(),
          mag: (row[3] as num).toDouble(),
          bv: (row[4] as num).toDouble(),
          name: names['${row[0]}'],
        ),
    ];
    final constellations = [
      for (final c in (jsonDecode(constellationsJson) as List<dynamic>).cast<Map<String, dynamic>>())
        Constellation(
          id: c['id'] as String,
          latinName: c['la'] as String,
          englishName: c['en'] as String,
          koreanName: c['ko'] as String,
          labelRa: (c['ra'] as num).toDouble(),
          labelDec: (c['dec'] as num).toDouble(),
          lines: [
            for (final part in (c['lines'] as List<dynamic>).cast<List<dynamic>>())
              [
                for (final p in part.cast<List<dynamic>>())
                  (ra: (p[0] as num).toDouble(), dec: (p[1] as num).toDouble()),
              ],
          ],
        ),
    ];
    return SkyData(stars: stars, constellations: constellations);
  }

  Constellation? constellation(String id) {
    for (final c in constellations) {
      if (c.id == id) return c;
    }
    return null;
  }
}
