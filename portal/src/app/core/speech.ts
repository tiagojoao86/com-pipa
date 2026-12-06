import { Injectable } from '@angular/core';

/**
 * Fala pelo navegador (Web Speech API), em português do Brasil, como o TTS do
 * app. A voz depende do sistema; sem voz em português, usa a padrão.
 */
@Injectable({ providedIn: 'root' })
export class Speech {
  private readonly synth = typeof speechSynthesis === 'undefined' ? null : speechSynthesis;

  readonly available = this.synth !== null;

  speak(text: string): void {
    const synth = this.synth;
    if (!synth || !text.trim()) {
      return;
    }
    synth.cancel();
    const utterance = new SpeechSynthesisUtterance(text);
    utterance.lang = 'pt-BR';
    const voice = this.voice();
    if (voice) {
      utterance.voice = voice;
    }
    synth.speak(utterance);
  }

  stop(): void {
    this.synth?.cancel();
  }

  private voice(): SpeechSynthesisVoice | undefined {
    const voices = this.synth?.getVoices() ?? [];
    const lang = (v: SpeechSynthesisVoice) => v.lang.replace('_', '-').toLowerCase();
    return voices.find((v) => lang(v) === 'pt-br') ?? voices.find((v) => lang(v).startsWith('pt'));
  }
}
