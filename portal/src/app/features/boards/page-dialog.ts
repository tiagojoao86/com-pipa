import { Component, inject, signal } from '@angular/core';
import { MatDialogModule, MAT_DIALOG_DATA, MatDialogRef } from '@angular/material/dialog';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatIconModule } from '@angular/material/icon';
import { MatInputModule } from '@angular/material/input';
import { MatRadioModule } from '@angular/material/radio';
import { MatSelectModule } from '@angular/material/select';

import { ContentPage } from '../../core/models';
import { ColorSwatches, PAGE_COLORS } from './color-swatches';

export type PageFields = Pick<ContentPage, 'title' | 'bgColor' | 'layoutRows' | 'layoutCols'>;

export interface PageDialogData {
  /** Ausente: nova página. */
  page?: PageFields;
  boardRows: number;
  boardCols: number;
}

/** Limites do app (CounterRow em settings_drawer.dart). */
export const LAYOUT_SIZES = [1, 2, 3, 4, 5, 6, 7, 8];

/** Cria ou configura uma página: nome, cor de fundo e layout. */
@Component({
  selector: 'app-page-dialog',
  imports: [
    MatDialogModule,
    MatFormFieldModule,
    MatInputModule,
    MatSelectModule,
    MatRadioModule,
    MatIconModule,
    ColorSwatches,
  ],
  template: `
    <div class="va-dialog-head">
      <div>
        <p class="eyebrow">Página</p>
        <h2 mat-dialog-title>{{ data.page ? 'Configurar página' : 'Nova página' }}</h2>
      </div>
      <button type="button" class="va-round filled" aria-label="Fechar" mat-dialog-close>
        <mat-icon>close</mat-icon>
      </button>
    </div>

    <mat-dialog-content class="body">
      <mat-form-field subscriptSizing="dynamic">
        <mat-label>Nome da página</mat-label>
        <input
          id="page-title"
          matInput
          required
          maxlength="200"
          [value]="title()"
          (input)="title.set($any($event.target).value)"
          (keydown.enter)="save()"
        />
        @if (submitted() && !title().trim()) {
          <mat-error>Dê um nome à página.</mat-error>
        }
      </mat-form-field>

      <div>
        <span class="va-field-label">Cor de fundo</span>
        <app-color-swatches label="Cor de fundo" [colors]="colors" [(value)]="bg" />
      </div>

      <div>
        <span class="va-field-label" id="layout-label">Layout</span>
        <mat-radio-group
          aria-labelledby="layout-label"
          [value]="custom()"
          (change)="custom.set($event.value)"
        >
          <mat-radio-button [value]="false">
            O da prancha ({{ data.boardRows }} × {{ data.boardCols }})
          </mat-radio-button>
          <mat-radio-button [value]="true">Próprio desta página</mat-radio-button>
        </mat-radio-group>
        @if (custom()) {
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
          <p class="hint">Botões fora do novo tamanho ficam guardados, mas não aparecem.</p>
        }
      </div>
    </mat-dialog-content>

    <mat-dialog-actions align="end">
      <button type="button" class="va-btn outline" mat-dialog-close>Cancelar</button>
      <button type="button" class="va-btn dark" (click)="save()">
        {{ data.page ? 'Salvar' : 'Criar página' }}
      </button>
    </mat-dialog-actions>
  `,
  styles: `
    .body {
      display: flex;
      flex-direction: column;
      gap: 20px;
    }
    mat-radio-group {
      display: flex;
      flex-direction: column;
    }
    .sizes {
      display: flex;
      gap: 12px;
      margin-top: 8px;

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
export class PageDialog {
  protected readonly data = inject<PageDialogData>(MAT_DIALOG_DATA);
  private readonly dialogRef = inject<MatDialogRef<PageDialog, PageFields>>(MatDialogRef);

  protected readonly colors = PAGE_COLORS;
  protected readonly sizes = LAYOUT_SIZES;
  private readonly page = this.data.page;

  protected readonly title = signal(this.page?.title ?? '');
  protected readonly bg = signal<number | null>(this.page?.bgColor ?? PAGE_COLORS[0]);
  protected readonly custom = signal(this.page?.layoutRows != null || this.page?.layoutCols != null);
  protected readonly rows = signal(this.page?.layoutRows ?? this.data.boardRows);
  protected readonly cols = signal(this.page?.layoutCols ?? this.data.boardCols);
  protected readonly submitted = signal(false);

  protected save(): void {
    this.submitted.set(true);
    const title = this.title().trim();
    if (!title) {
      document.getElementById('page-title')?.focus();
      return;
    }
    const custom = this.custom();
    this.dialogRef.close({
      title,
      bgColor: this.bg() ?? PAGE_COLORS[0],
      layoutRows: custom ? this.rows() : null,
      layoutCols: custom ? this.cols() : null,
    });
  }
}
