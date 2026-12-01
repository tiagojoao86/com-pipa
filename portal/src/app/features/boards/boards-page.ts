import { DatePipe } from '@angular/common';
import { Component, computed, inject, OnInit, signal } from '@angular/core';
import { MatButtonModule } from '@angular/material/button';
import { MatButtonToggleModule } from '@angular/material/button-toggle';
import { MatDialog } from '@angular/material/dialog';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatIconModule } from '@angular/material/icon';
import { MatInputModule } from '@angular/material/input';
import { MatMenuModule } from '@angular/material/menu';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { MatSnackBar } from '@angular/material/snack-bar';
import { MatTooltipModule } from '@angular/material/tooltip';
import { firstValueFrom } from 'rxjs';

import { errorMessage } from '../../core/api-error';
import { BoardsApi } from '../../core/boards-api';
import { BoardSummary, ROLE_LABELS } from '../../core/models';
import { ConfirmDialog, ConfirmDialogData } from '../../shared/confirm-dialog';
import { ShareDialog, ShareDialogData } from './share-dialog';

type Filter = 'all' | 'mine' | 'shared';

@Component({
  selector: 'app-boards-page',
  imports: [
    DatePipe,
    MatButtonModule,
    MatButtonToggleModule,
    MatFormFieldModule,
    MatIconModule,
    MatInputModule,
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

  protected readonly roleLabels = ROLE_LABELS;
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
        width: '560px',
        maxWidth: 'calc(100vw - 32px)',
        autoFocus: 'first-tabbable',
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
}

function normalize(value: string): string {
  return value.normalize('NFD').replace(/\p{Diacritic}/gu, '').toLowerCase().trim();
}
