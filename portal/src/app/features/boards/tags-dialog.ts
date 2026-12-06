import { Component, computed, inject, signal } from '@angular/core';
import { MatAutocompleteModule, MatAutocompleteSelectedEvent } from '@angular/material/autocomplete';
import { MatChipInputEvent, MatChipsModule } from '@angular/material/chips';
import { MAT_DIALOG_DATA, MatDialogModule, MatDialogRef } from '@angular/material/dialog';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatIconModule } from '@angular/material/icon';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { firstValueFrom } from 'rxjs';

import { errorMessage } from '../../core/api-error';
import { BoardsApi } from '../../core/boards-api';
import { BoardSummary } from '../../core/models';

export interface TagsDialogData {
  board: BoardSummary;
  /** Todas as tags que a conta já usa, para sugerir. */
  allTags: string[];
}

const MAX_TAGS = 10;
const MAX_LENGTH = 30;

/** Edita as tags pessoais de uma prancha. Fecha com a lista salva (ou nada). */
@Component({
  selector: 'app-tags-dialog',
  imports: [
    MatDialogModule,
    MatChipsModule,
    MatAutocompleteModule,
    MatFormFieldModule,
    MatIconModule,
    MatProgressSpinnerModule,
  ],
  template: `
    <div class="head">
      <div>
        <p class="eyebrow">Tags</p>
        <h2 mat-dialog-title>{{ data.board.title }}</h2>
      </div>
      <button type="button" class="va-round filled" aria-label="Fechar" mat-dialog-close>
        <mat-icon>close</mat-icon>
      </button>
    </div>

    <mat-dialog-content>
      <p class="hint">
        Só você vê estas tags. Use para organizar suas pranchas: por pessoa, escola, tema...
      </p>

      <mat-form-field class="field" subscriptSizing="dynamic">
        <mat-label>Tags</mat-label>
        <mat-chip-grid #grid aria-label="Tags da prancha">
          @for (tag of tags(); track tag) {
            <mat-chip-row (removed)="remove(tag)">
              {{ tag }}
              <button matChipRemove [attr.aria-label]="'Remover tag ' + tag">
                <mat-icon>cancel</mat-icon>
              </button>
            </mat-chip-row>
          }
          <input
            id="tag-input"
            placeholder="Nova tag..."
            [maxLength]="maxLength"
            [value]="draft()"
            (input)="draft.set($any($event.target).value)"
            [matChipInputFor]="grid"
            [matChipInputSeparatorKeyCodes]="separators"
            [matAutocomplete]="auto"
            (matChipInputTokenEnd)="addFromInput($event)"
          />
        </mat-chip-grid>
        <mat-autocomplete #auto="matAutocomplete" (optionSelected)="addFromOption($event)">
          @for (tag of suggestions(); track tag) {
            <mat-option [value]="tag">{{ tag }}</mat-option>
          }
        </mat-autocomplete>
      </mat-form-field>
      <p class="hint small">
        Enter ou vírgula para adicionar. Até {{ maxTags }} tags, com até {{ maxLength }} letras.
      </p>

      @if (error(); as message) {
        <p class="va-notice error" role="alert">
          <mat-icon aria-hidden="true">error_outline</mat-icon>
          {{ message }}
        </p>
      }
    </mat-dialog-content>

    <mat-dialog-actions align="end">
      <button type="button" class="va-btn outline" mat-dialog-close>Cancelar</button>
      <button type="button" class="va-btn dark" [disabled]="saving()" (click)="save()">
        @if (saving()) {
          <mat-spinner diameter="20" />
        } @else {
          Salvar
        }
      </button>
    </mat-dialog-actions>
  `,
  styles: `
    .head {
      display: flex;
      align-items: flex-start;
      gap: 16px;
      margin-bottom: 16px;

      > div {
        flex: 1;
        min-width: 0;
      }
    }
    .eyebrow {
      margin: 0 0 4px;
      font: 600 14px/1.2 var(--va-font-texto);
      letter-spacing: 0.08em;
      text-transform: uppercase;
      color: var(--va-terracota-texto);
    }
    h2[mat-dialog-title] {
      margin: 0;
      font: 700 28px/1.15 var(--va-font-titulo);
      color: var(--va-marinho);
      overflow-wrap: anywhere;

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

      &.small {
        margin-top: 8px;
        font-size: 14px;
      }
    }
    mat-dialog-actions {
      gap: 12px;
    }
  `,
})
export class TagsDialog {
  protected readonly data = inject<TagsDialogData>(MAT_DIALOG_DATA);
  private readonly api = inject(BoardsApi);
  private readonly dialogRef = inject<MatDialogRef<TagsDialog, string[]>>(MatDialogRef);

  protected readonly maxTags = MAX_TAGS;
  protected readonly maxLength = MAX_LENGTH;
  protected readonly separators = [13, 188]; // Enter, vírgula

  protected readonly tags = signal<string[]>([...this.data.board.tags]);
  protected readonly draft = signal('');
  protected readonly saving = signal(false);
  protected readonly error = signal<string | null>(null);

  // Só sugere enquanto digita: com o campo vazio, a lista aberta cobriria os botões
  protected readonly suggestions = computed(() => {
    const have = new Set(this.tags().map(key));
    const term = key(this.draft());
    if (!term) return [];
    return this.data.allTags.filter((t) => !have.has(key(t)) && key(t).includes(term));
  });

  protected addFromInput(event: MatChipInputEvent): void {
    this.add(event.value);
    event.chipInput.clear();
    this.draft.set('');
  }

  protected addFromOption(event: MatAutocompleteSelectedEvent): void {
    this.add(event.option.value);
    this.draft.set('');
    const input = document.getElementById('tag-input') as HTMLInputElement | null;
    if (input) input.value = '';
  }

  protected remove(tag: string): void {
    this.tags.update((list) => list.filter((t) => t !== tag));
  }

  private add(raw: string): void {
    const tag = raw.trim().replace(/\s+/g, ' ');
    if (!tag) return;
    if (this.tags().some((t) => key(t) === key(tag))) return;
    if (this.tags().length >= MAX_TAGS) {
      this.error.set(`Use no máximo ${MAX_TAGS} tags por prancha.`);
      return;
    }
    this.error.set(null);
    // Reaproveita a grafia de uma tag que já existe ("escola" → "Escola")
    const existing = this.data.allTags.find((t) => key(t) === key(tag));
    this.tags.update((list) => [...list, existing ?? tag.slice(0, MAX_LENGTH)]);
  }

  protected async save(): Promise<void> {
    // Texto digitado e não confirmado com Enter também entra
    if (this.draft().trim()) this.add(this.draft());
    this.saving.set(true);
    this.error.set(null);
    try {
      const saved = await firstValueFrom(this.api.updateTags(this.data.board.id, this.tags()));
      this.dialogRef.close(saved);
    } catch (err) {
      this.error.set(errorMessage(err));
    } finally {
      this.saving.set(false);
    }
  }
}

function key(tag: string): string {
  return tag.trim().toLocaleLowerCase('pt-BR');
}
