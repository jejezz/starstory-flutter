<!-- From jejezz/application-release-templates common/tool/readme @ conventions-v1.
     tool/readme/init_readme.py가 만든 파일입니다 — conventions/readme-guide.md 참고.
     {{TODO: …}}를 모두 채우십시오. 하나라도 남아 있으면 tool/readme/check_readme.py가 실패합니다. -->

<p align="center">
  <img src="assets/icon/app_icon.png" width="128" alt="별자리이야기 아이콘">
</p>

<h1 align="center">별자리이야기</h1>

<p align="center">
  <b>아이와 부모가 함께 읽는 별자리 이야기 앱</b> — 내 도시의 밤하늘을 보여 주고, 그리스·로마 신화와 한국 설화 21편을 한국어·영어로 읽어 줍니다. 계정, 광고, 추적이 없는 무료 오픈소스입니다.
</p>

<p align="center">
  <a href="https://github.com/jejezz/starstory-flutter/releases/latest"><img src="https://img.shields.io/github/v/release/jejezz/starstory-flutter?style=flat-square&color=4c9dff" alt="최신 릴리스"></a>
  <a href="https://github.com/jejezz/starstory-flutter/releases"><img src="https://img.shields.io/github/downloads/jejezz/starstory-flutter/total?style=flat-square&color=7c5cff" alt="다운로드"></a>
  <img src="https://img.shields.io/badge/platform-Windows%20%C2%B7%20Android-34d399?style=flat-square" alt="Windows · Android">
  <img src="https://img.shields.io/badge/built%20with-Flutter-02569b?style=flat-square" alt="Flutter">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/jejezz/starstory-flutter?style=flat-square" alt="MIT 라이선스"></a>
</p>

<p align="center">
  <a href="README.md">English</a> · <b>한국어</b>
</p>

<p align="center">
  <img src="docs/screenshots/demo.gif" width="720" alt="별자리이야기 데모: 도시를 고르고, 오늘 밤하늘에서 독수리자리를 눌러, 견우와 직녀 이야기를 읽는다">
</p>

## 기능

- **기기에서 계산하는 오늘 밤하늘** — 6등성까지 별 약 5천 개와 88개 별자리 선을, 고른 날짜·시각·도시에 맞춰 그립니다. 끌어서 둘러볼 수 있습니다. 율리우스일, 항성시, 세차, 평사 투영 계산을 Dart로 직접 하므로 인터넷 없이 됩니다.
- **하늘 위치와 이어진 이야기 21편** — 그리스·로마 신화 16편(오리온과 전갈, 페가수스와 벨레로폰, 헤라클레스와 히드라, 페르세우스, 안드로메다 …)과 한국 설화 5편(견우와 직녀, 칠성 형제, 좀생이별 …). 장면마다 짧은 글과, 이야기하는 별을 짚어 주는 하늘 화면이 함께 나옵니다.
- **이야기 낭독** — 한 번 누르면 기기의 음성(TTS)이 장면별로 읽고 페이지도 넘깁니다. 모든 이야기 끝에 별 보는 법과 배경을 담은 **부모님께** 쪽이 있습니다.
- **내 도시, 위치 권한 없이** — 나라와 도시를 드롭다운 두 개로 고릅니다(13개국 23개 도시, 남반구 포함). GPS는 묻지 않고, 이야기 속 하늘은 이야기가 말하는 때의 서울 하늘로 그립니다.
- **수집 없음** — 계정, 광고, 분석·오류 수집 SDK, 서버 전송이 없습니다. 이야기는 앱에 들어 있습니다.
- **라이트·다크, 한국어·English** — 시스템 설정을 따르거나 설정에서 고를 수 있습니다

<p align="center">
  <img src="docs/screenshots/sky-card.png" width="360" alt="서울의 오늘 밤하늘에서 독수리자리를 고른 화면(영어 UI)">
  <img src="docs/screenshots/story.png" width="360" alt="이야기 읽기 화면: 장면 글과 거문고자리 하늘(영어 UI)">
</p>

## 설치

[**Releases**](https://github.com/jejezz/starstory-flutter/releases/latest)에서 받습니다.

| OS | 파일 |
|---|---|
| Windows 10/11 (x64) | `StarStory-<버전>-windows-x64-setup.exe` |

**Windows:** 설치 프로그램에 아직 코드 서명이 없어서 SmartScreen이 "Windows의 PC 보호" 창을 띄웁니다. **추가 정보 → 실행**을 누르세요.

**Android**(8.0 이상)는 내부 테스트 중이며 Google Play에 올릴 예정입니다. 그 전에는 소스에서 빌드하세요(아래).

## 동작 방식

하늘 화면은 지도 이미지가 아니라 Dart로 만든 작은 천문 엔진입니다. 날짜·시각·위도·경도로 항성시를 구하고, 세차를 반영해 별 목록([d3-celestial](https://github.com/ofrohn/d3-celestial) 데이터)을 평사 투영으로 그립니다. 이야기는 `content/stories/<언어>/`의 Markdown이고 장면마다 하늘 지시(날짜·시각·별자리·초점 별)가 있습니다. `tool/stories/build_stories.py`가 JSON으로 만들고, 모든 장면의 초점이 그 시각에 지평선 위에 있는지 테스트가 확인합니다.

## 개발

```bash
flutter pub get
flutter run -d windows
```

Android 빌드에는 Android SDK(최소 SDK 26)가, Windows 빌드에는 "C++를 사용한 데스크톱 개발" 구성 요소가 있는 Visual Studio가 필요합니다. 이야기를 고친 뒤에는 JSON을 다시 만듭니다(Python 3).

```bash
python tool/stories/build_stories.py
flutter test
```

프로젝트 메모, 이야기 형식, "이야기 추가하는 법"은 [CLAUDE.md](CLAUDE.md)에 있습니다.

릴리스: `scripts/bump-version.sh patch` → 병합 → `vX.Y.Z` 태그. CI 방식(공개 저장소)이면 그 태그에서 `gh workflow run release-ci.yml --ref vX.Y.Z -f publish=true`가 빌드해 게시하고, 로컬 방식(비공개)이면 OS마다 `scripts/package.sh --upload vX.Y.Z`를 실행해 초안 릴리스를 게시합니다. 규칙: [application-release-templates/conventions](https://github.com/jejezz/application-release-templates/tree/main/conventions).

## 크레딧

- 글꼴: [고운돋움](https://github.com/yangheeryu/Gowun-Dodum) (SIL OFL 1.1)
- 아이콘: 이 앱을 위해 그린 그림(`tool/icon/make_glyph.py`)과 [Icons8](https://icons8.com)의 고양이 배지
- 별 데이터: [d3-celestial](https://github.com/ofrohn/d3-celestial) (BSD-3-Clause)

## 라이선스

[MIT](LICENSE) © 2026 Jongyun Ahn
