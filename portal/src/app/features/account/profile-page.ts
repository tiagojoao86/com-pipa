import { DatePipe } from '@angular/common';
import { Component, inject, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { MatButtonModule } from '@angular/material/button';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { MatSnackBar } from '@angular/material/snack-bar';
import { firstValueFrom } from 'rxjs';

import { AccountApi } from '../../core/account-api';
import { errorMessage } from '../../core/api-error';
import { AuthService } from '../../core/auth.service';

@Component({
  selector: 'app-profile-page',
  imports: [
    DatePipe,
    ReactiveFormsModule,
    MatFormFieldModule,
    MatInputModule,
    MatButtonModule,
    MatProgressSpinnerModule,
  ],
  templateUrl: './profile-page.html',
  styleUrl: './account.scss',
})
export class ProfilePage {
  protected readonly auth = inject(AuthService);
  private readonly api = inject(AccountApi);
  private readonly snackBar = inject(MatSnackBar);

  protected readonly form = inject(FormBuilder).nonNullable.group({
    name: [this.auth.user()?.name ?? '', Validators.maxLength(120)],
    nickname: [this.auth.user()?.nickname ?? '', Validators.maxLength(60)],
  });
  protected readonly saving = signal(false);
  protected readonly error = signal<string | null>(null);

  async save(): Promise<void> {
    if (this.form.invalid || this.saving()) {
      this.form.markAllAsTouched();
      return;
    }
    this.saving.set(true);
    this.error.set(null);
    try {
      const { name, nickname } = this.form.getRawValue();
      const me = await firstValueFrom(
        this.api.updateProfile({ name: name.trim() || null, nickname: nickname.trim() || null }),
      );
      this.auth.user.set(me);
      this.form.markAsPristine();
      this.snackBar.open('Dados salvos.', 'OK', { duration: 3000 });
    } catch (err) {
      this.error.set(errorMessage(err));
    } finally {
      this.saving.set(false);
    }
  }
}
