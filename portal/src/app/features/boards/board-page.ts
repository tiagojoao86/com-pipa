import { Component, inject, input, OnInit, signal } from '@angular/core';
import { MatIconModule } from '@angular/material/icon';
import { RouterLink } from '@angular/router';
import { firstValueFrom } from 'rxjs';

import { errorMessage } from '../../core/api-error';
import { BoardsApi } from '../../core/boards-api';

/**
 * Página da prancha. Provisória: a visualização no navegador chega na F4 e o
 * editor na F5 (docs/PORTAL_PLANO.md). A rota já fica no lugar.
 */
@Component({
  selector: 'app-board-page',
  imports: [RouterLink, MatIconModule],
  template: `
    <a class="va-btn outline back" routerLink="/pranchas">
      <mat-icon aria-hidden="true">arrow_back</mat-icon>
      Voltar
    </a>
    @if (error(); as message) {
      <div class="va-state" role="alert">
        <mat-icon aria-hidden="true">cloud_off</mat-icon>
        <p>{{ message }}</p>
      </div>
    } @else {
      <h1 class="va-page-title">{{ title() || 'Prancha' }}</h1>
      <div class="va-state dashed">
        <img src="brand/vila-azul-simbolo.png" alt="" height="64" />
        <p>
          A visualização da prancha no navegador está chegando. Por enquanto, use a prancha no
          app.
        </p>
      </div>
    }
  `,
  styles: `
    .back {
      margin-bottom: 28px;
    }
  `,
})
export class BoardPage implements OnInit {
  private readonly api = inject(BoardsApi);

  readonly id = input.required<string>();
  protected readonly title = signal('');
  protected readonly error = signal<string | null>(null);

  async ngOnInit(): Promise<void> {
    try {
      const content = await firstValueFrom(this.api.content(this.id()));
      this.title.set(content.board.title);
    } catch (err) {
      this.error.set(errorMessage(err, 'Não foi possível abrir a prancha.'));
    }
  }
}
