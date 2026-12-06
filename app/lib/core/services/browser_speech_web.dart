import 'dart:js_interop';

@JS('speechSynthesis')
external _Synthesis get _synthesis;

extension type _Synthesis._(JSObject _) implements JSObject {
  external void cancel();
  external void speak(_Utterance utterance);
  external JSArray<_Voice> getVoices();
}

@JS('SpeechSynthesisUtterance')
extension type _Utterance._(JSObject _) implements JSObject {
  external factory _Utterance(String text);
  external set lang(String value);
  external set voice(_Voice? value);
  external set rate(double value);
  external set pitch(double value);
  external set volume(double value);
}

extension type _Voice._(JSObject _) implements JSObject {
  external String get name;
  external String get lang;
}

/// Uma fala nova a cada chamada, interrompendo a anterior. O flutter_tts na
/// web reaproveita uma única fala e ignora pedidos enquanto acha que ainda
/// está falando (o aviso de "parou" chega depois, ou nem chega no Chrome):
/// tocar duas vezes seguidas fazia um dos toques ficar mudo.
void browserSpeak(
  String text, {
  required double rate,
  required double pitch,
  String? voiceName,
  String? voiceLocale,
}) {
  if (text.trim().isEmpty) return;
  _synthesis.cancel();
  final utterance = _Utterance(text)
    ..lang = 'pt-BR'
    ..rate = rate
    ..pitch = pitch
    ..volume = 1.0;
  final voice = _pickVoice(voiceName, voiceLocale);
  if (voice != null) utterance.voice = voice;
  _synthesis.speak(utterance);
}

void browserStopSpeaking() => _synthesis.cancel();

/// A voz escolhida nas configurações; senão, a primeira em pt-BR (ou pt).
_Voice? _pickVoice(String? name, String? locale) {
  final voices = _synthesis.getVoices().toDart;
  String norm(String lang) => lang.replaceAll('_', '-').toLowerCase();
  for (final v in voices) {
    if (v.name == name && v.lang == locale) return v;
  }
  for (final v in voices) {
    if (norm(v.lang) == 'pt-br') return v;
  }
  for (final v in voices) {
    if (norm(v.lang).startsWith('pt')) return v;
  }
  return null;
}
