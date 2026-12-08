import { Component, inject, signal } from '@angular/core';
import { MatDialogModule, MatDialogRef } from '@angular/material/dialog';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatIconModule } from '@angular/material/icon';
import { MatInputModule } from '@angular/material/input';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { firstValueFrom } from 'rxjs';

import { errorMessage } from '../../core/api-error';
import { BoardsApi } from '../../core/boards-api';
import { BoardSummary } from '../../core/models';

const MAX_LENGTH = 200;

/**
 * Cria uma prancha vazia, com a primeira página (igual ao "Nova prancha" do
 * app). Fecha com a prancha criada (ou nada).
 */
@Component({
  selector: 'app-new-board-dialog',
  imports: [
    MatDialogModule,
    MatFormFieldModule,
    MatIconModule,
    MatInputModule,
    MatProgressSpinnerModule,
  ],
  template: `
    <form (submit)="$event.preventDefault(); create()">
      <div class="head">
        <h2 mat-dialog-title>Nova prancha</h2>
        <button type="button" class="va-round filled" aria-label="Fechar" mat-dialog-close>
          <mat-icon>close</mat-icon>
        </button>
      </div>

      <mat-dialog-content>
        <p class="hint">
          A prancha começa com uma página vazia e abre em seguida para você montar. Ela também
          aparece no app do tablet na próxima sincronização.
        </p>

        <mat-form-field class="field" subscriptSizing="dynamic">
          <mat-label>Nome da prancha</mat-label>
          <input
            matInput
            id="board-title"
            autocomplete="off"
            [maxLength]="maxLength"
            [value]="title()"
            (input)="title.set($any($event.target).value)"
          />
        </mat-form-field>

        @if (error(); as message) {
          <p class="va-notice error" role="alert">
            <mat-icon aria-hidden="true">error_outline</mat-icon>
            {{ message }}
          </p>
        }
      </mat-dialog-content>

      <mat-dialog-actions align="end">
        <button type="button" class="va-btn outline" mat-dialog-close>Cancelar</button>
        <button type="submit" class="va-btn dark" [disabled]="saving() || !title().trim()">
          @if (saving()) {
            <mat-spinner diameter="20" />
          } @else {
            Criar e abrir
          }
        </button>
      </mat-dialog-actions>
    </form>
  `,
  styles: `
    .head {
      display: flex;
      align-items: flex-start;
      gap: 16px;
      margin-bottom: 16px;
    }
    h2[mat-dialog-title] {
      flex: 1;
      margin: 0;
      font: 700 28px/1.15 var(--va-font-titulo);
      color: var(--va-marinho);

      &::before {
        display: none;
      }
    }
    .field {
      width: 100%;
    }
    .hint {
      margin: 0 0 16px;
      color: var(--va-texto-2);
    }
    .va-notice {
      margin: 12px 0 0;
    }
    mat-dialog-actions {
      gap: 12px;
    }
  `,
})
export class NewBoardDialog {
  private readonly api = inject(BoardsApi);
  private readonly dialogRef = inject<MatDialogRef<NewBoardDialog, BoardSummary>>(MatDialogRef);

  protected readonly maxLength = MAX_LENGTH;
  protected readonly title = signal('');
  protected readonly saving = signal(false);
  protected readonly error = signal<string | null>(null);

  protected async create(): Promise<void> {
    const title = this.title().trim();
    if (!title || this.saving()) return;
    this.saving.set(true);
    this.error.set(null);
    try {
      this.dialogRef.close(await firstValueFrom(this.api.create(title)));
    } catch (err) {
      this.error.set(errorMessage(err, 'Não foi possível criar a prancha.'));
      this.saving.set(false);
    }
  }
}
