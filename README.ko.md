<!-- From jejezz/application-release-templates common/tool/readme @ conventions-v1.
     tool/readme/init_readme.py가 만든 파일입니다 — conventions/readme-guide.md 참고.
     {{TODO: …}}를 모두 채우십시오. 하나라도 남아 있으면 tool/readme/check_readme.py가 실패합니다. -->

<p align="center">
  <img src="assets/icon/app_icon.png" width="128" alt="별자리이야기 아이콘">
</p>

<h1 align="center">별자리이야기</h1>

<p align="center">
  아이와 부모가 함께 읽는 <b>안드로이드 밤하늘 이야기책</b> — 오늘 밤 별자리를 찾고, 그 뒤의 그리스·로마 신화와 우리나라 설화를 읽습니다. 계정도 광고도 없고, 아무것도 수집하지 않습니다.
</p>

<p align="center">
  <a href="https://github.com/jejezz/starstory-flutter/releases/latest"><img src="https://img.shields.io/github/v/release/jejezz/starstory-flutter?style=flat-square&color=4c9dff" alt="최신 릴리스"></a>
  <a href="https://github.com/jejezz/starstory-flutter/releases"><img src="https://img.shields.io/github/downloads/jejezz/starstory-flutter/total?style=flat-square&color=7c5cff" alt="다운로드"></a>
  <img src="https://img.shields.io/badge/platform-Android-34d399?style=flat-square" alt="Android">
  <img src="https://img.shields.io/badge/built%20with-Flutter-02569b?style=flat-square" alt="Flutter">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/jejezz/starstory-flutter?style=flat-square" alt="MIT 라이선스"></a>
</p>

<p align="center">
  <a href="README.md">English</a> · <b>한국어</b>
</p>

<p align="center">
  <img src="docs/screenshots/demo.gif" width="720" alt="별자리이야기 데모: 오늘 밤 하늘에서 별자리를 골라 이야기를 읽는 화면">
</p>

## 기능

- **{{TODO: 기능}}** — {{TODO: 무엇을 하는지 구체적으로 (이름, 숫자, 형식)}}
- **{{TODO: 기능}}** — {{TODO: …}}
- **{{TODO: 기능}}** — {{TODO: …}}
- **라이트·다크, 한국어·English** — 시스템 설정을 따르거나 툴바에서 고를 수 있습니다

<p align="center">
  <img src="docs/screenshots/home.png" width="360" alt="{{TODO: 화면 1}}">
  <img src="docs/screenshots/detail.png" width="360" alt="{{TODO: 화면 2}}">
</p>

## 설치

{{TODO: App Store / Google Play 링크, 또는 "내부 테스트 중 — TestFlight 초대를 요청하세요".}}

## 동작 방식

{{TODO: 궁금한 사람을 위한 2~4문장 — 흥미로운 기술적 선택 한 가지. 말할 것이 없으면 이 절을 지웁니다.}}

## 개발

```bash
flutter pub get
flutter run -d <device-id>
```

{{TODO: 빌드에 더 필요한 것(네이티브 도구, 환경 변수). 구조 문서 링크: [ARCHITECTURE.md](ARCHITECTURE.md), [UI_UX.md](UI_UX.md).}}

릴리스: `scripts/bump-version.sh patch` → 병합 → `vX.Y.Z` 태그. CI 방식(공개 저장소)이면 그 태그에서 `gh workflow run release-ci.yml --ref vX.Y.Z -f publish=true`가 빌드해 게시하고, 로컬 방식(비공개)이면 OS마다 `scripts/package.sh --upload vX.Y.Z`를 실행해 초안 릴리스를 게시합니다. 규칙: [application-release-templates/conventions](https://github.com/jejezz/application-release-templates/tree/main/conventions).

## 크레딧

- 글꼴: [고운돋움](https://github.com/yangheeryu/Gowun-Dodum) (SIL OFL 1.1)
- 아이콘: [Icons8](https://icons8.com)

## 라이선스

[MIT](LICENSE) © 2026 Jongyun Ahn
