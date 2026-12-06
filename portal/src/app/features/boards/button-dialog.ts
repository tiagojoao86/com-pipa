import { Component, computed, inject, signal } from '@angular/core';
import { MatCheckboxModule } from '@angular/material/checkbox';
import { MAT_DIALOG_DATA, MatDialog, MatDialogModule, MatDialogRef } from '@angular/material/dialog';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatIconModule } from '@angular/material/icon';
import { MatInputModule } from '@angular/material/input';
import { MatSelectModule } from '@angular/material/select';

import { ButtonFace } from '../../core/models';
import { Speech } from '../../core/speech';
import { argb, imageUrl, Slot } from './board-player';
import { BUTTON_COLORS, ColorSwatches } from './color-swatches';
import { PictogramDialog } from './pictogram-dialog';

export type EditableButton = ButtonFace & Partial<Slot>;

export interface ButtonDialogData {
  /** Grade (tem posição) ou barra lateral. */
  kind: 'grid' | 'sidebar';
  button: EditableButton;
  isNew: boolean;
  pages: { id: string; title: string }[];
  rows: number;
  cols: number;
  subPageCount: number;
}

export type ButtonDialogResult = { action: 'save'; button: EditableButton } | { action: 'delete' };

const range = (n: number) => Array.from({ length: n }, (_, i) => i);

/** Cria ou edita um botão (os mesmos campos do editor do app). */
@Component({
  selector: 'app-button-dialog',
  imports: [
    MatDialogModule,
    MatFormFieldModule,
    MatInputModule,
    MatSelectModule,
    MatCheckboxModule,
    MatIconModule,
    ColorSwatches,
  ],
  template: `
    <div class="va-dialog-head">
      <div>
        <p class="eyebrow">{{ data.kind === 'grid' ? 'Botão' : 'Barra lateral' }}</p>
        <h2 mat-dialog-title>{{ data.isNew ? 'Novo botão' : 'Editar botão' }}</h2>
      </div>
      <button type="button" class="va-round filled" aria-label="Fechar" mat-dialog-close>
        <mat-icon>close</mat-icon>
      </button>
    </div>

    <mat-dialog-content>
      <div class="columns">
        <div class="col">
          <mat-form-field subscriptSizing="dynamic">
            <mat-label>Texto no botão</mat-label>
            <input
              id="button-text"
              matInput
              required
              maxlength="500"
              [value]="text()"
              (input)="text.set($any($event.target).value)"
            />
            @if (submitted() && !text().trim()) {
              <mat-error>Escreva o texto do botão.</mat-error>
            }
          </mat-form-field>

          <mat-form-field subscriptSizing="dynamic">
            <mat-label>Texto falado (opcional)</mat-label>
            <input
              matInput
              maxlength="2000"
              [value]="tts()"
              (input)="tts.set($any($event.target).value)"
            />
            <mat-hint>Vazio: fala o texto do botão.</mat-hint>
          </mat-form-field>

          <button type="button" class="va-btn outline listen" (click)="listen()">
            <mat-icon aria-hidden="true">volume_up</mat-icon>
            Ouvir
          </button>

          <mat-checkbox [checked]="vocalize()" (change)="vocalize.set($event.checked)">
            Falar ao tocar{{ data.kind === 'grid' ? ' (e pôr na frase)' : '' }}
          </mat-checkbox>

          <mat-form-field subscriptSizing="dynamic">
            <mat-label>Ao tocar, abrir a página</mat-label>
            <mat-select [value]="navigate()" (valueChange)="navigate.set($event)">
              <mat-option [value]="null">Nenhuma (não navegar)</mat-option>
              @for (p of data.pages; track p.id) {
                <mat-option [value]="p.id">{{ p.title }}</mat-option>
              }
            </mat-select>
          </mat-form-field>

          @if (data.kind === 'grid') {
            <fieldset class="position">
              <legend class="va-field-label">Posição</legend>
              @if (data.subPageCount > 1) {
                <mat-form-field subscriptSizing="dynamic" class="sub">
                  <mat-label>Sub-página</mat-label>
                  <mat-select [value]="sub()" (valueChange)="sub.set($event)">
                    @for (i of subPages; track i) {
                      <mat-option [value]="i">{{ i + 1 }}</mat-option>
                    }
                  </mat-select>
                </mat-form-field>
              }
              <mat-form-field subscriptSizing="dynamic">
                <mat-label>Linha</mat-label>
                <mat-select [value]="row()" (valueChange)="row.set($event)">
                  @for (i of rows; track i) {
                    <mat-option [value]="i">{{ i + 1 }}</mat-option>
                  }
                </mat-select>
              </mat-form-field>
              <mat-form-field subscriptSizing="dynamic">
                <mat-label>Coluna</mat-label>
                <mat-select [value]="col()" (valueChange)="col.set($event)">
                  @for (i of cols; track i) {
                    <mat-option [value]="i">{{ i + 1 }}</mat-option>
                  }
                </mat-select>
              </mat-form-field>
            </fieldset>
            <p class="hint">Se já houver um botão nesta posição, os dois trocam de lugar.</p>
          }
        </div>

        <div class="col">
          <span class="va-field-label">Imagem</span>
          <div class="image-row">
            <div class="preview" [style.background]="bgCss()" [style.border-color]="borderCss()">
              @if (imageSrc(); as src) {
                <img [src]="src" alt="" />
              } @else if (image()) {
                <mat-icon aria-hidden="true">image_not_supported</mat-icon>
              }
              <span>{{ text() || 'Texto' }}</span>
            </div>
            <div class="image-actions">
              <button type="button" class="va-btn dark" (click)="pickPictogram()">
                <mat-icon aria-hidden="true">grid_view</mat-icon>
                {{ image() ? 'Trocar' : 'Escolher' }} pictograma
              </button>
              @if (image()) {
                <button type="button" class="va-btn outline" (click)="image.set(null)">
                  <mat-icon aria-hidden="true">hide_image</mat-icon>
                  Remover imagem
                </button>
              }
            </div>
          </div>

          <span class="va-field-label">Cor de fundo</span>
          <app-color-swatches label="Cor de fundo" [colors]="colors" [(value)]="bg" />
          <span class="va-field-label">Cor da borda</span>
          <app-color-swatches label="Cor da borda" [colors]="colors" [(value)]="border" />
        </div>
      </div>
    </mat-dialog-content>

    <mat-dialog-actions>
      @if (!data.isNew) {
        <button type="button" class="va-btn outline danger" (click)="dialogRef.close({ action: 'delete' })">
          <mat-icon aria-hidden="true">delete</mat-icon>
          Excluir
        </button>
      }
      <span class="spacer"></span>
      <button type="button" class="va-btn outline" mat-dialog-close>Cancelar</button>
      <button type="button" class="va-btn dark" (click)="save()">Salvar</button>
    </mat-dialog-actions>
  `,
  styles: `
    .columns {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
      gap: 24px 32px;
    }
    .col {
      display: flex;
      flex-direction: column;
      gap: 14px;
      min-width: 0;
    }
    .listen {
      align-self: flex-start;
    }
    .position {
      display: flex;
      flex-wrap: wrap;
      gap: 12px;
      margin: 0;
      padding: 0;
      border: 0;

      legend {
        padding: 0;
        margin-bottom: 14px;
      }
      mat-form-field {
        flex: 1 1 90px;
      }
      .sub {
        flex: 1.4 1 130px;
      }
    }
    .hint {
      margin: -6px 0 0;
      font-size: 13px;
      color: var(--va-texto-2);
    }
    .va-field-label {
      margin: 4px 0 0;
    }
    .image-row {
      display: flex;
      flex-wrap: wrap;
      align-items: center;
      gap: 16px;
    }
    .preview {
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      gap: 4px;
      width: 120px;
      height: 120px;
      padding: 6px;
      border: 2px solid;
      border-radius: 10px;
      box-sizing: border-box;
      color: #9e9e9e;

      img {
        flex: 1;
        min-height: 0;
        max-width: 100%;
        object-fit: contain;
      }
      span {
        max-width: 100%;
        overflow: hidden;
        color: #1a1a1a;
        font-weight: 500;
        text-overflow: ellipsis;
        white-space: nowrap;
      }
    }
    .image-actions {
      display: flex;
      flex-direction: column;
      gap: 8px;
    }
    .spacer {
      flex: 1;
    }
  `,
})
export class ButtonDialog {
  protected readonly data = inject<ButtonDialogData>(MAT_DIALOG_DATA);
  protected readonly dialogRef = inject<MatDialogRef<ButtonDialog, ButtonDialogResult>>(MatDialogRef);
  private readonly dialog = inject(MatDialog);
  private readonly speech = inject(Speech);

  private readonly b = this.data.button;
  protected readonly colors = BUTTON_COLORS;
  protected readonly rows = range(this.data.rows);
  protected readonly cols = range(this.data.cols);
  protected readonly subPages = range(this.data.subPageCount);

  protected readonly text = signal(this.b.textDisplay);
  protected readonly tts = signal(this.b.textTts ?? '');
  protected readonly image = signal(this.b.imageRef);
  protected readonly bg = signal(this.b.bgColor);
  protected readonly border = signal(this.b.borderColor);
  protected readonly vocalize = signal(this.b.actionVocalize);
  protected readonly navigate = signal(this.b.actionNavigateToPageId);
  protected readonly sub = signal(this.b.subPageIndex ?? 0);
  protected readonly row = signal(this.b.gridRow ?? 0);
  protected readonly col = signal(this.b.gridCol ?? 0);
  protected readonly submitted = signal(false);

  protected readonly imageSrc = computed(() => imageUrl(this.image()));
  protected readonly bgCss = computed(() => argb(this.bg(), '#ffffff'));
  protected readonly borderCss = computed(() => argb(this.border(), '#bdbdbd'));

  protected listen(): void {
    this.speech.speak(this.tts().trim() || this.text());
  }

  protected pickPictogram(): void {
    this.dialog
      .open(PictogramDialog, {
        data: { search: this.text().trim(), current: this.image() },
        width: '880px',
        panelClass: 'va-dialog',
        autoFocus: '#picto-search',
      })
      .afterClosed()
      .subscribe((ref) => {
        if (ref) {
          this.image.set(ref);
        }
      });
  }

  protected save(): void {
    this.submitted.set(true);
    const text = this.text().trim();
    if (!text) {
      document.getElementById('button-text')?.focus();
      return;
    }
    const button: EditableButton = {
      ...this.b,
      textDisplay: text,
      textTts: this.tts().trim() || null,
      imageRef: this.image(),
      bgColor: this.bg(),
      borderColor: this.border(),
      actionVocalize: this.vocalize(),
      actionNavigateToPageId: this.navigate(),
    };
    if (this.data.kind === 'grid') {
      Object.assign(button, { subPageIndex: this.sub(), gridRow: this.row(), gridCol: this.col() });
    }
    this.dialogRef.close({ action: 'save', button });
  }
}
