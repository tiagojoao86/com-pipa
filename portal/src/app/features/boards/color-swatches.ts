import { Component, input, model } from '@angular/core';
import { MatIconModule } from '@angular/material/icon';

import { argb } from './board-player';

/** Cores dos botões, as mesmas do app (button_editor_sheet.dart). null = sem cor. */
export const BUTTON_COLORS: (number | null)[] = [
  null,
  0xffffffff,
  0xffffebee, // vermelho claro
  0xfffff3e0, // laranja claro
  0xfffffde7, // amarelo claro
  0xffe8f5e9, // verde claro
  0xffe3f2fd, // azul claro
  0xfff3e5f5, // lilás claro
  0xfff5f5f5, // cinza claro
  0xffb0bec5, // cinza médio
];

/** Cores de fundo das páginas, as mesmas do app (page_settings_tab.dart). */
export const PAGE_COLORS: number[] = [
  0xffffffff,
  0xffe3f2fd, // azul claro
  0xffe8f5e9, // verde claro
  0xfffffde7, // amarelo claro
  0xfffce4ec, // rosa claro
  0xfff3e5f5, // lilás claro
  0xfffff3e0, // laranja claro
  0xfff5f5f5, // cinza claro
];

const NAMES: Record<number, string> = {
  0xffffffff: 'branco',
  0xffffebee: 'vermelho claro',
  0xfffff3e0: 'laranja claro',
  0xfffffde7: 'amarelo claro',
  0xffe8f5e9: 'verde claro',
  0xffe3f2fd: 'azul claro',
  0xfff3e5f5: 'lilás claro',
  0xfff5f5f5: 'cinza claro',
  0xffb0bec5: 'cinza médio',
  0xfffce4ec: 'rosa claro',
};

/** Escolha de cor em bolinhas (grupo de rádio acessível). */
@Component({
  selector: 'app-color-swatches',
  imports: [MatIconModule],
  template: `
    <div class="swatches" role="radiogroup" [attr.aria-label]="label()">
      @for (color of colors(); track color) {
        <button
          type="button"
          role="radio"
          class="swatch"
          [attr.aria-checked]="value() === color"
          [attr.aria-label]="name(color)"
          [title]="name(color)"
          [style.background]="css(color)"
          (click)="value.set(color)"
        >
          @if (color === null) {
            <mat-icon aria-hidden="true">block</mat-icon>
          } @else if (value() === color) {
            <mat-icon aria-hidden="true">check</mat-icon>
          }
        </button>
      }
    </div>
  `,
  styles: `
    .swatches {
      display: flex;
      flex-wrap: wrap;
      gap: 8px;
    }
    .swatch {
      display: grid;
      place-items: center;
      width: 44px;
      height: 44px;
      padding: 0;
      border: 1px solid #bdbdbd;
      border-radius: 50%;
      color: #555;
      cursor: pointer;

      &[aria-checked='true'] {
        border: 3px solid var(--va-mare);
      }
      .mat-icon {
        width: 20px;
        height: 20px;
        font-size: 20px;
      }
    }
  `,
})
export class ColorSwatches {
  readonly colors = input.required<(number | null)[]>();
  readonly label = input.required<string>();
  readonly value = model<number | null>(null);

  protected css(color: number | null): string {
    return argb(color, '#ffffff');
  }

  protected name(color: number | null): string {
    return color === null ? 'Sem cor (padrão)' : (NAMES[color] ?? 'Cor');
  }
}
