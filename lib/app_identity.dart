// From jejezz/application-release-templates common/ @ conventions-v1.
//
// conventions/identity.md의 값을 앱 코드에 반영하는 유일한 곳이다.
// 모바일(Android) 전용 앱이라 macOS PRODUCT_NAME 비교 대상은 없다.

abstract final class AppIdentity {
  /// 표시 이름. 번역하지 않는다 (conventions/localization.md §2).
  static const displayName = '별자리이야기';

  static const repositoryUrl = 'https://github.com/jejezz/starstory-flutter';

  static const copyrightHolder = 'Jongyun Ahn';

  /// 첫 릴리스 연도. 해마다 바꾸지 않는다.
  static const firstReleaseYear = 2026;

  static const licenseName = 'MIT License';

  /// 256px 사본 — tool/icon/generate_icons.py가 만든다.
  static const iconAsset = 'assets/icon/app_icon.png';

  static const copyright = 'Copyright © $firstReleaseYear $copyrightHolder';
}
