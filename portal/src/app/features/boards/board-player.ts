import { CdkDrag, CdkDragDrop, CdkDropList, CdkDropListGroup, moveItemInArray } from '@angular/cdk/drag-drop';
import { Component, computed, inject, input, linkedSignal, model, output, signal } from '@angular/core';
import { NgTemplateOutlet } from '@angular/common';
import { MatIconModule } from '@angular/material/icon';

import { BoardContent, ButtonFace, ContentButton, ContentSidebarButton } from '../../core/models';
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

/** Posição na grade de uma página. */
export interface Slot {
  subPageIndex: number;
  gridRow: number;
  gridCol: number;
}

/**
 * Prancha como aparece no tablet (modo uso): barra de frase, grade da página,
 * sub-páginas e barra lateral. Tocar fala o texto e/ou navega, como no app.
 *
 * Com {@link editing}, vira a grade do editor: clicar abre a edição, espaços
 * vazios criam botões e arrastar muda de lugar. Quem grava é a página de fora.
 */
@Component({
  selector: 'app-board-player',
  imports: [NgTemplateOutlet, MatIconModule, CdkDropListGroup, CdkDropList, CdkDrag],
  templateUrl: './board-player.html',
  styleUrl: './board-player.scss',
})
export class BoardPlayer {
  private readonly speech = inject(Speech);

  readonly content = input.required<BoardContent>();
  /** Página atual (o seletor da página de fora também muda). */
  readonly pageId = model.required<string>();

  readonly editing = input(false);

  /** Botão clicado no editor, ou o espaço vazio onde criar um. */
  readonly editButton = output<ContentButton | Slot>();
  readonly moveButton = output<{ button: ContentButton; to: Slot }>();
  /** Botão da barra lateral clicado no editor, ou null para criar um. */
  readonly editSidebarButton = output<ContentSidebarButton | null>();
  readonly reorderSidebar = output<string[]>();

  /** Volta para a primeira sub-página sempre que a página muda. */
  protected readonly subPage = linkedSignal({ source: this.pageId, computation: () => 0 });
  protected readonly phrase = signal<ButtonFace[]>([]);
  private readonly failedImages = signal<ReadonlySet<string>>(new Set());
  private lastDragEnd = 0;

  protected readonly board = computed(() => this.content().board);
  protected readonly page = computed(() => this.content().pages.find((p) => p.id === this.pageId()));
  protected readonly rows = computed(() => this.page()?.layoutRows ?? this.board().defaultLayoutRows);
  protected readonly cols = computed(() => this.page()?.layoutCols ?? this.board().defaultLayoutCols);
  protected readonly pageBg = computed(() => argb(this.page()?.bgColor, DEFAULT_BG));

  private readonly pageButtons = computed(() =>
    this.content().buttons.filter((b) => b.pageId === this.pageId()),
  );
  /** No editor, conta também a sub-página nova (ainda vazia) que está aberta. */
  protected readonly subPageCount = computed(() =>
    Math.max(
      Math.max(0, ...this.pageButtons().map((b) => b.subPageIndex)) + 1,
      this.editing() ? this.subPage() + 1 : 1,
    ),
  );
  /** Botões da sub-página atual que cabem no layout (o app ignora os de fora). */
  protected readonly gridButtons = computed(() =>
    this.pageButtons().filter(
      (b) => b.subPageIndex === this.subPage() && b.gridRow < this.rows() && b.gridCol < this.cols(),
    ),
  );
  /** Todas as posições da grade (o editor mostra também as vazias). */
  protected readonly cells = computed(() => {
    const byPos = new Map(this.gridButtons().map((b) => [`${b.gridRow}:${b.gridCol}`, b]));
    return this.range(this.rows()).flatMap((row) =>
      this.range(this.cols()).map((col) => ({ row, col, button: byPos.get(`${row}:${col}`) })),
    );
  });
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

  protected click(b: ButtonFace, inGrid: boolean): void {
    // Soltar depois de arrastar também gera um clique: ignora
    if (Date.now() - this.lastDragEnd < 300) {
      return;
    }
    if (!this.editing()) {
      this.press(b, inGrid);
    } else if (inGrid) {
      this.editButton.emit(b as ContentButton);
    } else {
      this.editSidebarButton.emit(b as ContentSidebarButton);
    }
  }

  private press(b: ButtonFace, inGrid: boolean): void {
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

  protected dragEnded(): void {
    this.lastDragEnd = Date.now();
  }

  protected addSubPage(): void {
    this.subPage.set(this.subPageCount());
  }

  protected slot(row: number, col: number): Slot {
    return { subPageIndex: this.subPage(), gridRow: row, gridCol: col };
  }

  protected dropOnCell(event: CdkDragDrop<Slot, Slot, ContentButton>): void {
    this.moveButton.emit({ button: event.item.data, to: event.container.data });
  }

  protected dropOnSidebar(event: CdkDragDrop<unknown, unknown, ContentSidebarButton>): void {
    if (event.previousIndex === event.currentIndex) {
      return;
    }
    const ids = this.sidebarButtons().map((b) => b.id);
    moveItemInArray(ids, event.previousIndex, event.currentIndex);
    this.reorderSidebar.emit(ids);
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
