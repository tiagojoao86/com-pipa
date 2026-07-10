import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/auth_providers.dart';

// ── Chaves de persistência ────────────────────────────────────
const _kRate  = 'tts_speech_rate';
const _kPitch = 'tts_pitch';
const _kVoiceName   = 'tts_voice_name';
const _kVoiceLocale = 'tts_voice_locale';

class TtsSettings {
  final double speechRate; // 0.1–1.0
  final double pitch;      // 0.5–2.0
  final String? voiceName;
  final String? voiceLocale;

  const TtsSettings({
    this.speechRate = 0.5,
    this.pitch = 1.0,
    this.voiceName,
    this.voiceLocale,
  });

  TtsSettings copyWith({
    double? speechRate,
    double? pitch,
    Object? voiceName = _sentinel,
    Object? voiceLocale = _sentinel,
  }) =>
      TtsSettings(
        speechRate: speechRate ?? this.speechRate,
        pitch: pitch ?? this.pitch,
        voiceName: voiceName == _sentinel
            ? this.voiceName
            : voiceName as String?,
        voiceLocale: voiceLocale == _sentinel
            ? this.voiceLocale
            : voiceLocale as String?,
      );

  static const _sentinel = Object();
}

// ── Provider ─────────────────────────────────────────────────

final ttsSettingsProvider =
    NotifierProvider<TtsSettingsNotifier, TtsSettings>(
  TtsSettingsNotifier.new,
);

class TtsSettingsNotifier extends Notifier<TtsSettings> {
  @override
  TtsSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return TtsSettings(
      speechRate: prefs.getDouble(_kRate) ?? 0.5,
      pitch: prefs.getDouble(_kPitch) ?? 1.0,
      voiceName: prefs.getString(_kVoiceName),
      voiceLocale: prefs.getString(_kVoiceLocale),
    );
  }

  Future<void> setSpeechRate(double value) async {
    state = state.copyWith(speechRate: value);
    await ref.read(sharedPreferencesProvider).setDouble(_kRate, value);
  }

  Future<void> setPitch(double value) async {
    state = state.copyWith(pitch: value);
    await ref.read(sharedPreferencesProvider).setDouble(_kPitch, value);
  }

  Future<void> setVoice(String name, String locale) async {
    state = state.copyWith(voiceName: name, voiceLocale: locale);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kVoiceName, name);
    await prefs.setString(_kVoiceLocale, locale);
  }

  Future<void> clearVoice() async {
    state = state.copyWith(voiceName: null, voiceLocale: null);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_kVoiceName);
    await prefs.remove(_kVoiceLocale);
  }
}
