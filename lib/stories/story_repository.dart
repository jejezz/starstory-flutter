// 이야기를 읽어 온다. 지금은 앱에 내장된 assets/stories/<언어>/ 만 읽는다.
// 나중에 정적 호스팅에서 받은 새 판을 기기에 저장해 쓰게 되더라도, 화면은 이 클래스만 본다
// (index 의 rev 로 새 판을 알아본다). 접속이 없어도 내장 이야기는 항상 열린다.

import 'dart:convert';

import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart';

import 'story.dart';

class StoryRepository {
  StoryRepository({AssetBundle? bundle, this.language = 'ko'}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  /// 이야기 언어. 해당 언어 이야기가 없으면 한국어를 보여 준다.
  final String language;

  static const fallbackLanguage = 'ko';

  List<StoryMeta>? _index;

  String _path(String lang, String file) => 'assets/stories/$lang/$file';

  Future<List<StoryMeta>> index() async {
    final cached = _index;
    if (cached != null) return cached;
    String text;
    try {
      text = await _bundle.loadString(_path(language, 'index.json'));
    } on FlutterError {
      text = await _bundle.loadString(_path(fallbackLanguage, 'index.json'));
    }
    final json = jsonDecode(text) as Map<String, dynamic>;
    return _index = [
      for (final s in (json['stories'] as List<dynamic>).cast<Map<String, dynamic>>()) StoryMeta.fromJson(s),
    ];
  }

  Future<Story> load(StoryMeta meta) async {
    String text;
    try {
      text = await _bundle.loadString(_path(language, meta.file));
    } on FlutterError {
      text = await _bundle.loadString(_path(fallbackLanguage, meta.file));
    }
    return Story.fromJson(jsonDecode(text) as Map<String, dynamic>);
  }

  /// 별자리(IAU 약호)별로 그 별자리를 다루는 이야기를 모은다.
  static Map<String, List<StoryMeta>> byConstellation(List<StoryMeta> stories) {
    final map = <String, List<StoryMeta>>{};
    for (final s in stories) {
      for (final c in s.constellations) {
        (map[c] ??= []).add(s);
      }
    }
    return map;
  }
}
