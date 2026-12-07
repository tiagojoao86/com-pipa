import {
  Component,
  computed,
  ElementRef,
  HostListener,
  inject,
  input,
  OnInit,
  signal,
  viewChild,
} from '@angular/core';
import { MatIconModule } from '@angular/material/icon';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { DomSanitizer, Title } from '@angular/platform-browser';
import { RouterLink } from '@angular/router';
import { firstValueFrom } from 'rxjs';

import { errorMessage } from '../../core/api-error';
import { BoardsApi } from '../../core/boards-api';
import { BoardRole } from '../../core/models';

/**
 * Página da prancha: o próprio app (Flutter compilado para web, em /app/)
 * numa moldura. Usar e editar são do app, como no tablet; para leitor o app
 * não deixa editar. Ver docs/APP_WEB_PLANO.md.
 */
@Component({
  selector: 'app-board-page',
  imports: [RouterLink, MatIconModule, MatProgressSpinnerModule],
  templateUrl: './board-page.html',
  styleUrl: './board-page.scss',
})
export class BoardPage implements OnInit {
  private readonly api = inject(BoardsApi);
  private readonly titleService = inject(Title);
  private readonly sanitizer = inject(DomSanitizer);

  readonly id = input.required<string>();
  protected readonly title = signal('');
  protected readonly role = signal<BoardRole | null>(null);
  protected readonly error = signal<string | null>(null);

  private readonly frame = viewChild<ElementRef<HTMLIFrameElement>>('app');
  protected readonly appUrl = computed(() =>
    this.sanitizer.bypassSecurityTrustResourceUrl(`/app/?prancha=${encodeURIComponent(this.id())}`),
  );

  async ngOnInit(): Promise<void> {
    try {
      const { board } = await firstValueFrom(this.api.info(this.id()));
      this.role.set(board.role);
      this.setTitle(board.title);
    } catch (err) {
      this.error.set(errorMessage(err, 'Não foi possível abrir a prancha.'));
    }
  }

  /** O app avisa quando o nome da prancha muda (renomeada nele ou no tablet). */
  @HostListener('window:message', ['$event'])
  protected onMessage(event: MessageEvent): void {
    const fromApp =
      event.origin === location.origin &&
      event.source === this.frame()?.nativeElement.contentWindow;
    if (!fromApp) {
      return;
    }
    let message: { tipo?: string; id?: string; titulo?: string };
    try {
      message = JSON.parse(String(event.data));
    } catch {
      return;
    }
    if (message.tipo === 'prancha' && message.id === this.id() && message.titulo) {
      this.setTitle(message.titulo);
    }
  }

  private setTitle(title: string): void {
    this.title.set(title);
    this.titleService.setTitle(`${title} · CAA`);
  }
}
