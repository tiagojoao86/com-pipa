import { DatePipe } from '@angular/common';
import { Component, computed, inject, OnInit, signal } from '@angular/core';
import { MatDialog } from '@angular/material/dialog';
import { MatDividerModule } from '@angular/material/divider';
import { MatIconModule } from '@angular/material/icon';
import { MatMenuModule } from '@angular/material/menu';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { MatSnackBar } from '@angular/material/snack-bar';
import { MatTooltipModule } from '@angular/material/tooltip';
import { Router, RouterLink } from '@angular/router';
import { firstValueFrom } from 'rxjs';

import { AuthService } from '../../core/auth.service';
import { errorMessage } from '../../core/api-error';
import { BoardsApi } from '../../core/boards-api';
import { BoardSummary } from '../../core/models';
import { ConfirmDialog, ConfirmDialogData } from '../../shared/confirm-dialog';
import { NewBoardDialog } from './new-board-dialog';
import { ShareDialog, ShareDialogData } from './share-dialog';
import { TagsDialog, TagsDialogData } from './tags-dialog';

type Filter = 'all' | 'mine' | 'shared';
type Chip = 'private' | 'shared' | 'editor' | 'viewer';
type Sort = 'updated' | 'name' | 'newest' | 'oldest';

const SORT_KEY = 'caa.pranchas.ordem';

@Component({
  selector: 'app-boards-page',
  imports: [
    DatePipe,
    RouterLink,
    MatDividerModule,
    MatIconModule,
    MatMenuModule,
    MatProgressSpinnerModule,
    MatTooltipModule,
  ],
  templateUrl: './boards-page.html',
  styleUrl: './boards-page.scss',
})
export class BoardsPage implements OnInit {
  private readonly api = inject(BoardsApi);
  private readonly dialog = inject(MatDialog);
  private readonly snackBar = inject(MatSnackBar);
  private readonly router = inject(Router);

  protected readonly auth = inject(AuthService);

  protected readonly filters: { value: Filter; label: string }[] = [
    { value: 'all', label: 'Todas' },
    { value: 'mine', label: 'Minhas' },
    { value: 'shared', label: 'Com você' },
  ];
  protected readonly sorts: { value: Sort; label: string }[] = [
    { value: 'updated', label: 'Atualizadas recentemente' },
    { value: 'name', label: 'Nome (A–Z)' },
    { value: 'newest', label: 'Criadas recentemente' },
    { value: 'oldest', label: 'Mais antigas' },
  ];
  protected readonly boards = signal<BoardSummary[]>([]);
  protected readonly loading = signal(true);
  protected readonly error = signal<string | null>(null);
  protected readonly filter = signal<Filter>('all');
  protected readonly search = signal('');
  protected readonly tag = signal<string | null>(null);
  protected readonly sort = signal<Sort>(loadSort());

  /** Tags da conta (todas as pranchas), com quantas pranchas usam cada uma. */
  protected readonly allTags = computed(() => {
    const counts = new Map<string, { tag: string; count: number }>();
    for (const b of this.boards()) {
      for (const t of b.tags) {
        const entry = counts.get(normalize(t)) ?? { tag: t, count: 0 };
        entry.count++;
        counts.set(normalize(t), entry);
      }
    }
    return [...counts.values()].sort((a, b) => a.tag.localeCompare(b.tag, 'pt-BR'));
  });

  protected readonly visible = computed(() => {
    const term = normalize(this.search());
    const tag = this.tag() && normalize(this.tag()!);
    const list = this.boards().filter((b) => {
      if (this.filter() === 'mine' && b.role !== 'OWNER') return false;
      if (this.filter() === 'shared' && b.role === 'OWNER') return false;
      if (tag && !b.tags.some((t) => normalize(t) === tag)) return false;
      return !term || normalize(b.title).includes(term);
    });
    return list.sort(comparator(this.sort()));
  });

  protected readonly filtering = computed(
    () => this.filter() !== 'all' || this.tag() !== null || this.search().trim() !== '',
  );

  protected readonly mineCount = computed(
    () => this.boards().filter((b) => b.role === 'OWNER').length,
  );
  protected readonly sharedCount = computed(() => this.boards().length - this.mineCount());

  protected countFor(filter: Filter): number {
    if (filter === 'mine') return this.mineCount();
    if (filter === 'shared') return this.sharedCount();
    return this.boards().length;
  }

  protected chipFor(board: BoardSummary): Chip {
    if (board.role === 'EDITOR') return 'editor';
    if (board.role === 'VIEWER') return 'viewer';
    return board.shared ? 'shared' : 'private';
  }

  protected setSort(value: Sort): void {
    this.sort.set(value);
    try {
      localStorage.setItem(SORT_KEY, value);
    } catch {
      // sem armazenamento (aba anônima etc.): vale só nesta visita
    }
  }

  protected toggleTag(tag: string): void {
    this.tag.set(this.tag() && normalize(this.tag()!) === normalize(tag) ? null : tag);
  }

  protected isTagActive(tag: string): boolean {
    return this.tag() !== null && normalize(this.tag()!) === normalize(tag);
  }

  protected clearFilters(): void {
    this.filter.set('all');
    this.tag.set(null);
    this.search.set('');
  }

  editTags(board: BoardSummary): void {
    this.dialog
      .open<TagsDialog, TagsDialogData, string[]>(TagsDialog, {
        data: { board, allTags: this.allTags().map((t) => t.tag) },
        width: '600px',
        maxWidth: 'calc(100vw - 32px)',
        panelClass: 'va-dialog',
        autoFocus: '#tag-input',
      })
      .afterClosed()
      .subscribe((tags) => {
        if (!tags) return;
        this.boards.update((list) => list.map((b) => (b.id === board.id ? { ...b, tags } : b)));
        // Filtro por uma tag que deixou de existir
        const active = this.tag();
        if (active && !this.allTags().some((t) => normalize(t.tag) === normalize(active))) {
          this.tag.set(null);
        }
      });
  }

  ngOnInit(): void {
    this.load();
  }

  async load(): Promise<void> {
    this.loading.set(true);
    this.error.set(null);
    try {
      this.boards.set(await firstValueFrom(this.api.list()));
    } catch (err) {
      this.error.set(errorMessage(err, 'Não foi possível carregar as pranchas.'));
    } finally {
      this.loading.set(false);
    }
  }

  /** Cria e já abre no app para montar. */
  create(): void {
    this.dialog
      .open<NewBoardDialog, void, BoardSummary>(NewBoardDialog, {
        width: '520px',
        maxWidth: 'calc(100vw - 32px)',
        panelClass: 'va-dialog',
        autoFocus: '#board-title',
      })
      .afterClosed()
      .subscribe((board) => {
        if (board) this.router.navigate(['/pranchas', board.id]);
      });
  }

  share(board: BoardSummary): void {
    this.dialog
      .open<ShareDialog, ShareDialogData, boolean>(ShareDialog, {
        data: { board },
        width: '840px',
        panelClass: 'va-dialog',
        maxWidth: 'calc(100vw - 32px)',
        autoFocus: '#share-email',
      })
      .afterClosed()
      .subscribe((changed) => {
        if (changed) this.load();
      });
  }

  leave(board: BoardSummary): void {
    this.dialog
      .open<ConfirmDialog, ConfirmDialogData, boolean>(ConfirmDialog, {
        data: {
          title: 'Sair da prancha?',
          message: `"${board.title}" deixará de aparecer no portal e no app. Para voltar a ter acesso, o dono precisará compartilhar de novo.`,
          confirmLabel: 'Sair da prancha',
          danger: true,
        },
      })
      .afterClosed()
      .subscribe(async (confirmed) => {
        if (!confirmed) return;
        try {
          await firstValueFrom(this.api.leave(board.id));
          this.boards.update((list) => list.filter((b) => b.id !== board.id));
          this.snackBar.open('Você saiu da prancha.', 'OK', { duration: 4000 });
        } catch (err) {
          this.snackBar.open(errorMessage(err), 'OK', { duration: 6000 });
        }
      });
  }

  async duplicate(board: BoardSummary): Promise<void> {
    try {
      const copy = await firstValueFrom(this.api.duplicate(board.id));
      this.boards.update((list) => [copy, ...list]);
      this.snackBar.open(`Cópia criada: ${copy.title}`, 'OK', { duration: 4000 });
    } catch (err) {
      this.snackBar.open(errorMessage(err), 'OK', { duration: 6000 });
    }
  }

  remove(board: BoardSummary): void {
    this.dialog
      .open<ConfirmDialog, ConfirmDialogData, boolean>(ConfirmDialog, {
        data: {
          title: 'Excluir prancha?',
          message: `"${board.title}" será excluída para você e para todas as pessoas com quem foi compartilhada. Não dá para desfazer.`,
          confirmLabel: 'Excluir prancha',
          danger: true,
        },
      })
      .afterClosed()
      .subscribe(async (confirmed) => {
        if (!confirmed) return;
        try {
          await firstValueFrom(this.api.delete(board.id));
          this.boards.update((list) => list.filter((b) => b.id !== board.id));
          this.snackBar.open('Prancha excluída.', 'OK', { duration: 4000 });
        } catch (err) {
          this.snackBar.open(errorMessage(err), 'OK', { duration: 6000 });
        }
      });
  }
}

function loadSort(): Sort {
  try {
    const saved = localStorage.getItem(SORT_KEY);
    if (saved === 'name' || saved === 'newest' || saved === 'oldest') return saved;
  } catch {
    // sem armazenamento
  }
  return 'updated';
}

function comparator(sort: Sort): (a: BoardSummary, b: BoardSummary) => number {
  switch (sort) {
    case 'name':
      return (a, b) => a.title.localeCompare(b.title, 'pt-BR', { sensitivity: 'base' });
    case 'newest':
      return (a, b) => Date.parse(b.createdAt) - Date.parse(a.createdAt);
    case 'oldest':
      return (a, b) => Date.parse(a.createdAt) - Date.parse(b.createdAt);
    default:
      return (a, b) => Date.parse(b.updatedAt) - Date.parse(a.updatedAt);
  }
}

function normalize(value: string): string {
  return value.normalize('NFD').replace(/\p{Diacritic}/gu, '').toLowerCase().trim();
}
