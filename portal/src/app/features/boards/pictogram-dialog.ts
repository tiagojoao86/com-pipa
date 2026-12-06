import { Component, computed, inject, signal } from '@angular/core';
import { MAT_DIALOG_DATA, MatDialogModule, MatDialogRef } from '@angular/material/dialog';
import { MatIconModule } from '@angular/material/icon';

import { PICTOGRAMS } from '../../core/pictograms';
import { imageUrl } from './board-player';

const CATEGORIES: Record<string, string> = {
  acoes: 'Ações',
  corpo: 'Corpo',
  substantivos: 'Coisas',
  adverbios: 'Palavras',
  adjetivos: 'Qualidades',
};

/** Sem acento e minúsculo, para a busca achar "agua" em "Água". */
const plain = (s: string) =>
  s
    .normalize('NFD')
    .replace(/[̀-ͯ]/g, '')
    .toLowerCase();

/**
 * Escolhe um pictograma do banco (o mesmo do app). Recebe o texto do botão
 * como busca inicial; fecha com o imageRef escolhido.
 */
@Component({
  selector: 'app-pictogram-dialog',
  imports: [MatDialogModule, MatIconModule],
  template: `
    <div class="va-dialog-head">
      <div>
        <p class="eyebrow">Banco de imagens</p>
        <h2 mat-dialog-title>Escolher pictograma</h2>
      </div>
      <button type="button" class="va-round filled" aria-label="Fechar" mat-dialog-close>
        <mat-icon>close</mat-icon>
      </button>
    </div>

    <mat-dialog-content>
      <div class="filters">
        <label class="search">
          <mat-icon aria-hidden="true">search</mat-icon>
          <span class="sr-only">Buscar pictograma</span>
          <input
            id="picto-search"
            type="search"
            placeholder="Buscar: comer, água, casa..."
            [value]="term()"
            (input)="term.set($any($event.target).value)"
          />
        </label>
        <div class="cats" role="group" aria-label="Categorias">
          <button type="button" class="va-tag" [class.active]="!category()" [attr.aria-pressed]="!category()" (click)="category.set(null)">
            Todas
          </button>
          @for (c of categories; track c.key) {
            <button
              type="button"
              class="va-tag"
              [class.active]="category() === c.key"
              [attr.aria-pressed]="category() === c.key"
              (click)="category.set(c.key)"
            >
              {{ c.label }}
            </button>
          }
        </div>
      </div>

      <ul class="results" aria-label="Pictogramas">
        @for (p of results(); track p.ref) {
          <li>
            <button
              type="button"
              class="picto"
              [class.current]="p.ref === data.current"
              [attr.aria-current]="p.ref === data.current"
              (click)="dialogRef.close(p.ref)"
            >
              <img [src]="url(p.ref)" alt="" loading="lazy" />
              <span>{{ p.label }}</span>
            </button>
          </li>
        } @empty {
          <li class="none">Nenhum pictograma com "{{ term() }}".</li>
        }
      </ul>
    </mat-dialog-content>
  `,
  styles: `
    .filters {
      display: flex;
      flex-direction: column;
      gap: 12px;
      margin-bottom: 16px;
    }
    .search {
      display: flex;
      align-items: center;
      gap: 8px;
      height: 48px;
      padding: 0 16px;
      border: 1.5px solid var(--va-borda-forte);
      border-radius: 999px;
      background: var(--mat-sys-surface-container-lowest);

      &:focus-within {
        outline: 2px solid var(--va-mare);
        outline-offset: 2px;
      }
      input {
        flex: 1;
        min-width: 0;
        border: 0;
        outline: 0;
        background: transparent;
        font: 400 16px var(--va-font-texto);
      }
    }
    .cats {
      display: flex;
      flex-wrap: wrap;
      gap: 8px;
    }
    .results {
      display: grid;
      grid-template-columns: repeat(auto-fill, minmax(110px, 1fr));
      gap: 10px;
      margin: 0;
      padding: 0;
      list-style: none;
    }
    .picto {
      display: flex;
      flex-direction: column;
      align-items: center;
      gap: 4px;
      width: 100%;
      padding: 8px;
      border: 2px solid var(--va-borda);
      border-radius: 12px;
      background: #fff;
      font: 500 14px var(--va-font-texto);
      color: var(--va-marinho);
      cursor: pointer;

      &:hover,
      &:focus-visible {
        border-color: var(--va-mare);
      }
      &.current {
        border-color: var(--va-mare);
        background: var(--va-nevoa-claro);
      }
      img {
        width: 100%;
        aspect-ratio: 1;
        object-fit: contain;
      }
    }
    .none {
      grid-column: 1 / -1;
      padding: 24px;
      text-align: center;
      color: var(--va-texto-2);
    }
  `,
})
export class PictogramDialog {
  protected readonly data = inject<{ search: string; current: string | null }>(MAT_DIALOG_DATA);
  protected readonly dialogRef = inject<MatDialogRef<PictogramDialog, string>>(MatDialogRef);

  protected readonly categories = Object.entries(CATEGORIES).map(([key, label]) => ({ key, label }));
  // Começa buscando pelo texto do botão, se ele achar algo
  protected readonly term = signal(matches(this.data.search, null).length ? this.data.search : '');
  protected readonly category = signal<string | null>(null);
  protected readonly url = imageUrl;

  protected readonly results = computed(() => matches(this.term(), this.category()));
}

function matches(rawTerm: string, category: string | null) {
  const term = plain(rawTerm.trim());
  return PICTOGRAMS.filter(
    (p) =>
      (!category || p.category === category) &&
      (!term || [p.label, ...p.synonyms].some((w) => plain(w).includes(term))),
  );
}
