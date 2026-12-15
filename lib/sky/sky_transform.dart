// 한 프레임의 투영: 적도 단위벡터 → 화면 좌표.
// 별마다 삼각함수를 쓰지 않도록 회전 행렬만 곱한다. 입체각 투영(stereographic)이라
// 넓게 봐도 별자리 모양이 덜 일그러진다. 동쪽이 화면 오른쪽(북쪽을 볼 때)이다.

import 'dart:math' as math;
import 'dart:ui';

import 'sky_math.dart';

class SkyTransform {
  SkyTransform({
    required double lstDegrees,
    required this.latitude,
    required this.azimuth,
    required this.altitude,
    required this.fov,
    required this.size,
  }) {
    final lst = lstDegrees * degToRad;
    _cosL = math.cos(lst);
    _sinL = math.sin(lst);
    final phi = latitude * degToRad;
    _cosPhi = math.cos(phi);
    _sinPhi = math.sin(phi);
    final az = azimuth * degToRad;
    final alt = altitude * degToRad;
    // 화면 오른쪽 / 위쪽 / 바라보는 방향 (동·북·천정 좌표).
    _rx = math.cos(az);
    _ry = -math.sin(az);
    _ux = -math.sin(alt) * math.sin(az);
    _uy = -math.sin(alt) * math.cos(az);
    _uz = math.cos(alt);
    _cx = math.cos(alt) * math.sin(az);
    _cy = math.cos(alt) * math.cos(az);
    _cz = math.sin(alt);
    final shortSide = math.min(size.width, size.height);
    // 입체각 투영에서 중심으로부터 각거리 θ는 반지름 2·tan(θ/2)에 놓인다 — 짧은 변의 절반이 fov/2.
    scale = (shortSide / 2) / (2 * math.tan(fov * degToRad / 4));
    _centerX = size.width / 2;
    _centerY = size.height / 2;
  }

  /// 관측 지점 위도(°).
  final double latitude;

  /// 화면 가운데가 바라보는 방위·고도(°).
  final double azimuth;
  final double altitude;

  /// 화면 짧은 변이 덮는 각도(°).
  final double fov;
  final Size size;

  /// 투영 평면 1단위가 화면 몇 픽셀인지.
  late final double scale;

  late final double _cosL, _sinL, _cosPhi, _sinPhi;
  late final double _rx, _ry, _ux, _uy, _uz, _cx, _cy, _cz;
  late final double _centerX, _centerY;

  /// 마지막 [mapEq]/[mapEnu] 결과: 화면 좌표와 고도의 사인(위쪽 성분, 음수면 지평선 아래).
  double sx = 0, sy = 0, up = 0;

  /// 적도 단위벡터(관측 날짜 분점)를 투영한다. 시야 뒤쪽이면 false.
  bool mapEq(double vx, double vy, double vz) {
    final x = _cosL * vx + _sinL * vy;
    final y = -_sinL * vx + _cosL * vy;
    return mapEnu(y, -x * _sinPhi + vz * _cosPhi, x * _cosPhi + vz * _sinPhi);
  }

  /// 지평 좌표계(동, 북, 천정) 단위벡터를 투영한다.
  bool mapEnu(double e, double n, double u) {
    up = u;
    final z = e * _cx + n * _cy + u * _cz;
    if (z <= -0.5) return false;
    final x = e * _rx + n * _ry;
    final y = e * _ux + n * _uy + u * _uz;
    final k = 2 / (1 + z) * scale;
    sx = _centerX + x * k;
    sy = _centerY - y * k;
    return true;
  }

  /// 방위·고도(°)를 투영한다.
  bool mapHorizontal(double azDeg, double altDeg) {
    final az = azDeg * degToRad;
    final alt = altDeg * degToRad;
    final c = math.cos(alt);
    return mapEnu(c * math.sin(az), c * math.cos(az), math.sin(alt));
  }

  /// 손가락을 1픽셀 움직일 때 시야가 도는 각도(°), 화면 가운데 기준.
  double get degreesPerPixel => radToDeg / scale;
}
