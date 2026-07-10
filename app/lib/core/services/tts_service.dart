import 'package:flutter_tts/flutter_tts.dart';

import 'tts_settings.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  Future<void> applySettings(TtsSettings settings) async {
    await _tts.setSpeechRate(settings.speechRate);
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
    if (!_initialized) await _defaultInit();
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> speakSequence(List<String> words) async {
    if (!_initialized) await _defaultInit();
    await _tts.stop();
    await _tts.speak(words.join(' '));
  }

  Future<void> stop() async => _tts.stop();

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
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    _initialized = true;
  }
}
