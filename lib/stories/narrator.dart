// 이야기 낭독. 기기에 들어 있는 음성(안드로이드 TTS, 윈도 음성)으로 읽는다 — 글을 밖으로 보내지 않는다.
// 화면은 [Narrator] 만 안다. 진짜 음성은 [DeviceNarrator], 시험에서는 가짜를 끼운다.

import 'package:flutter_tts/flutter_tts.dart';

abstract class Narrator {
  /// [text] 를 읽고 끝나면(또는 멈추면) 돌아온다. 읽을 수 없으면 false.
  Future<bool> speak(String text);

  Future<void> stop();

  /// 이 기기에서 한국어로 읽을 수 있는지. 알 수 없으면 true.
  Future<bool> isAvailable();

  Future<void> dispose();
}

class DeviceNarrator implements Narrator {
  DeviceNarrator({this.language = 'ko-KR', this.rate = 0.45});

  final String language;

  /// 아이가 따라 듣기 좋게 보통보다 조금 느리게.
  final double rate;

  FlutterTts? _tts;
  Future<FlutterTts>? _ready;

  Future<FlutterTts> _engine() => _ready ??= () async {
    final tts = FlutterTts();
    await tts.awaitSpeakCompletion(true);
    await tts.setLanguage(language);
    await tts.setSpeechRate(rate);
    await tts.setPitch(1.0);
    return _tts = tts;
  }();

  @override
  Future<bool> isAvailable() async {
    try {
      final tts = await _engine();
      final ok = await tts.isLanguageAvailable(language);
      return ok != false && ok != 0;
    } catch (_) {
      return true;
    }
  }

  @override
  Future<bool> speak(String text) async {
    try {
      final tts = await _engine();
      await tts.speak(text);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (_) {}
  }

  @override
  Future<void> dispose() => stop();
}
