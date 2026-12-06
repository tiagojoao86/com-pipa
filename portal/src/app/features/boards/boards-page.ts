import { DatePipe } from '@angular/common';
import { Component, computed, inject, OnInit, signal } from '@angular/core';
import { MatDialog } from '@angular/material/dialog';
import { MatDividerModule } from '@angular/material/divider';
import { MatIconModule } from '@angular/material/icon';
import { MatMenuModule } from '@angular/material/menu';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { MatSnackBar } from '@angular/material/snack-bar';
import { MatTooltipModule } from '@angular/material/tooltip';
import { RouterLink } from '@angular/router';
import { firstValueFrom } from 'rxjs';

import { AuthService } from '../../core/auth.service';
import { errorMessage } from '../../core/api-error';
import { BoardsApi } from '../../core/boards-api';
import { BoardSummary } from '../../core/models';
import { ConfirmDialog, ConfirmDialogData } from '../../shared/confirm-dialog';
import { ShareDialog, ShareDialogData } from './share-dialog';

type Filter = 'all' | 'mine' | 'shared';
type Chip = 'private' | 'shared' | 'editor' | 'viewer';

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

  protected readonly auth = inject(AuthService);

  protected readonly filters: { value: Filter; label: string }[] = [
    { value: 'all', label: 'Todas' },
    { value: 'mine', label: 'Minhas' },
    { value: 'shared', label: 'Compartilhadas comigo' },
  ];
  protected readonly boards = signal<BoardSummary[]>([]);
  protected readonly loading = signal(true);
  protected readonly error = signal<string | null>(null);
  protected readonly filter = signal<Filter>('all');
  protected readonly search = signal('');

  protected readonly visible = computed(() => {
    const term = normalize(this.search());
    return this.boards().filter((b) => {
      if (this.filter() === 'mine' && b.role !== 'OWNER') return false;
      if (this.filter() === 'shared' && b.role === 'OWNER') return false;
      return !term || normalize(b.title).includes(term);
    });
  });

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

function normalize(value: string): string {
  return value.normalize('NFD').replace(/\p{Diacritic}/gu, '').toLowerCase().trim();
}
