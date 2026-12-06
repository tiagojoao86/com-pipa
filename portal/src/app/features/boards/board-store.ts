import { inject, Injectable, signal } from '@angular/core';
import { MatSnackBar } from '@angular/material/snack-bar';
import { firstValueFrom } from 'rxjs';

import { errorMessage } from '../../core/api-error';
import { BoardsApi } from '../../core/boards-api';
import {
  BoardContent,
  ContentButton,
  ContentPage,
  ContentSidebarButton,
  PushChange,
} from '../../core/models';

const REJECTED: Record<string, string> = {
  forbidden: 'Você não tem mais permissão para editar esta prancha.',
  deleted: 'Este item foi excluído em outro aparelho.',
  invalid: 'O servidor recusou a alteração.',
  image_forbidden: 'Esta imagem não pode ser usada nesta prancha.',
};

/**
 * Conteúdo da prancha aberta e as edições do portal. Cada alteração aparece na
 * hora (otimista) e vai para o servidor pelo mesmo canal do app, em fila para
 * manter a ordem. Se o servidor recusar, avisa e recarrega a versão dele.
 */
@Injectable()
export class BoardStore {
  private readonly api = inject(BoardsApi);
  private readonly snackBar = inject(MatSnackBar);

  readonly content = signal<BoardContent | null>(null);
  /** Alterações enviadas e ainda sem resposta. */
  readonly pending = signal(0);
  private queue: Promise<unknown> = Promise.resolve();
  private boardId = '';

  async load(boardId: string): Promise<void> {
    this.boardId = boardId;
    this.content.set(await firstValueFrom(this.api.content(boardId)));
  }

  /** Busca a versão do servidor (ex.: editada no tablet), se nada estiver saindo. */
  async refresh(): Promise<void> {
    if (this.pending() > 0 || !this.boardId) {
      return;
    }
    try {
      const fresh = await firstValueFrom(this.api.content(this.boardId));
      if (this.pending() === 0) {
        this.content.set(fresh);
      }
    } catch {
      // Sem conexão: continua com o que está na tela
    }
  }

  // ── Prancha ────────────────────────────────────────────────────────────

  updateBoard(patch: Partial<BoardContent['board']>): void {
    const board = { ...this.current().board, ...patch };
    this.apply((c) => ({ ...c, board }), [{ entity: 'board', op: 'upsert', id: board.id, board }]);
  }

  // ── Páginas ────────────────────────────────────────────────────────────

  /** Cria a página no fim da lista e devolve o id. */
  addPage(fields: Pick<ContentPage, 'title' | 'bgColor' | 'layoutRows' | 'layoutCols'>): string {
    const c = this.current();
    const page: ContentPage = {
      ...fields,
      id: crypto.randomUUID(),
      boardId: c.board.id,
      sortOrder: Math.max(-1, ...c.pages.map((p) => p.sortOrder)) + 1,
    };
    this.apply((c) => ({ ...c, pages: [...c.pages, page] }), [pageChange(page)]);
    return page.id;
  }

  updatePage(page: ContentPage): void {
    this.apply(
      (c) => ({ ...c, pages: c.pages.map((p) => (p.id === page.id ? page : p)) }),
      [pageChange(page)],
    );
  }

  /** Troca a página de lugar com a vizinha (delta -1 sobe, +1 desce). */
  movePage(pageId: string, delta: number): void {
    const ordered = this.sortedPages();
    const from = ordered.findIndex((p) => p.id === pageId);
    const to = from + delta;
    if (from < 0 || to < 0 || to >= ordered.length) {
      return;
    }
    const original = new Map(ordered.map((p) => [p.id, p.sortOrder]));
    [ordered[from], ordered[to]] = [ordered[to], ordered[from]];
    // Renumera 0..n-1 e envia só as que mudaram (corrige ordens repetidas de brinde)
    const changed = ordered
      .map((p, i) => ({ ...p, sortOrder: i }))
      .filter((p) => original.get(p.id) !== p.sortOrder);
    const byId = new Map(changed.map((p) => [p.id, p]));
    this.apply(
      (c) => ({ ...c, pages: c.pages.map((p) => byId.get(p.id) ?? p) }),
      changed.map(pageChange),
    );
  }

  /** Exclui a página e os botões dela; quem navegava para ela deixa de navegar. */
  deletePage(pageId: string): void {
    const c = this.current();
    const buttons = c.buttons
      .filter((b) => b.pageId !== pageId && b.actionNavigateToPageId === pageId)
      .map((b) => ({ ...b, actionNavigateToPageId: null }));
    const sidebar = c.sidebarButtons
      .filter((b) => b.actionNavigateToPageId === pageId)
      .map((b) => ({ ...b, actionNavigateToPageId: null }));
    const fixed = new Map<string, ContentButton>(buttons.map((b) => [b.id, b]));
    const fixedSide = new Map<string, ContentSidebarButton>(sidebar.map((b) => [b.id, b]));
    this.apply(
      (c) => ({
        ...c,
        pages: c.pages.filter((p) => p.id !== pageId),
        buttons: c.buttons.filter((b) => b.pageId !== pageId).map((b) => fixed.get(b.id) ?? b),
        sidebarButtons: c.sidebarButtons.map((b) => fixedSide.get(b.id) ?? b),
      }),
      [
        ...buttons.map(buttonChange),
        ...sidebar.map(sidebarChange),
        { entity: 'page', op: 'delete', id: pageId },
      ],
    );
  }

  sortedPages(): ContentPage[] {
    return [...this.current().pages].sort((a, b) => a.sortOrder - b.sortOrder);
  }

  // ── Botões da grade ────────────────────────────────────────────────────

  saveButton(button: ContentButton): void {
    this.apply(
      (c) => ({ ...c, buttons: [...c.buttons.filter((b) => b.id !== button.id), button] }),
      [buttonChange(button)],
    );
  }

  deleteButton(id: string): void {
    this.apply(
      (c) => ({ ...c, buttons: c.buttons.filter((b) => b.id !== id) }),
      [{ entity: 'button', op: 'delete', id }],
    );
  }

  /** Move para a posição; se já houver um botão lá, os dois trocam de lugar. */
  moveButton(button: ContentButton, subPageIndex: number, gridRow: number, gridCol: number): void {
    const target = { subPageIndex, gridRow, gridCol };
    if (Object.entries(target).every(([k, v]) => button[k as keyof typeof target] === v)) {
      return;
    }
    const other = this.current().buttons.find(
      (b) =>
        b.id !== button.id &&
        b.pageId === button.pageId &&
        b.subPageIndex === subPageIndex &&
        b.gridRow === gridRow &&
        b.gridCol === gridCol,
    );
    const moved = { ...button, ...target };
    const changed = [moved];
    if (other) {
      changed.push({
        ...other,
        subPageIndex: button.subPageIndex,
        gridRow: button.gridRow,
        gridCol: button.gridCol,
      });
    }
    const byId = new Map(changed.map((b) => [b.id, b]));
    this.apply(
      (c) => ({ ...c, buttons: c.buttons.map((b) => byId.get(b.id) ?? b) }),
      changed.map(buttonChange),
    );
  }

  // ── Barra lateral ──────────────────────────────────────────────────────

  saveSidebarButton(button: ContentSidebarButton): void {
    this.apply(
      (c) => ({
        ...c,
        sidebarButtons: [...c.sidebarButtons.filter((b) => b.id !== button.id), button],
      }),
      [sidebarChange(button)],
    );
  }

  deleteSidebarButton(id: string): void {
    this.apply(
      (c) => ({ ...c, sidebarButtons: c.sidebarButtons.filter((b) => b.id !== id) }),
      [{ entity: 'sidebarButton', op: 'delete', id }],
    );
  }

  /** Grava a nova ordem (só os que mudaram de posição). */
  reorderSidebar(orderedIds: string[]): void {
    const byId = new Map(this.current().sidebarButtons.map((b) => [b.id, b]));
    const changed = orderedIds
      .map((id, sortOrder) => ({ ...byId.get(id)!, sortOrder }))
      .filter((b) => byId.get(b.id)!.sortOrder !== b.sortOrder);
    const updated = new Map(changed.map((b) => [b.id, b]));
    this.apply(
      (c) => ({ ...c, sidebarButtons: c.sidebarButtons.map((b) => updated.get(b.id) ?? b) }),
      changed.map(sidebarChange),
    );
  }

  nextSidebarOrder(): number {
    return Math.max(-1, ...this.current().sidebarButtons.map((b) => b.sortOrder)) + 1;
  }

  // ── Envio ──────────────────────────────────────────────────────────────

  private current(): BoardContent {
    const c = this.content();
    if (!c) {
      throw new Error('Prancha não carregada');
    }
    return c;
  }

  private apply(update: (c: BoardContent) => BoardContent, changes: PushChange[]): void {
    if (changes.length === 0) {
      return;
    }
    this.content.update((c) => (c ? update(c) : c));
    this.pending.update((n) => n + 1);
    this.queue = this.queue.then(() => this.send(changes));
  }

  private async send(changes: PushChange[]): Promise<void> {
    let problem: string | null = null;
    try {
      const { results } = await firstValueFrom(this.api.push(changes));
      const rejected = results.find((r) => r.status !== 'ok');
      if (rejected) {
        problem = REJECTED[rejected.reason ?? ''] ?? REJECTED['invalid'];
      }
    } catch (err) {
      problem = errorMessage(err, 'Não foi possível salvar a alteração.');
    } finally {
      this.pending.update((n) => n - 1);
    }
    if (problem) {
      this.snackBar.open(`${problem} A prancha foi recarregada.`, 'OK', { duration: 8000 });
      await this.refresh();
    }
  }
}

const pageChange = (page: ContentPage): PushChange => ({
  entity: 'page',
  op: 'upsert',
  id: page.id,
  page,
});
const buttonChange = (button: ContentButton): PushChange => ({
  entity: 'button',
  op: 'upsert',
  id: button.id,
  button,
});
const sidebarChange = (sidebarButton: ContentSidebarButton): PushChange => ({
  entity: 'sidebarButton',
  op: 'upsert',
  id: sidebarButton.id,
  sidebarButton,
});
