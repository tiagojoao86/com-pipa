import { Component, computed, HostListener, inject, input, OnInit, signal } from '@angular/core';
import { MatDialog } from '@angular/material/dialog';
import { MatIconModule } from '@angular/material/icon';
import { MatMenuModule } from '@angular/material/menu';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { DomSanitizer, Title } from '@angular/platform-browser';
import { RouterLink } from '@angular/router';

import { errorMessage } from '../../core/api-error';
import { ContentButton, ContentSidebarButton } from '../../core/models';
import { Speech } from '../../core/speech';
import { ConfirmDialog, ConfirmDialogData } from '../../shared/confirm-dialog';
import { BoardPlayer, Slot } from './board-player';
import { BoardSettings, BoardSettingsDialog } from './board-settings-dialog';
import { BoardStore } from './board-store';
import { ButtonDialog, ButtonDialogData, ButtonDialogResult, EditableButton } from './button-dialog';
import { PageDialog, PageDialogData, PageFields } from './page-dialog';

/**
 * Página da prancha: visualização como no tablet (F4) e, para dono e editor,
 * o editor (F5). Cada alteração é salva na hora e chega ao tablet no próximo
 * sync (docs/PORTAL_PLANO.md).
 */
@Component({
  selector: 'app-board-page',
  imports: [RouterLink, MatIconModule, MatMenuModule, MatProgressSpinnerModule, BoardPlayer],
  providers: [BoardStore],
  templateUrl: './board-page.html',
  styleUrl: './board-page.scss',
})
export class BoardPage implements OnInit {
  protected readonly store = inject(BoardStore);
  private readonly dialog = inject(MatDialog);
  private readonly titleService = inject(Title);
  private readonly sanitizer = inject(DomSanitizer);
  protected readonly speech = inject(Speech);

  readonly id = input.required<string>();
  protected readonly content = this.store.content;
  protected readonly error = signal<string | null>(null);
  protected readonly pageId = signal('');
  protected readonly editing = signal(false);
  /** Prova de conceito: o próprio app (Flutter web) numa moldura. */
  protected readonly appMode = signal(false);
  protected readonly appUrl = computed(() =>
    this.sanitizer.bypassSecurityTrustResourceUrl(`/app/?prancha=${encodeURIComponent(this.id())}`),
  );

  protected readonly pages = computed(() =>
    [...(this.content()?.pages ?? [])].sort((a, b) => a.sortOrder - b.sortOrder),
  );
  protected readonly canEdit = computed(() => this.content()?.board.role !== 'VIEWER');
  protected readonly pageIndex = computed(() => this.pages().findIndex((p) => p.id === this.pageId()));

  async ngOnInit(): Promise<void> {
    try {
      await this.store.load(this.id());
      this.pageId.set(this.pages()[0]?.id ?? '');
      this.titleService.setTitle(`${this.content()!.board.title} · CAA`);
    } catch (err) {
      this.error.set(errorMessage(err, 'Não foi possível abrir a prancha.'));
    }
  }

  /** Ao voltar para a aba, traz o que mudou no tablet ou com outra pessoa. */
  @HostListener('window:focus')
  protected async onFocus(): Promise<void> {
    if (!this.content()) {
      return;
    }
    await this.store.refresh();
    if (!this.pages().some((p) => p.id === this.pageId())) {
      this.pageId.set(this.pages()[0]?.id ?? '');
    }
  }

  protected setMode(mode: 'usar' | 'editar' | 'app'): void {
    this.editing.set(mode === 'editar');
    this.appMode.set(mode === 'app');
    if (mode !== 'app') {
      // O app pode ter editado a prancha
      void this.store.refresh();
    }
  }

  protected selectPage(event: Event): void {
    this.pageId.set((event.target as HTMLSelectElement).value);
  }

  // ── Prancha e páginas ──────────────────────────────────────────────────

  protected configureBoard(): void {
    this.dialog
      .open<BoardSettingsDialog, unknown, BoardSettings>(BoardSettingsDialog, {
        data: this.content()!.board,
        width: '560px',
        panelClass: 'va-dialog',
      })
      .afterClosed()
      .subscribe((settings) => {
        if (settings) {
          this.store.updateBoard(settings);
          this.titleService.setTitle(`${settings.title} · CAA`);
        }
      });
  }

  protected addPage(): void {
    this.openPageDialog(undefined, (fields) => this.pageId.set(this.store.addPage(fields)));
  }

  protected configurePage(): void {
    const page = this.pages()[this.pageIndex()];
    if (page) {
      this.openPageDialog(page, (fields) => this.store.updatePage({ ...page, ...fields }));
    }
  }

  protected movePage(delta: number): void {
    this.store.movePage(this.pageId(), delta);
  }

  protected deletePage(): void {
    const page = this.pages()[this.pageIndex()];
    if (!page) {
      return;
    }
    const count = this.content()!.buttons.filter((b) => b.pageId === page.id).length;
    this.dialog
      .open<ConfirmDialog, ConfirmDialogData, boolean>(ConfirmDialog, {
        data: {
          title: 'Excluir página?',
          message:
            `"${page.title}" e ${count === 1 ? 'o botão dela' : `os ${count} botões dela`} serão ` +
            'excluídos também no tablet. Não dá para desfazer.',
          confirmLabel: 'Excluir página',
          danger: true,
        },
      })
      .afterClosed()
      .subscribe((confirmed) => {
        if (!confirmed) {
          return;
        }
        const index = this.pageIndex();
        this.store.deletePage(page.id);
        const rest = this.pages();
        this.pageId.set(rest[Math.min(index, rest.length - 1)]?.id ?? '');
      });
  }

  private openPageDialog(page: PageFields | undefined, done: (fields: PageFields) => void): void {
    const board = this.content()!.board;
    this.dialog
      .open<PageDialog, PageDialogData, PageFields>(PageDialog, {
        data: { page, boardRows: board.defaultLayoutRows, boardCols: board.defaultLayoutCols },
        width: '560px',
        panelClass: 'va-dialog',
        autoFocus: '#page-title',
      })
      .afterClosed()
      .subscribe((fields) => fields && done(fields));
  }

  // ── Botões ─────────────────────────────────────────────────────────────

  protected editButton(target: ContentButton | Slot): void {
    const existing = 'id' in target ? target : null;
    const button: EditableButton = existing ?? {
      ...target,
      id: crypto.randomUUID(),
      textDisplay: '',
      textTts: null,
      imageRef: null,
      bgColor: null,
      borderColor: null,
      actionVocalize: true,
      actionNavigateToPageId: null,
    };
    const subPageCount =
      Math.max(button.subPageIndex ?? 0, ...this.pageButtons().map((b) => b.subPageIndex)) + 1;
    this.openButtonDialog('grid', button, !existing, subPageCount).subscribe((result) => {
      if (result?.action === 'delete') {
        this.store.deleteButton(button.id);
      } else if (result?.action === 'save') {
        this.saveGridButton(result.button, existing);
      }
    });
  }

  private saveGridButton(edited: EditableButton, existing: ContentButton | null): void {
    const { subPageIndex = 0, gridRow = 0, gridCol = 0 } = edited;
    // Grava no lugar de antes e depois move, trocando com quem estiver no destino
    const from = existing ?? { pageId: this.pageId(), subPageIndex, gridRow, gridCol };
    const button: ContentButton = {
      ...edited,
      pageId: from.pageId,
      subPageIndex: from.subPageIndex,
      gridRow: from.gridRow,
      gridCol: from.gridCol,
    };
    this.store.saveButton(button);
    this.store.moveButton(button, subPageIndex, gridRow, gridCol);
  }

  protected moveButton(event: { button: ContentButton; to: Slot }): void {
    const { subPageIndex, gridRow, gridCol } = event.to;
    this.store.moveButton(event.button, subPageIndex, gridRow, gridCol);
  }

  protected editSidebarButton(existing: ContentSidebarButton | null): void {
    const button: ContentSidebarButton = existing ?? {
      id: crypto.randomUUID(),
      boardId: this.content()!.board.id,
      sortOrder: this.store.nextSidebarOrder(),
      textDisplay: '',
      textTts: null,
      imageRef: null,
      bgColor: null,
      borderColor: null,
      actionVocalize: false,
      actionNavigateToPageId: null,
    };
    this.openButtonDialog('sidebar', button, !existing, 1).subscribe((result) => {
      if (result?.action === 'delete') {
        this.store.deleteSidebarButton(button.id);
      } else if (result?.action === 'save') {
        this.store.saveSidebarButton({ ...button, ...result.button } as ContentSidebarButton);
      }
    });
  }

  protected reorderSidebar(ids: string[]): void {
    this.store.reorderSidebar(ids);
  }

  private pageButtons(): ContentButton[] {
    return this.content()!.buttons.filter((b) => b.pageId === this.pageId());
  }

  private openButtonDialog(
    kind: ButtonDialogData['kind'],
    button: EditableButton,
    isNew: boolean,
    subPageCount: number,
  ) {
    const board = this.content()!.board;
    const page = this.pages()[this.pageIndex()];
    return this.dialog
      .open<ButtonDialog, ButtonDialogData, ButtonDialogResult>(ButtonDialog, {
        data: {
          kind,
          button,
          isNew,
          pages: this.pages().map((p) => ({ id: p.id, title: p.title })),
          rows: page?.layoutRows ?? board.defaultLayoutRows,
          cols: page?.layoutCols ?? board.defaultLayoutCols,
          subPageCount,
        },
        width: '820px',
        panelClass: 'va-dialog',
        autoFocus: '#button-text',
      })
      .afterClosed();
  }
}
