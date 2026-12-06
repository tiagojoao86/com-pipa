import { Component, computed, inject, input, OnInit, signal } from '@angular/core';
import { MatIconModule } from '@angular/material/icon';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { Title } from '@angular/platform-browser';
import { RouterLink } from '@angular/router';
import { firstValueFrom } from 'rxjs';

import { errorMessage } from '../../core/api-error';
import { BoardsApi } from '../../core/boards-api';
import { BoardContent, ROLE_LABELS } from '../../core/models';
import { Speech } from '../../core/speech';
import { BoardPlayer } from './board-player';

/**
 * Visualização da prancha (F4): como no tablet, com fala pelo navegador para
 * testar. O editor no navegador chega na F5 (docs/PORTAL_PLANO.md).
 */
@Component({
  selector: 'app-board-page',
  imports: [RouterLink, MatIconModule, MatProgressSpinnerModule, BoardPlayer],
  templateUrl: './board-page.html',
  styleUrl: './board-page.scss',
})
export class BoardPage implements OnInit {
  private readonly api = inject(BoardsApi);
  private readonly titleService = inject(Title);
  protected readonly speech = inject(Speech);

  readonly id = input.required<string>();
  protected readonly content = signal<BoardContent | null>(null);
  protected readonly error = signal<string | null>(null);
  protected readonly pageId = signal('');

  protected readonly pages = computed(() =>
    [...(this.content()?.pages ?? [])].sort((a, b) => a.sortOrder - b.sortOrder),
  );
  protected readonly roleLabels = ROLE_LABELS;

  async ngOnInit(): Promise<void> {
    try {
      const content = await firstValueFrom(this.api.content(this.id()));
      this.content.set(content);
      this.pageId.set(this.pages()[0]?.id ?? '');
      this.titleService.setTitle(`${content.board.title} · CAA`);
    } catch (err) {
      this.error.set(errorMessage(err, 'Não foi possível abrir a prancha.'));
    }
  }

  protected selectPage(event: Event): void {
    this.pageId.set((event.target as HTMLSelectElement).value);
  }
}
