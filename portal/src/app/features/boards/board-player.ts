import { Component, computed, inject, input, linkedSignal, model, signal } from '@angular/core';
import { NgTemplateOutlet } from '@angular/common';
import { MatIconModule } from '@angular/material/icon';

import { BoardContent, ButtonFace } from '../../core/models';
import { Speech } from '../../core/speech';

const DEFAULT_BG = '#ffffff';
const DEFAULT_BORDER = '#bdbdbd'; // Colors.grey.shade400 do app

/** Cor ARGB do app (ex.: 0xFFFFF9C4) em CSS. */
export function argb(color: number | null | undefined, fallback: string): string {
  if (color == null) {
    return fallback;
  }
  const a = (color >>> 24) & 0xff;
  return `rgba(${(color >>> 16) & 0xff}, ${(color >>> 8) & 0xff}, ${color & 0xff}, ${+(a / 255).toFixed(3)})`;
}

/**
 * Endereço da imagem de um botão: pictograma do banco (servido pelo nginx em
 * WebP) ou imagem enviada (API, com checagem de acesso). Foto que ainda só
 * existe no tablet volta null.
 */
export function imageUrl(ref: string | null): string | null {
  if (!ref) {
    return null;
  }
  const bank = /^assets\/image-bank\/([\w-]+)\.png$/.exec(ref);
  if (bank) {
    return `/image-bank/${bank[1]}.webp`;
  }
  if (ref.startsWith('image:')) {
    return `/api/v1/images/${encodeURIComponent(ref.slice('image:'.length))}`;
  }
  return null;
}

/**
 * Prancha como aparece no tablet (modo uso): barra de frase, grade da página,
 * sub-páginas e barra lateral. Tocar fala o texto e/ou navega, como no app.
 */
@Component({
  selector: 'app-board-player',
  imports: [NgTemplateOutlet, MatIconModule],
  templateUrl: './board-player.html',
  styleUrl: './board-player.scss',
})
export class BoardPlayer {
  private readonly speech = inject(Speech);

  readonly content = input.required<BoardContent>();
  /** Página atual (o seletor da página de fora também muda). */
  readonly pageId = model.required<string>();

  /** Volta para a primeira sub-página sempre que a página muda. */
  protected readonly subPage = linkedSignal({ source: this.pageId, computation: () => 0 });
  protected readonly phrase = signal<ButtonFace[]>([]);
  private readonly failedImages = signal<ReadonlySet<string>>(new Set());

  protected readonly board = computed(() => this.content().board);
  protected readonly page = computed(() => this.content().pages.find((p) => p.id === this.pageId()));
  protected readonly rows = computed(() => this.page()?.layoutRows ?? this.board().defaultLayoutRows);
  protected readonly cols = computed(() => this.page()?.layoutCols ?? this.board().defaultLayoutCols);
  protected readonly pageBg = computed(() => argb(this.page()?.bgColor, DEFAULT_BG));

  private readonly pageButtons = computed(() =>
    this.content().buttons.filter((b) => b.pageId === this.pageId()),
  );
  protected readonly subPageCount = computed(
    () => Math.max(0, ...this.pageButtons().map((b) => b.subPageIndex)) + 1,
  );
  /** Botões da sub-página atual que cabem no layout (o app ignora os de fora). */
  protected readonly gridButtons = computed(() =>
    this.pageButtons().filter(
      (b) => b.subPageIndex === this.subPage() && b.gridRow < this.rows() && b.gridCol < this.cols(),
    ),
  );
  protected readonly sidebarButtons = computed(() =>
    [...this.content().sidebarButtons].sort((a, b) => a.sortOrder - b.sortOrder),
  );
  protected readonly pageTitles = computed(
    () => new Map(this.content().pages.map((p) => [p.id, p.title] as const)),
  );

  protected readonly bg = (b: ButtonFace) => argb(b.bgColor, DEFAULT_BG);
  protected readonly border = (b: ButtonFace) => argb(b.borderColor, DEFAULT_BORDER);

  protected image(b: ButtonFace): string | null {
    return this.failedImages().has(b.id) ? null : imageUrl(b.imageRef);
  }

  protected imageFailed(b: ButtonFace): void {
    this.failedImages.update((set) => new Set(set).add(b.id));
  }

  /** Nome acessível: o texto e, quando navega, para onde vai. */
  protected label(b: ButtonFace): string {
    const target = b.actionNavigateToPageId && this.pageTitles().get(b.actionNavigateToPageId);
    return target ? `${b.textDisplay} (abre a página ${target})` : b.textDisplay;
  }

  protected press(b: ButtonFace, inGrid: boolean): void {
    if (b.actionVocalize) {
      this.speech.speak(b.textTts || b.textDisplay);
      // Como no app, só os botões da grade entram na frase
      if (inGrid) {
        this.phrase.update((items) => [...items, b]);
      }
    }
    const target = b.actionNavigateToPageId;
    if (target && target !== this.pageId() && this.pageTitles().has(target)) {
      this.goToPage(target);
    }
  }

  goToPage(id: string): void {
    this.pageId.set(id);
  }

  protected speakPhrase(): void {
    this.speech.speak(this.phrase().map((b) => b.textTts || b.textDisplay).join(' '));
  }

  protected clearPhrase(): void {
    this.speech.stop();
    this.phrase.set([]);
  }

  protected moveSubPage(delta: number): void {
    const next = this.subPage() + delta;
    if (next >= 0 && next < this.subPageCount()) {
      this.subPage.set(next);
    }
  }

  protected range(n: number): number[] {
    return Array.from({ length: n }, (_, i) => i);
  }
}
