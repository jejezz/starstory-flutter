// 하늘 계산: 시각 → 항성시, 세차, 적도좌표 → 방위·고도.
// 좌표 단위는 모두 도(°). 별 데이터는 J2000 분점이라 관측 날짜로 세차 보정을 한다.

import 'dart:math' as math;

const double degToRad = math.pi / 180;
const double radToDeg = 180 / math.pi;

/// 관측 지점. 위도는 북쪽이 +, 경도는 동쪽이 +.
class Observer {
  const Observer({required this.latitude, required this.longitude, this.utcOffsetHours = 0});

  final double latitude;
  final double longitude;

  /// 현지 시각과 UTC의 차이(시간). 이야기가 정한 "현지 시각"을 UTC로 바꿀 때 쓴다.
  final double utcOffsetHours;

  /// 위치 권한 없이 쓰는 기본값 (서울).
  static const seoul = Observer(latitude: 37.5665, longitude: 126.9780, utcOffsetHours: 9);
}

/// UTC 시각의 율리우스 일. J2000.0 = 2451545.0.
double julianDate(DateTime time) => time.toUtc().millisecondsSinceEpoch / 86400000.0 + 2440587.5;

/// 그리니치 평균 항성시 (0~360°).
double gmstDegrees(double jd) {
  final d = jd - 2451545.0;
  final t = d / 36525.0;
  return (280.46061837 + 360.98564736629 * d + 0.000387933 * t * t - t * t * t / 38710000.0) % 360.0;
}

/// 지방 항성시 (0~360°): 이 시각 이 경도에서 정남쪽 자오선을 지나는 적경.
double localSiderealDegrees(DateTime time, double longitude) => (gmstDegrees(julianDate(time)) + longitude) % 360.0;

/// J2000 적도좌표를 [jd] 날짜의 분점으로 옮긴다 (IAU 1976 세차).
({double ra, double dec}) precess(double raDeg, double decDeg, double jd) {
  final t = (jd - 2451545.0) / 36525.0;
  const arcsec = degToRad / 3600.0;
  final zeta = (2306.2181 * t + 0.30188 * t * t + 0.017998 * t * t * t) * arcsec;
  final z = (2306.2181 * t + 1.09468 * t * t + 0.018203 * t * t * t) * arcsec;
  final theta = (2004.3109 * t - 0.42665 * t * t - 0.041833 * t * t * t) * arcsec;
  final ra = raDeg * degToRad;
  final dec = decDeg * degToRad;
  final a = math.cos(dec) * math.sin(ra + zeta);
  final b = math.cos(theta) * math.cos(dec) * math.cos(ra + zeta) - math.sin(theta) * math.sin(dec);
  final c = math.sin(theta) * math.cos(dec) * math.cos(ra + zeta) + math.cos(theta) * math.sin(dec);
  return (ra: (math.atan2(a, b) + z) * radToDeg % 360.0, dec: math.asin(c.clamp(-1.0, 1.0)) * radToDeg);
}

/// 방위(북=0°, 동=90°)와 고도(지평선=0°, 천정=90°).
typedef Horizontal = ({double azimuth, double altitude});

/// 적도좌표(관측 날짜 기준)를 이 시각·이 지점의 방위·고도로 바꾼다.
Horizontal toHorizontal({
  required double ra,
  required double dec,
  required double lstDegrees,
  required double latitude,
}) {
  final ha = (lstDegrees - ra) * degToRad;
  final d = dec * degToRad;
  final phi = latitude * degToRad;
  final sinAlt = math.sin(d) * math.sin(phi) + math.cos(d) * math.cos(phi) * math.cos(ha);
  final y = -math.cos(d) * math.sin(ha);
  final x = math.sin(d) * math.cos(phi) - math.cos(d) * math.sin(phi) * math.cos(ha);
  return (
    azimuth: math.atan2(y, x) * radToDeg % 360.0,
    altitude: math.asin(sinAlt.clamp(-1.0, 1.0)) * radToDeg,
  );
}

/// "월-일 시:분" (관측지 현지 시각)을 [year]년의 UTC 시각으로 바꾼다. 형식이 틀리면 null.
DateTime? parseSkyTime(String? text, {required int year, required Observer observer}) {
  if (text == null) return null;
  final m = RegExp(r'^(\d\d)-(\d\d) (\d\d):(\d\d)$').firstMatch(text);
  if (m == null) return null;
  final local = DateTime.utc(year, int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!), int.parse(m[4]!));
  return local.subtract(Duration(minutes: (observer.utcOffsetHours * 60).round()));
}
