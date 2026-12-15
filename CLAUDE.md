릴리스·버전·패키징·정보 창·아이콘·라이선스·UI/UX·글꼴·언어·테마는
https://github.com/jejezz/application-release-templates/tree/main/conventions
규약을 따른다. 이 앱에 적용된 규약 버전: conventions-v1 (모바일 전용: macOS·Windows·Linux·iOS 항목과 앱 안 업데이트는 해당 없음)

릴리스(버전·태그·업로드·게시)는 사용자가 Daylight Taskbench에서 한다.
시키지 않는 한 하지 않는다.

## 이 앱

- **별자리이야기** (`art.zoomon.starstory`, 패키지 `star_story`): 아이와 부모가 함께 읽는 안드로이드 전용 별자리 이야기 앱.
  별자리 + 그리스·로마 신화 + 우리나라 설화. 한국어 기본, 영어 병행.
- **수집 없음(변경 금지 원칙)**: 계정, 광고, 분석·크래시 SDK, 서버 전송을 두지 않는다. 모든 것이 기기 안에서 동작한다.
  위치는 쓰더라도 기기 안에서만 계산하고, 권한은 대략적 위치(coarse)만 요청한다. 새 SDK를 넣기 전에 이 원칙을 먼저 확인한다.
- **카메라·ARCore 미사용**: 하늘은 위치·시각으로 계산해 직접 그린다. 폰을 들어 보는 모드는 나중에 센서(회전 벡터)만으로 추가한다.
- 콘텐츠(이야기 문장)는 직접 쓴다. 출간된 번역·각색본의 문장과 그림은 가져오지 않는다. 한국 별자리·설화는 근거 출처를 남긴다.
- 아이콘은 임시 별 글리프다 (`assets/icon/source_glyph.png`). Icons8 글리프로 교체 예정.
- `tool/icon/icons8-grinning-cat-1024.png`는 유료 원본이라 커밋하지 않는다(.gitignore).

## 하늘 데이터

- `assets/data/{stars,star_names,constellations}.json`은 `python3 tool/stars/build_star_data.py`가 만든다(직접 고치지 않는다).
  원본은 d3-celestial(BSD-3, 커밋 고정)의 XHIP/히파르코스 별 5,044개(6등급 이하), IAU 별 이름과 88개 별자리 선.
  Stellarium의 코드·데이터는 GPL이라 가져오지 않는다.
- 로딩은 `lib/sky/sky_data.dart`(`SkyData.load()`). 좌표는 적경·적위(도), J2000.

## 하늘 화면

- `lib/sky/`: `sky_math.dart`(항성시·세차·방위고도) → `sky_scene.dart`(세차 보정한 단위벡터, 별자리 누르기 판정) →
  `sky_transform.dart`(입체각 투영, 동쪽이 오른쪽) → `sky_painter.dart`(그리기) → `sky_screen.dart`(끌기·핀치·카드).
- 관측 지점은 위치 권한 없이 `Observer.seoul` 고정이다. 도시 선택은 아직 없다 — 넣을 때도 기기 안에서만 저장한다.
- 하늘은 테마와 상관없이 항상 어둡게 그린다(밤 시력 보호).
