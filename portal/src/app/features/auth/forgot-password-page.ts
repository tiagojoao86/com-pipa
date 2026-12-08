import { HttpClient } from '@angular/common/http';
import { Component, inject, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatIconModule } from '@angular/material/icon';
import { MatInputModule } from '@angular/material/input';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { RouterLink } from '@angular/router';
import { firstValueFrom } from 'rxjs';

import { errorMessage } from '../../core/api-error';
import { AuthFrame } from './auth-frame';

/** Pede o link para criar uma nova senha (o app do tablet também abre esta página). */
@Component({
  selector: 'app-forgot-password-page',
  imports: [
    ReactiveFormsModule,
    AuthFrame,
    RouterLink,
    MatFormFieldModule,
    MatInputModule,
    MatIconModule,
    MatProgressSpinnerModule,
  ],
  template: `
    <app-auth-frame eyebrow="acontece com todo mundo">
      <div>
        <h1>Esqueci a senha</h1>
        <p class="va-auth-lead">
          Informe o e-mail da sua conta. Vamos mandar um link para você criar uma nova senha, que
          vale para o app e para o portal.
        </p>
      </div>

      @if (sentTo(); as address) {
        <p class="va-notice" role="status">
          <mat-icon aria-hidden="true">mark_email_read</mat-icon>
          <span>
            Se existir uma conta com <strong>{{ address }}</strong>, o link chega em alguns minutos.
            Ele vale por 1 hora. Confira também a caixa de spam.
          </span>
        </p>
        <a class="va-btn primary va-auth-submit" routerLink="/entrar">Voltar para entrar</a>
      } @else {
        @if (error(); as message) {
          <p class="va-notice error" role="alert">
            <mat-icon aria-hidden="true">error_outline</mat-icon>
            {{ message }}
          </p>
        }

        <form [formGroup]="form" (ngSubmit)="submit()" novalidate>
          <mat-form-field>
            <mat-label>E-mail</mat-label>
            <input matInput type="email" formControlName="email" autocomplete="email" autofocus />
            @if (form.controls.email.hasError('required')) {
              <mat-error>Informe o e-mail.</mat-error>
            } @else if (form.controls.email.hasError('email')) {
              <mat-error>E-mail inválido.</mat-error>
            }
          </mat-form-field>

          <button class="va-btn primary va-auth-submit" type="submit" [disabled]="loading()">
            @if (loading()) {
              <mat-spinner diameter="20" />
            } @else {
              Enviar link
            }
          </button>
        </form>

        <div class="va-auth-switch">
          <span>Lembrou a senha?</span>
          <a class="va-btn outline" routerLink="/entrar">Entrar</a>
        </div>
      }
    </app-auth-frame>
  `,
})
export class ForgotPasswordPage {
  private readonly http = inject(HttpClient);

  protected readonly form = inject(FormBuilder).nonNullable.group({
    email: ['', [Validators.required, Validators.email]],
  });
  protected readonly loading = signal(false);
  protected readonly error = signal<string | null>(null);
  protected readonly sentTo = signal<string | null>(null);

  async submit(): Promise<void> {
    if (this.form.invalid || this.loading()) {
      this.form.markAllAsTouched();
      return;
    }
    this.loading.set(true);
    this.error.set(null);
    try {
      const email = this.form.getRawValue().email.trim();
      await firstValueFrom(this.http.post<void>('/api/v1/auth/forgot-password', { email }));
      this.sentTo.set(email);
    } catch (err) {
      this.error.set(errorMessage(err));
    } finally {
      this.loading.set(false);
    }
  }
}
