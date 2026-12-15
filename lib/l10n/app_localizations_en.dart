// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get aboutTooltip => 'About';

  @override
  String aboutVersion(String version, String build) {
    return 'Version $version (build $build)';
  }

  @override
  String get aboutOpenSourceLicenses => 'Open Source Licenses';

  @override
  String get aboutRepository => 'GitHub';

  @override
  String get commonClose => 'Close';

  @override
  String aboutMenuItem(String appName) {
    return 'About $appName';
  }

  @override
  String get themeSystem => 'Follow System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageSystemShort => 'System';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsSectionPlace => 'Location';

  @override
  String get settingsPlace => 'Where to look at the sky';

  @override
  String get settingsPlaceNote =>
      'No location permission is used. The live sky follows the city you pick; the skies inside the stories are always as seen from Seoul.';

  @override
  String get settingsMode => 'Mode';

  @override
  String get settingsModeSystem => 'System';

  @override
  String get settingsPalette => 'Color scheme';

  @override
  String get settingsPaletteSaturn => 'Saturn';

  @override
  String get settingsPaletteTeal => 'Teal';

  @override
  String get settingsPaletteAmber => 'Amber';

  @override
  String get settingsPaletteRose => 'Rose';

  @override
  String get settingsPaletteSlate => 'Slate';

  @override
  String get settingsPaletteHighContrast => 'High contrast';

  @override
  String get aboutTagline => 'A night-sky storybook for kids and parents';

  @override
  String get aboutDescription =>
      'Find the constellations in tonight\'s sky and read the Greek, Roman and Korean tales behind them. No accounts, no ads: everything stays on your device.';

  @override
  String get homeEmptyTitle => 'Shall we look at tonight\'s sky?';

  @override
  String get homeEmptyAction => 'View the night sky';

  @override
  String get updateCheckMenuItem => 'Check for Updates';

  @override
  String get skyTitle => 'Tonight\'s Sky';

  @override
  String get skyDirectionNorth => 'N';

  @override
  String get skyDirectionEast => 'E';

  @override
  String get skyDirectionSouth => 'S';

  @override
  String get skyDirectionWest => 'W';

  @override
  String get skyPlaceSeoul => 'Seoul';

  @override
  String skyObserverInfo(String place, String time) {
    return '$place · $time';
  }

  @override
  String get skyHint => 'Drag to look around, tap a constellation';

  @override
  String get skyStoryComingSoon => 'This constellation\'s story is coming soon';

  @override
  String get skyLoadError => 'Couldn\'t load the sky data';

  @override
  String get storyRead => 'Read the story';

  @override
  String get storyParents => 'For parents';

  @override
  String get storyPrev => 'Previous';

  @override
  String get storyNext => 'Next';

  @override
  String get storyListen => 'Read aloud';

  @override
  String get storyListenStop => 'Stop reading';

  @override
  String get storyNoVoice =>
      'This device has no voice for this story\'s language. Please install one in the device settings.';

  @override
  String storySceneOf(int current, int total) {
    return '$current / $total';
  }

  @override
  String get storyLoadError => 'Couldn\'t load the story';

  @override
  String storySkyTime(String time) {
    return 'Sky on $time';
  }
}
