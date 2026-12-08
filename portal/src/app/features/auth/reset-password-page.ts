import { HttpClient } from '@angular/common/http';
import { Component, inject, OnInit, signal } from '@angular/core';
import {
  AbstractControl,
  FormBuilder,
  ReactiveFormsModule,
  ValidationErrors,
  Validators,
} from '@angular/forms';
import { MatButtonModule } from '@angular/material/button';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatIconModule } from '@angular/material/icon';
import { MatInputModule } from '@angular/material/input';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { Router, RouterLink } from '@angular/router';
import { firstValueFrom } from 'rxjs';

import { errorMessage } from '../../core/api-error';
import { AuthService } from '../../core/auth.service';
import { AuthFrame } from './auth-frame';

function passwordsMatch(group: AbstractControl): ValidationErrors | null {
  const password = group.get('password')?.value;
  const confirm = group.get('confirm')?.value;
  return password && confirm && password !== confirm ? { mismatch: true } : null;
}

/**
 * Link do e-mail de "Esqueci a senha": /redefinir-senha#codigo=...
 * O código vem no fragmento (o navegador não o envia ao servidor) e sai da
 * barra de endereço assim que a página abre.
 */
@Component({
  selector: 'app-reset-password-page',
  imports: [
    ReactiveFormsModule,
    AuthFrame,
    RouterLink,
    MatButtonModule,
    MatFormFieldModule,
    MatInputModule,
    MatIconModule,
    MatProgressSpinnerModule,
  ],
  template: `
    <app-auth-frame eyebrow="quase lá">
      <div>
        <h1>Criar nova senha</h1>
        <p class="va-auth-lead">A nova senha vale para o app e para o portal.</p>
      </div>

      @if (!code) {
        <p class="va-notice error" role="alert">
          <mat-icon aria-hidden="true">link_off</mat-icon>
          Este link está incompleto. Abra o link do e-mail de novo ou peça outro.
        </p>
        <a class="va-btn primary va-auth-submit" routerLink="/esqueci-senha">Pedir outro link</a>
      } @else {
        @if (error(); as message) {
          <p class="va-notice error" role="alert">
            <mat-icon aria-hidden="true">error_outline</mat-icon>
            {{ message }}
          </p>
        }

        <form [formGroup]="form" (ngSubmit)="submit()" novalidate>
          <mat-form-field>
            <mat-label>Nova senha</mat-label>
            <input
              matInput
              [type]="showPassword() ? 'text' : 'password'"
              formControlName="password"
              autocomplete="new-password"
              autofocus
            />
            <button
              mat-icon-button
              matSuffix
              type="button"
              (click)="showPassword.set(!showPassword())"
              [attr.aria-label]="showPassword() ? 'Esconder senha' : 'Mostrar senha'"
            >
              <mat-icon>{{ showPassword() ? 'visibility_off' : 'visibility' }}</mat-icon>
            </button>
            <mat-hint>Mínimo de 8 caracteres.</mat-hint>
            @if (form.controls.password.hasError('required')) {
              <mat-error>Informe a nova senha.</mat-error>
            } @else if (form.controls.password.invalid) {
              <mat-error>A senha deve ter entre 8 e 72 caracteres.</mat-error>
            }
          </mat-form-field>

          <mat-form-field>
            <mat-label>Confirmar nova senha</mat-label>
            <input
              matInput
              [type]="showPassword() ? 'text' : 'password'"
              formControlName="confirm"
              autocomplete="new-password"
            />
            @if (form.controls.confirm.hasError('required')) {
              <mat-error>Repita a nova senha.</mat-error>
            }
          </mat-form-field>
          @if (form.hasError('mismatch') && form.controls.confirm.touched) {
            <p class="va-notice error" role="alert">As senhas não conferem.</p>
          }

          <button class="va-btn primary va-auth-submit" type="submit" [disabled]="loading()">
            @if (loading()) {
              <mat-spinner diameter="20" />
            } @else {
              Salvar nova senha
            }
          </button>
        </form>
      }
    </app-auth-frame>
  `,
})
export class ResetPasswordPage implements OnInit {
  private readonly http = inject(HttpClient);
  private readonly router = inject(Router);
  private readonly auth = inject(AuthService);

  protected code: string | null = null;
  protected readonly form = inject(FormBuilder).nonNullable.group(
    {
      password: ['', [Validators.required, Validators.minLength(8), Validators.maxLength(72)]],
      confirm: ['', Validators.required],
    },
    { validators: passwordsMatch },
  );
  protected readonly loading = signal(false);
  protected readonly error = signal<string | null>(null);
  protected readonly showPassword = signal(false);

  ngOnInit(): void {
    this.code = new URLSearchParams(location.hash.slice(1)).get('codigo');
    // Tira o código da barra de endereço e do histórico
    history.replaceState(history.state, '', location.pathname);
  }

  async submit(): Promise<void> {
    if (this.form.invalid || this.loading() || !this.code) {
      this.form.markAllAsTouched();
      return;
    }
    this.loading.set(true);
    this.error.set(null);
    try {
      await firstValueFrom(
        this.http.post<void>('/api/v1/auth/reset-password', {
          token: this.code,
          newPassword: this.form.getRawValue().password,
        }),
      );
      // A troca encerra todas as sessões, inclusive uma aberta neste navegador
      this.auth.sessionExpired();
      await this.router.navigate(['/entrar'], { queryParams: { senha: 'nova' } });
    } catch (err) {
      this.error.set(errorMessage(err));
    } finally {
      this.loading.set(false);
    }
  }
}
