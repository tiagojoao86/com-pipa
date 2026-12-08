import { Component, inject, input, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { MatButtonModule } from '@angular/material/button';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatIconModule } from '@angular/material/icon';
import { MatInputModule } from '@angular/material/input';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { Router, RouterLink } from '@angular/router';

import { errorMessage } from '../../core/api-error';
import { AuthFrame } from './auth-frame';
import { AuthService } from '../../core/auth.service';

@Component({
  selector: 'app-login-page',
  imports: [
    ReactiveFormsModule,
    AuthFrame,
    RouterLink,
    MatFormFieldModule,
    MatInputModule,
    MatButtonModule,
    MatIconModule,
    MatProgressSpinnerModule,
  ],
  templateUrl: './login-page.html',
  styles: `
    .forgot {
      display: block;
      width: fit-content;
      margin: -4px 0 16px auto;
      color: var(--va-mare);
      font-weight: 600;
      text-decoration: underline;
      text-underline-offset: 3px;
    }
  `,
})
export class LoginPage {
  private readonly auth = inject(AuthService);
  private readonly router = inject(Router);

  /**
   * Query params: ?voltar=/rota&expirou=1 · ?excluida=1 (acabou de excluir a conta)
   * · ?senha=nova (acabou de criar uma nova senha)
   */
  readonly voltar = input<string>();
  readonly expirou = input<string>();
  readonly excluida = input<string>();
  readonly senha = input<string>();

  protected readonly form = inject(FormBuilder).nonNullable.group({
    email: ['', [Validators.required, Validators.email]],
    password: ['', Validators.required],
  });
  protected readonly loading = signal(false);
  protected readonly error = signal<string | null>(null);
  protected readonly showPassword = signal(false);

  async submit(): Promise<void> {
    if (this.form.invalid || this.loading()) {
      this.form.markAllAsTouched();
      return;
    }
    this.loading.set(true);
    this.error.set(null);
    try {
      const { email, password } = this.form.getRawValue();
      await this.auth.login(email, password);
      await this.router.navigateByUrl(this.safeReturnUrl());
    } catch (err) {
      this.error.set(errorMessage(err));
    } finally {
      this.loading.set(false);
    }
  }

  /** Só aceita rotas internas, para não virar um redirecionamento aberto. */
  private safeReturnUrl(): string {
    const url = this.voltar();
    return url && url.startsWith('/') && !url.startsWith('//') ? url : '/pranchas';
  }
}
