// 하늘을 보는 곳(도시). 위치 권한을 쓰지 않으니 목록에서 고른다 — 좌표는 앱에 들어 있고 밖으로 나가지 않는다.
// 시각 표시는 일광절약시간이 없는 곳만 한다([utcOffsetHours] 가 null 이면 시각을 보이지 않는다).
// 하늘 계산 자체는 UTC 와 경도만 쓰므로 일광절약시간과 상관없이 맞다.

import 'sky_math.dart';

class Place {
  const Place(this.id, this.ko, this.en, this.latitude, this.longitude, this.utcOffsetHours);

  final String id;
  final String ko;
  final String en;
  final double latitude;
  final double longitude;

  /// 표준시와 UTC 의 차이. 일광절약시간이 있는 곳은 null (시각을 보이지 않는다).
  final double? utcOffsetHours;

  String name(String languageCode) => languageCode == 'ko' ? ko : en;

  Observer get observer => Observer(latitude: latitude, longitude: longitude, utcOffsetHours: utcOffsetHours ?? 0);

  static const defaultId = 'seoul';

  static const all = <Place>[
    Place('seoul', '서울', 'Seoul', 37.5665, 126.9780, 9),
    Place('busan', '부산', 'Busan', 35.1796, 129.0756, 9),
    Place('incheon', '인천', 'Incheon', 37.4563, 126.7052, 9),
    Place('daegu', '대구', 'Daegu', 35.8714, 128.6014, 9),
    Place('daejeon', '대전', 'Daejeon', 36.3504, 127.3845, 9),
    Place('gwangju', '광주', 'Gwangju', 35.1595, 126.8526, 9),
    Place('ulsan', '울산', 'Ulsan', 35.5384, 129.3114, 9),
    Place('gangneung', '강릉', 'Gangneung', 37.7519, 128.8761, 9),
    Place('jeju', '제주', 'Jeju', 33.4996, 126.5312, 9),
    Place('tokyo', '도쿄', 'Tokyo', 35.6762, 139.6503, 9),
    Place('beijing', '베이징', 'Beijing', 39.9042, 116.4074, 8),
    Place('taipei', '타이베이', 'Taipei', 25.0330, 121.5654, 8),
    Place('hongkong', '홍콩', 'Hong Kong', 22.3193, 114.1694, 8),
    Place('singapore', '싱가포르', 'Singapore', 1.3521, 103.8198, 8),
    Place('bangkok', '방콕', 'Bangkok', 13.7563, 100.5018, 7),
    Place('dubai', '두바이', 'Dubai', 25.2048, 55.2708, 4),
    Place('london', '런던', 'London', 51.5074, -0.1278, null),
    Place('paris', '파리', 'Paris', 48.8566, 2.3522, null),
    Place('newyork', '뉴욕', 'New York', 40.7128, -74.0060, null),
    Place('losangeles', '로스앤젤레스', 'Los Angeles', 34.0522, -118.2437, null),
    Place('vancouver', '밴쿠버', 'Vancouver', 49.2827, -123.1207, null),
    Place('honolulu', '호놀룰루', 'Honolulu', 21.3069, -157.8583, -10),
    Place('sydney', '시드니', 'Sydney', -33.8688, 151.2093, null),
  ];

  /// 저장된 id 로 찾는다. 없거나 모르는 id 면 서울.
  static Place byId(String? id) => all.firstWhere((p) => p.id == id, orElse: () => all.first);
}
