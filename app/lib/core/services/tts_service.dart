import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'browser_speech.dart';
import 'tts_settings.dart';

/// No Android (flutter_tts) 0.5 é a velocidade normal; no navegador o valor
/// vai direto para a Web Speech API, onde o normal é 1.0. Dobra na web para o
/// mesmo ajuste soar igual nos dois.
double _rate(double value) => kIsWeb ? value * 2 : value;

class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  // Na web a fala é direto pelo navegador (browser_speech_web.dart)
  TtsSettings _settings = const TtsSettings();

  Future<void> applySettings(TtsSettings settings) async {
    _settings = settings;
    if (kIsWeb) {
      _initialized = true;
      return;
    }
    await _tts.setSpeechRate(_rate(settings.speechRate));
    await _tts.setPitch(settings.pitch);
    await _tts.setVolume(1.0);
    if (settings.voiceName != null && settings.voiceLocale != null) {
      await _tts.setVoice({
        'name': settings.voiceName!,
        'locale': settings.voiceLocale!,
      });
    } else {
      await _tts.setLanguage('pt-BR');
    }
    _initialized = true;
  }

  Future<void> speak(String text) async {
    if (kIsWeb) return _browserSpeak(text);
    if (!_initialized) await _defaultInit();
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> speakSequence(List<String> words) async {
    if (kIsWeb) return _browserSpeak(words.join(' '));
    if (!_initialized) await _defaultInit();
    await _tts.stop();
    await _tts.speak(words.join(' '));
  }

  Future<void> stop() async =>
      kIsWeb ? browserStopSpeaking() : await _tts.stop();

  void _browserSpeak(String text) => browserSpeak(
    text,
    rate: _rate(_settings.speechRate),
    pitch: _settings.pitch,
    voiceName: _settings.voiceName,
    voiceLocale: _settings.voiceLocale,
  );

  /// Lista todas as vozes disponíveis no dispositivo.
  Future<List<({String name, String locale})>> getVoices() async {
    final raw = await _tts.getVoices as List<dynamic>?;
    if (raw == null) return [];
    return raw
        .whereType<Map>()
        .map((m) => (
              name: '${m['name'] ?? ''}',
              locale: '${m['locale'] ?? ''}',
            ))
        .where((v) => v.name.isNotEmpty && v.locale.isNotEmpty)
        .toList();
  }

  Future<void> _defaultInit() async {
    await _tts.setLanguage('pt-BR');
    await _tts.setSpeechRate(_rate(0.5));
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    _initialized = true;
  }
}
