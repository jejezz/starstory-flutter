// 하늘을 보는 곳(도시). 위치 권한을 쓰지 않으니 목록에서 고른다 — 좌표는 앱에 들어 있고 밖으로 나가지 않는다.
// 시각 표시는 일광절약시간이 없는 곳만 한다([utcOffsetHours] 가 null 이면 시각을 보이지 않는다).
// 하늘 계산 자체는 UTC 와 경도만 쓰므로 일광절약시간과 상관없이 맞다.

import 'sky_math.dart';

/// 나라. 도시를 고르기 전에 먼저 고른다.
class Country {
  const Country(this.code, this.ko, this.en);

  final String code;
  final String ko;
  final String en;

  String name(String languageCode) => languageCode == 'ko' ? ko : en;

  static const all = <Country>[
    Country('KR', '대한민국', 'South Korea'),
    Country('JP', '일본', 'Japan'),
    Country('CN', '중국', 'China'),
    Country('TW', '타이완', 'Taiwan'),
    Country('HK', '홍콩', 'Hong Kong'),
    Country('SG', '싱가포르', 'Singapore'),
    Country('TH', '태국', 'Thailand'),
    Country('AE', '아랍에미리트', 'United Arab Emirates'),
    Country('GB', '영국', 'United Kingdom'),
    Country('FR', '프랑스', 'France'),
    Country('US', '미국', 'United States'),
    Country('CA', '캐나다', 'Canada'),
    Country('AU', '오스트레일리아', 'Australia'),
  ];

  static Country byCode(String code) => all.firstWhere((c) => c.code == code, orElse: () => all.first);
}

class Place {
  const Place(this.id, this.country, this.ko, this.en, this.latitude, this.longitude, this.utcOffsetHours);

  final String id;

  /// [Country.code].
  final String country;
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
    Place('seoul', 'KR', '서울', 'Seoul', 37.5665, 126.9780, 9),
    Place('busan', 'KR', '부산', 'Busan', 35.1796, 129.0756, 9),
    Place('incheon', 'KR', '인천', 'Incheon', 37.4563, 126.7052, 9),
    Place('daegu', 'KR', '대구', 'Daegu', 35.8714, 128.6014, 9),
    Place('daejeon', 'KR', '대전', 'Daejeon', 36.3504, 127.3845, 9),
    Place('gwangju', 'KR', '광주', 'Gwangju', 35.1595, 126.8526, 9),
    Place('ulsan', 'KR', '울산', 'Ulsan', 35.5384, 129.3114, 9),
    Place('gangneung', 'KR', '강릉', 'Gangneung', 37.7519, 128.8761, 9),
    Place('jeju', 'KR', '제주', 'Jeju', 33.4996, 126.5312, 9),
    Place('tokyo', 'JP', '도쿄', 'Tokyo', 35.6762, 139.6503, 9),
    Place('beijing', 'CN', '베이징', 'Beijing', 39.9042, 116.4074, 8),
    Place('taipei', 'TW', '타이베이', 'Taipei', 25.0330, 121.5654, 8),
    Place('hongkong', 'HK', '홍콩', 'Hong Kong', 22.3193, 114.1694, 8),
    Place('singapore', 'SG', '싱가포르', 'Singapore', 1.3521, 103.8198, 8),
    Place('bangkok', 'TH', '방콕', 'Bangkok', 13.7563, 100.5018, 7),
    Place('dubai', 'AE', '두바이', 'Dubai', 25.2048, 55.2708, 4),
    Place('london', 'GB', '런던', 'London', 51.5074, -0.1278, null),
    Place('paris', 'FR', '파리', 'Paris', 48.8566, 2.3522, null),
    Place('newyork', 'US', '뉴욕', 'New York', 40.7128, -74.0060, null),
    Place('losangeles', 'US', '로스앤젤레스', 'Los Angeles', 34.0522, -118.2437, null),
    Place('vancouver', 'CA', '밴쿠버', 'Vancouver', 49.2827, -123.1207, null),
    Place('honolulu', 'US', '호놀룰루', 'Honolulu', 21.3069, -157.8583, -10),
    Place('sydney', 'AU', '시드니', 'Sydney', -33.8688, 151.2093, null),
  ];

  /// [country] 나라의 도시들(목록 순서).
  static List<Place> inCountry(String country) => [
    for (final p in all)
      if (p.country == country) p,
  ];

  /// 저장된 id 로 찾는다. 없거나 모르는 id 면 서울.
  static Place byId(String? id) => all.firstWhere((p) => p.id == id, orElse: () => all.first);
}
