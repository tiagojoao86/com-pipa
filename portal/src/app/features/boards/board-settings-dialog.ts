import { Component, inject, signal } from '@angular/core';
import { MatDialogModule, MAT_DIALOG_DATA, MatDialogRef } from '@angular/material/dialog';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatIconModule } from '@angular/material/icon';
import { MatInputModule } from '@angular/material/input';
import { MatSelectModule } from '@angular/material/select';
import { MatSlideToggleModule } from '@angular/material/slide-toggle';

import { BoardContent } from '../../core/models';
import { LAYOUT_SIZES } from './page-dialog';

type Board = BoardContent['board'];
export type BoardSettings = Pick<
  Board,
  'title' | 'showActivityBar' | 'showSidebar' | 'sidebarRows' | 'defaultLayoutRows' | 'defaultLayoutCols'
>;

/** Limites do app (board_settings_tab.dart). */
const SIDEBAR_ROWS = [2, 3, 4, 5, 6, 7, 8, 9, 10];

/** Nome, barras e layout padrão da prancha. */
@Component({
  selector: 'app-board-settings-dialog',
  imports: [
    MatDialogModule,
    MatFormFieldModule,
    MatInputModule,
    MatSelectModule,
    MatSlideToggleModule,
    MatIconModule,
  ],
  template: `
    <div class="va-dialog-head">
      <div>
        <p class="eyebrow">Prancha</p>
        <h2 mat-dialog-title>Configurar prancha</h2>
      </div>
      <button type="button" class="va-round filled" aria-label="Fechar" mat-dialog-close>
        <mat-icon>close</mat-icon>
      </button>
    </div>

    <mat-dialog-content class="body">
      <mat-form-field subscriptSizing="dynamic">
        <mat-label>Nome da prancha</mat-label>
        <input
          id="board-title"
          matInput
          required
          maxlength="200"
          [value]="title()"
          (input)="title.set($any($event.target).value)"
        />
        @if (submitted() && !title().trim()) {
          <mat-error>Dê um nome à prancha.</mat-error>
        }
      </mat-form-field>

      <mat-slide-toggle [checked]="activityBar()" (change)="activityBar.set($event.checked)">
        Barra de frase (Falar e Limpar)
      </mat-slide-toggle>

      <div class="group">
        <mat-slide-toggle [checked]="sidebar()" (change)="sidebar.set($event.checked)">
          Barra lateral
        </mat-slide-toggle>
        @if (sidebar()) {
          <mat-form-field subscriptSizing="dynamic" class="narrow">
            <mat-label>Botões visíveis na barra lateral</mat-label>
            <mat-select [value]="sidebarRows()" (valueChange)="sidebarRows.set($event)">
              @for (n of sidebarSizes; track n) {
                <mat-option [value]="n">{{ n }}</mat-option>
              }
            </mat-select>
          </mat-form-field>
        }
      </div>

      <div>
        <span class="va-field-label">Layout padrão das páginas</span>
        <div class="sizes">
          <mat-form-field subscriptSizing="dynamic">
            <mat-label>Linhas</mat-label>
            <mat-select [value]="rows()" (valueChange)="rows.set($event)">
              @for (n of sizes; track n) {
                <mat-option [value]="n">{{ n }}</mat-option>
              }
            </mat-select>
          </mat-form-field>
          <mat-form-field subscriptSizing="dynamic">
            <mat-label>Colunas</mat-label>
            <mat-select [value]="cols()" (valueChange)="cols.set($event)">
              @for (n of sizes; track n) {
                <mat-option [value]="n">{{ n }}</mat-option>
              }
            </mat-select>
          </mat-form-field>
        </div>
        <p class="hint">Vale para as páginas que não têm layout próprio.</p>
      </div>
    </mat-dialog-content>

    <mat-dialog-actions align="end">
      <button type="button" class="va-btn outline" mat-dialog-close>Cancelar</button>
      <button type="button" class="va-btn dark" (click)="save()">Salvar</button>
    </mat-dialog-actions>
  `,
  styles: `
    .body {
      display: flex;
      flex-direction: column;
      gap: 20px;
    }
    .group {
      display: flex;
      flex-direction: column;
      gap: 12px;
    }
    .narrow {
      max-width: 280px;
    }
    .sizes {
      display: flex;
      gap: 12px;

      mat-form-field {
        flex: 1;
      }
    }
    .hint {
      margin: 8px 0 0;
      font-size: 13px;
      color: var(--va-texto-2);
    }
  `,
})
export class BoardSettingsDialog {
  private readonly board = inject<Board>(MAT_DIALOG_DATA);
  private readonly dialogRef = inject<MatDialogRef<BoardSettingsDialog, BoardSettings>>(MatDialogRef);

  protected readonly sizes = LAYOUT_SIZES;
  protected readonly sidebarSizes = SIDEBAR_ROWS;

  protected readonly title = signal(this.board.title);
  protected readonly activityBar = signal(this.board.showActivityBar);
  protected readonly sidebar = signal(this.board.showSidebar);
  protected readonly sidebarRows = signal(this.board.sidebarRows);
  protected readonly rows = signal(this.board.defaultLayoutRows);
  protected readonly cols = signal(this.board.defaultLayoutCols);
  protected readonly submitted = signal(false);

  protected save(): void {
    this.submitted.set(true);
    const title = this.title().trim();
    if (!title) {
      document.getElementById('board-title')?.focus();
      return;
    }
    this.dialogRef.close({
      title,
      showActivityBar: this.activityBar(),
      showSidebar: this.sidebar(),
      sidebarRows: this.sidebarRows(),
      defaultLayoutRows: this.rows(),
      defaultLayoutCols: this.cols(),
    });
  }
}
