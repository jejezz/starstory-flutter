릴리스·버전·패키징·정보 창·아이콘·라이선스·UI/UX·글꼴·언어·테마는
https://github.com/jejezz/application-release-templates/tree/main/conventions
규약을 따른다. 이 앱에 적용된 규약 버전: conventions-v1 (Android와 Windows를 지원한다. macOS·Linux·iOS 항목과 앱 안 업데이트는 해당 없음)

릴리스(버전·태그·업로드·게시)는 사용자가 Daylight Taskbench에서 한다.
시키지 않는 한 하지 않는다.

## 이 앱

- **별자리이야기** (`art.zoomon.starstory`, 패키지 `star_story`): 아이와 부모가 함께 읽는 별자리 이야기 앱. Android(폰)와 Windows(데스크톱)에서 동작한다.
  별자리 + 그리스·로마 신화 + 우리나라 설화. 한국어 기본, 영어 병행.
- **수집 없음(변경 금지 원칙)**: 계정, 광고, 분석·크래시 SDK, 서버 전송을 두지 않는다. 모든 것이 기기 안에서 동작한다.
  위치는 쓰더라도 기기 안에서만 계산하고, 권한은 대략적 위치(coarse)만 요청한다. 새 SDK를 넣기 전에 이 원칙을 먼저 확인한다.
- **카메라·ARCore 미사용**: 하늘은 위치·시각으로 계산해 직접 그린다. 폰을 들어 보는 모드는 나중에 센서(회전 벡터)만으로 추가한다.
- 콘텐츠(이야기 문장)는 직접 쓴다. 출간된 번역·각색본의 문장과 그림은 가져오지 않는다. 한국 별자리·설화는 근거 출처를 남긴다.
- 아이콘 소품은 직접 그린 "별과 펼친 책" 글리프다(`python tool/icon/make_glyph.py` → `assets/icon/source_glyph.png`). 판 hue는 356°로 고정(해시값 332°는 allwinner-phoenix 336°와 겹침). 다시 만들 때: `python tool/icon/generate_icons.py tool/icon/icons8-grinning-cat-1024.png` (유료 고양이 원본은 gitignore, 커밋 금지). Icons8 글리프로 바꾸려면 `source_glyph.png`만 교체하고 같은 명령을 실행한다.
- README 스크린샷·데모는 영어 UI로 Windows 앱 창을 캡처해 `tool/readme/frame.py`로 다듬었다(창 바깥 투명 테두리 8px는 미리 잘라낸다). `docs/screenshots/raw/`에 원본이 있다.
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

## 이야기 콘텐츠

- 원고는 `content/stories/<언어>/*.md`에 쓰고(담담한 서술체, 한 사람 목소리 낭독용), `python3 tool/stories/build_stories.py`가
  `assets/stories/<언어>/*.json`과 `index.json`을 만든다. JSON은 직접 고치지 않는다. 별자리 약호·별 번호가 하늘 데이터에 없으면 변환이 멈춘다.
- 이야기마다 `- 하늘 때: 01-15 22:00`(월-일 시:분, 서울 현지)으로 별자리가 잘 보이는 때를 정한다. 장면이 다른 계절의 별자리를 비추면 그 줄에 `; 때=07-15 22:00`을 붙인다. 테스트가 모든 장면의 시야 중심이 지평선 위(고도 5° 초과)인지 검사한다.
- 장면마다 `▸하늘: 별자리=Per,And; 별=14576; 설명=...` 한 줄로 하늘 화면이 비출 곳을 정한다. 이야기 글이 바뀌면 `- 판:` 번호를 올린다.
- 낭독 규칙(테스트가 검사): 장면 본문에 따옴표 대사, 괄호, 영문을 쓰지 않는다. 말은 "~라고 말했습니다"로 옮긴다. 부모님 칸은 낭독 대상이 아니라 예외.
- 이야기는 앱에 내장한다. 서버는 두지 않는다. 나중에 새 판을 받더라도 정적 호스팅의 `index.json`에서 `rev`만 비교하고, 아무것도 보내지 않으며, 내장 이야기는 접속 없이 항상 열려야 한다.
- 화면: 별자리 카드 → `StoryScreen`(위 하늘, 아래 장면 글, 마지막 쪽 부모님 칸). 코드는 `lib/stories/`.

## Windows (데스크톱)
- `windows/` 플랫폼이 있다. 위치 정보를 쓰지 않으므로(서울 고정) 하늘 계산·그리기·이야기 화면은 폰과 같은 코드다.
- 데스크톱 조작: 마우스 끌기=시야 회전, 휠=확대·축소, 방향키=회전(이야기 화면에서는 좌우=장면 넘기기), `+`/`-`=확대·축소.
- 이야기 화면은 너비 900 이상이면 하늘(왼쪽)과 글(오른쪽)로 나눈다.
- 설치 파일은 `installer/windows/app.iss`(Inno Setup), 릴리스는 `.github/workflows/release-windows.yml`(공개 저장소 = CI 방식). 안드로이드와 같은 `vX.Y.Z` 태그 하나를 쓰고, 태그를 푸시하면 안드로이드(Play 내부 테스트)와 Windows(GitHub Release에 설치 파일 + SHA256SUMS)가 함께 돈다. `-rc` 같은 접미사가 붙으면 Windows 릴리스는 프리릴리스가 된다. 직접 실행(workflow_dispatch)은 publish=false면 빌드 확인만 한다. 릴리스와 태그는 사용자의 몫이다.
- `windows/runner/flutter_window.cpp`의 자동 `Show()`는 지웠다(창은 main.dart가 위치를 잡은 뒤 보인다).
- macOS는 이 PC에서 빌드할 수 없어 아직 추가하지 않았다.

## 별자리 그림
- 선만으로는 아이들이 형태를 떠올리기 어려워서, 이야기에 나오는 별자리(17개)마다 단순한 동화풍 일러스트를 선·별 아래에 깐다. 이야기 장면에서는 그 장면의 별자리, 하늘 화면에서는 눌러서 고른 별자리에 서서히 나타난다.
- 원본은 `content/art/<id>.svg` (svg 루트 없는 조각, 좌표계는 `tool/art/make_tasks.py` 의 차트 공간: viewBox -38 -26 76 52, 동쪽이 왼쪽). `python3 tool/art/build_art.py` 가 `assets/art/` 와 기준 별 좌표 `assets/data/art/art.json` 을 만든다. 그림이 없는 별자리는 그냥 선만 그린다.
- 앱은 기준 별(anchors)들이 화면에서 있는 곳에 맞춰 그림을 회전·확대·이동한다(`lib/sky/constellation_art.dart`, 닮음 변환 최소제곱). 렌더링은 `flutter_svg`.
- 그림 규칙(flutter_svg 호환): `<g> <path> <ellipse> <circle> <rect> <polygon> <polyline> <defs> <use> 그라디언트`, fill/stroke/opacity/transform 만. style·filter·mask·clipPath·text·image·외부 참조 금지. 배경색으로 덮지 않고, 몸 전체를 `<g opacity>` 한 겹에 넣어 반투명으로 고르게 하며 테두리는 그 안에서 맨 아래 층으로 그린다.
- 새 별자리 그림 만들기: `python3 tool/art/make_tasks.py <작업폴더> <id...>` 로 별 좌표(task.json)와 `render.py` 를 만들고, 그린 조각을 `render.py <폴더> 조각.svg out.png` 로 별 위에 얹어 보며 다듬는다. 이번 17개는 Opus 모델로 그렸다(모두 직접 그린 그림이라 외부 저작권 없음).
- **지금은 그림을 끈다**(`showConstellationArt = false`, `constellation_art.dart`). 앱을 완성한 뒤 그림 문제를 다시 정한다. 후보: 하늘과 떼어 카드에 보여 주기, 선을 이어 가는 애니메이션, 생성 AI·외주 그림. 큰곰·사자·페가수스는 옛 도판(Urania's Mirror, 퍼블릭 도메인)을 `tool/art/plate.py` 로 변환해 시험했다.
- 이야기에 나오는 별자리에 그림이 없으면 `test/constellation_art_test.dart` 가 실패한다.

## 낭독(TTS)
- `lib/stories/narrator.dart`: `Narrator` 인터페이스와 `DeviceNarrator`(flutter_tts, 기기 음성, ko-KR, 속도 0.45). 글을 밖으로 보내지 않는다. 시험에서는 가짜를 끼운다(`test/narration_test.dart`).
- 이야기 화면 아래 줄의 재생 단추: 현재 장면부터 제목·문단을 차례로 읽고 장면을 자동으로 넘긴다. 부모님 칸은 읽지 않는다. 직접 넘기면 그 장면부터 다시 읽는다.
- 안드로이드는 `<queries>` 에 `TTS_SERVICE` 가 있어야 음성 엔진이 보인다(매니페스트에 넣어 둠).

## 영어 이야기
- `content/stories/en/*.md` (한국어와 같은 id·장면 수·하늘 표기, 문장만 영어). `build_stories.py` 가 `assets/stories/en/` 를 만들고 JSON 에 `lang` 을 넣는다. 부모님 칸 제목은 `## For parents`.
- 앱은 화면 언어(`Localizations.localeOf`)로 이야기를 읽고, 없는 언어는 한국어로 대신한다. 낭독 음성은 이야기의 `lang` 으로 고른다(ko-KR / en-US).
- 영어 원고는 한국어 원고를 번역한 것이다(고유 신화·설화의 영어 표기). 출시 전 영어 원어민 검수가 필요하다.

## 도시 선택
- `lib/sky/place.dart`: 나라 13곳(`Country`)과 도시 23곳(`Place`, 좌표 내장, 위치 권한·네트워크 없음). 메인 화면의 `PlacePicker`(`lib/sky/place_picker.dart`, 나라→도시 드롭다운)에서 고르고 `AppSettings.place`(키 `place_id`)에 저장한다. 설정 창에는 두지 않는다. 하늘 화면(`SkyScreen`)만 고른 도시를 쓴다.
- 이야기 속 하늘은 언제나 서울 기준(`Observer.seoul`) — 이야기의 하늘 때와 별자리 가시성 시험이 서울 기준이다.
- 일광절약시간이 있는 도시는 `utcOffsetHours` 가 null 이라 현지 시각을 적지 않고 날짜만 적는다(시간대 데이터베이스를 넣지 않았다).

## 이야기 추가 방법
- 이야기는 한국어(`content/stories/ko`)와 영어(`content/stories/en`) 쌍으로 쓴다. 하늘 가시성은 `PYTHONIOENCODING=utf-8 python tool/stories/sky_check.py alt "MM-DD HH:MM" <별자리...>` 로 먼저 본다(서울 기준, 15도 이상 권장). `star <이름>` 으로 별 번호, `ids` 로 별자리 약호를 찾는다.
- 현재 21편(서양 16, 한국 5). 새 원고는 구전·신화 출처 확인이 끝나지 않았다(원고 끝 `초안 메모` 참고). 출시 전 검수 필요: 좀생이별 속담의 지역별 차이, 닻별·칠성 이본, 영어 원어민 검수.

## 제목 표시줄과 앱 바

- 공통 규약 `conventions/title-bar.md` 적용(2026-12-30). OS가 그리는 제목 표시줄을 바로 아래 앱 바와 같은 색으로 잇고, 창 테두리는 구분선 색을 그 위에 섞어 그린다(`lib/window/title_bar_style.dart`, `windows/runner/title_bar.*`). 제목은 숨기고 첫 화면 앱 바에 아이콘과 앱 이름을 둔다(`lib/window/app_bar_title.dart`). 별 하늘 화면(`SkyScreen`)이 보이는 동안에는 그 바탕색으로 바꿨다가 되돌린다. `FocusTint`는 다시 넣지 않는다.
