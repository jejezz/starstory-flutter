// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get aboutTooltip => '정보';

  @override
  String aboutVersion(String version, String build) {
    return '버전 $version (빌드 $build)';
  }

  @override
  String get aboutOpenSourceLicenses => '오픈소스 라이선스';

  @override
  String get aboutRepository => 'GitHub';

  @override
  String get commonClose => '닫기';

  @override
  String aboutMenuItem(String appName) {
    return '$appName 정보';
  }

  @override
  String get themeSystem => '시스템 설정 따르기';

  @override
  String get themeLight => '라이트';

  @override
  String get themeDark => '다크';

  @override
  String get languageSystemShort => '시스템';

  @override
  String get settingsTooltip => '설정';

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsSectionAppearance => '외형';

  @override
  String get settingsLanguage => '언어';

  @override
  String get settingsSectionPlace => '관측 장소';

  @override
  String get settingsPlace => '하늘을 보는 곳';

  @override
  String get settingsPlaceNote =>
      '위치 권한은 쓰지 않아요. 고른 도시의 밤하늘이 보이고, 이야기 속 하늘은 언제나 서울 기준이에요.';

  @override
  String get settingsMode => '모드';

  @override
  String get settingsModeSystem => '시스템';

  @override
  String get settingsPalette => '색 구성';

  @override
  String get settingsPaletteSaturn => '새턴';

  @override
  String get settingsPaletteTeal => '청록';

  @override
  String get settingsPaletteAmber => '호박';

  @override
  String get settingsPaletteRose => '장미';

  @override
  String get settingsPaletteSlate => '슬레이트';

  @override
  String get settingsPaletteHighContrast => '고대비';

  @override
  String get aboutTagline => '별자리와 옛이야기를 아이와 함께 읽는 밤하늘 이야기책';

  @override
  String get aboutDescription =>
      '오늘 밤 하늘의 별자리를 찾아보고, 그리스·로마 신화와 우리나라 설화를 함께 읽어요. 계정도 광고도 없이 기기 안에서만 동작합니다.';

  @override
  String get homeEmptyTitle => '오늘 밤 하늘을 열어 볼까요?';

  @override
  String get homeEmptyAction => '밤하늘 보기';

  @override
  String get updateCheckMenuItem => '업데이트 확인';

  @override
  String get skyTitle => '오늘 밤 하늘';

  @override
  String get skyDirectionNorth => '북';

  @override
  String get skyDirectionEast => '동';

  @override
  String get skyDirectionSouth => '남';

  @override
  String get skyDirectionWest => '서';

  @override
  String get skyPlaceSeoul => '서울';

  @override
  String skyObserverInfo(String place, String time) {
    return '$place · $time';
  }

  @override
  String get skyHint => '끌어서 하늘을 돌려 보고, 별자리를 눌러 보세요';

  @override
  String get skyStoryComingSoon => '이 별자리의 이야기는 곧 준비돼요';

  @override
  String get skyLoadError => '하늘 데이터를 불러오지 못했어요';

  @override
  String get storyRead => '이야기 읽기';

  @override
  String get storyParents => '부모님께';

  @override
  String get storyPrev => '이전';

  @override
  String get storyNext => '다음';

  @override
  String get storyListen => '이야기 들려주기';

  @override
  String get storyListenStop => '멈추기';

  @override
  String get storyNoVoice => '이 기기에 이 이야기를 읽어 줄 음성이 없어요. 기기 설정에서 음성을 내려받아 주세요.';

  @override
  String storySceneOf(int current, int total) {
    return '$current / $total';
  }

  @override
  String get storyLoadError => '이야기를 불러오지 못했어요';

  @override
  String storySkyTime(String time) {
    return '$time의 하늘';
  }
}
