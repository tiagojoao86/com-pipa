import { Component, input, ViewEncapsulation } from '@angular/core';
import { MatIconModule } from '@angular/material/icon';

/**
 * Layout comum de Entrar e Criar conta: painel com o pattern da marca e a
 * coluna do formulário (projetada). Sem encapsulamento porque estiliza o
 * formulário projetado; tudo fica sob `.va-auth`.
 */
@Component({
  selector: 'app-auth-frame',
  imports: [MatIconModule],
  encapsulation: ViewEncapsulation.None,
  styleUrl: './auth-frame.scss',
  template: `
    <div class="va-auth">
      <section class="va-auth-panel">
        <div class="va-auth-pitch">
          <p class="va-auth-eyebrow">{{ eyebrow() }}</p>
          <p class="va-auth-claim">Suas pranchas guardadas e prontas para compartilhar.</p>
          <ul>
            <li>
              <mat-icon aria-hidden="true">check</mat-icon>
              O que você edita no tablet aparece aqui, e vice-versa.
            </li>
            <li>
              <mat-icon aria-hidden="true">check</mat-icon>
              Compartilhe com a família, a escola ou quem acompanha você.
            </li>
            <li>
              <mat-icon aria-hidden="true">check</mat-icon>
              Faça uma cópia de qualquer prancha e adapte do seu jeito.
            </li>
          </ul>
        </div>
      </section>

      <main class="va-auth-main">
        <div class="va-auth-column">
          <div class="va-auth-brand">
            <img src="brand/vila-azul-logo.png" alt="Vila Azul" height="72" />
            <span class="va-auth-divider" aria-hidden="true"></span>
            <span class="va-auth-name">CAA</span>
          </div>
          <ng-content />
        </div>
      </main>
    </div>
  `,
})
export class AuthFrame {
  readonly eyebrow = input.required<string>();
}
