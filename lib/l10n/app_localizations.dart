import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ko'),
  ];

  /// No description provided for @aboutTooltip.
  ///
  /// In ko, this message translates to:
  /// **'정보'**
  String get aboutTooltip;

  /// No description provided for @aboutVersion.
  ///
  /// In ko, this message translates to:
  /// **'버전 {version} (빌드 {build})'**
  String aboutVersion(String version, String build);

  /// No description provided for @aboutOpenSourceLicenses.
  ///
  /// In ko, this message translates to:
  /// **'오픈소스 라이선스'**
  String get aboutOpenSourceLicenses;

  /// No description provided for @aboutRepository.
  ///
  /// In ko, this message translates to:
  /// **'GitHub'**
  String get aboutRepository;

  /// No description provided for @commonClose.
  ///
  /// In ko, this message translates to:
  /// **'닫기'**
  String get commonClose;

  /// No description provided for @aboutMenuItem.
  ///
  /// In ko, this message translates to:
  /// **'{appName} 정보'**
  String aboutMenuItem(String appName);

  /// No description provided for @themeSystem.
  ///
  /// In ko, this message translates to:
  /// **'시스템 설정 따르기'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ko, this message translates to:
  /// **'라이트'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ko, this message translates to:
  /// **'다크'**
  String get themeDark;

  /// No description provided for @languageSystemShort.
  ///
  /// In ko, this message translates to:
  /// **'시스템'**
  String get languageSystemShort;

  /// No description provided for @settingsTooltip.
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get settingsTooltip;

  /// No description provided for @settingsTitle.
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get settingsTitle;

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In ko, this message translates to:
  /// **'외형'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsLanguage.
  ///
  /// In ko, this message translates to:
  /// **'언어'**
  String get settingsLanguage;

  /// No description provided for @settingsSectionPlace.
  ///
  /// In ko, this message translates to:
  /// **'관측 장소'**
  String get settingsSectionPlace;

  /// No description provided for @settingsPlace.
  ///
  /// In ko, this message translates to:
  /// **'하늘을 보는 곳'**
  String get settingsPlace;

  /// No description provided for @settingsPlaceNote.
  ///
  /// In ko, this message translates to:
  /// **'위치 권한은 쓰지 않아요. 고른 도시의 밤하늘이 보이고, 이야기 속 하늘은 언제나 서울 기준이에요.'**
  String get settingsPlaceNote;

  /// No description provided for @settingsMode.
  ///
  /// In ko, this message translates to:
  /// **'모드'**
  String get settingsMode;

  /// No description provided for @settingsModeSystem.
  ///
  /// In ko, this message translates to:
  /// **'시스템'**
  String get settingsModeSystem;

  /// No description provided for @settingsPalette.
  ///
  /// In ko, this message translates to:
  /// **'색 구성'**
  String get settingsPalette;

  /// No description provided for @settingsPaletteSaturn.
  ///
  /// In ko, this message translates to:
  /// **'새턴'**
  String get settingsPaletteSaturn;

  /// No description provided for @settingsPaletteTeal.
  ///
  /// In ko, this message translates to:
  /// **'청록'**
  String get settingsPaletteTeal;

  /// No description provided for @settingsPaletteAmber.
  ///
  /// In ko, this message translates to:
  /// **'호박'**
  String get settingsPaletteAmber;

  /// No description provided for @settingsPaletteRose.
  ///
  /// In ko, this message translates to:
  /// **'장미'**
  String get settingsPaletteRose;

  /// No description provided for @settingsPaletteSlate.
  ///
  /// In ko, this message translates to:
  /// **'슬레이트'**
  String get settingsPaletteSlate;

  /// No description provided for @settingsPaletteHighContrast.
  ///
  /// In ko, this message translates to:
  /// **'고대비'**
  String get settingsPaletteHighContrast;

  /// No description provided for @aboutTagline.
  ///
  /// In ko, this message translates to:
  /// **'별자리와 옛이야기를 아이와 함께 읽는 밤하늘 이야기책'**
  String get aboutTagline;

  /// No description provided for @aboutDescription.
  ///
  /// In ko, this message translates to:
  /// **'오늘 밤 하늘의 별자리를 찾아보고, 그리스·로마 신화와 우리나라 설화를 함께 읽어요. 계정도 광고도 없이 기기 안에서만 동작합니다.'**
  String get aboutDescription;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘 밤 하늘을 열어 볼까요?'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyAction.
  ///
  /// In ko, this message translates to:
  /// **'밤하늘 보기'**
  String get homeEmptyAction;

  /// No description provided for @updateCheckMenuItem.
  ///
  /// In ko, this message translates to:
  /// **'업데이트 확인'**
  String get updateCheckMenuItem;

  /// No description provided for @skyTitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘 밤 하늘'**
  String get skyTitle;

  /// No description provided for @skyDirectionNorth.
  ///
  /// In ko, this message translates to:
  /// **'북'**
  String get skyDirectionNorth;

  /// No description provided for @skyDirectionEast.
  ///
  /// In ko, this message translates to:
  /// **'동'**
  String get skyDirectionEast;

  /// No description provided for @skyDirectionSouth.
  ///
  /// In ko, this message translates to:
  /// **'남'**
  String get skyDirectionSouth;

  /// No description provided for @skyDirectionWest.
  ///
  /// In ko, this message translates to:
  /// **'서'**
  String get skyDirectionWest;

  /// No description provided for @skyPlaceSeoul.
  ///
  /// In ko, this message translates to:
  /// **'서울'**
  String get skyPlaceSeoul;

  /// No description provided for @skyObserverInfo.
  ///
  /// In ko, this message translates to:
  /// **'{place} · {time}'**
  String skyObserverInfo(String place, String time);

  /// No description provided for @skyHint.
  ///
  /// In ko, this message translates to:
  /// **'끌어서 하늘을 돌려 보고, 별자리를 눌러 보세요'**
  String get skyHint;

  /// No description provided for @skyStoryComingSoon.
  ///
  /// In ko, this message translates to:
  /// **'이 별자리의 이야기는 곧 준비돼요'**
  String get skyStoryComingSoon;

  /// No description provided for @skyLoadError.
  ///
  /// In ko, this message translates to:
  /// **'하늘 데이터를 불러오지 못했어요'**
  String get skyLoadError;

  /// No description provided for @storyRead.
  ///
  /// In ko, this message translates to:
  /// **'이야기 읽기'**
  String get storyRead;

  /// No description provided for @storyParents.
  ///
  /// In ko, this message translates to:
  /// **'부모님께'**
  String get storyParents;

  /// No description provided for @storyPrev.
  ///
  /// In ko, this message translates to:
  /// **'이전'**
  String get storyPrev;

  /// No description provided for @storyNext.
  ///
  /// In ko, this message translates to:
  /// **'다음'**
  String get storyNext;

  /// No description provided for @storyListen.
  ///
  /// In ko, this message translates to:
  /// **'이야기 들려주기'**
  String get storyListen;

  /// No description provided for @storyListenStop.
  ///
  /// In ko, this message translates to:
  /// **'멈추기'**
  String get storyListenStop;

  /// No description provided for @storyNoVoice.
  ///
  /// In ko, this message translates to:
  /// **'이 기기에 이 이야기를 읽어 줄 음성이 없어요. 기기 설정에서 음성을 내려받아 주세요.'**
  String get storyNoVoice;

  /// No description provided for @storySceneOf.
  ///
  /// In ko, this message translates to:
  /// **'{current} / {total}'**
  String storySceneOf(int current, int total);

  /// No description provided for @storyLoadError.
  ///
  /// In ko, this message translates to:
  /// **'이야기를 불러오지 못했어요'**
  String get storyLoadError;

  /// No description provided for @storySkyTime.
  ///
  /// In ko, this message translates to:
  /// **'{time}의 하늘'**
  String storySkyTime(String time);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
