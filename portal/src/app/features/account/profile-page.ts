import { DatePipe } from '@angular/common';
import { Component, inject, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { MatDialog } from '@angular/material/dialog';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { MatSnackBar } from '@angular/material/snack-bar';
import { Router } from '@angular/router';
import { firstValueFrom } from 'rxjs';

import { AccountApi } from '../../core/account-api';
import { errorMessage } from '../../core/api-error';
import { AuthService } from '../../core/auth.service';
import { DeleteAccountDialog } from './delete-account-dialog';

@Component({
  selector: 'app-profile-page',
  imports: [
    DatePipe,
    ReactiveFormsModule,
    MatFormFieldModule,
    MatInputModule,
    MatProgressSpinnerModule,
  ],
  templateUrl: './profile-page.html',
  styleUrl: './account.scss',
})
export class ProfilePage {
  protected readonly auth = inject(AuthService);
  private readonly api = inject(AccountApi);
  private readonly snackBar = inject(MatSnackBar);
  private readonly dialog = inject(MatDialog);
  private readonly router = inject(Router);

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

  deleteAccount(): void {
    this.dialog
      .open<DeleteAccountDialog, void, boolean>(DeleteAccountDialog, {
        width: '560px',
        maxWidth: 'calc(100vw - 32px)',
        panelClass: 'va-dialog',
        autoFocus: '#delete-password',
      })
      .afterClosed()
      .subscribe(async (deleted) => {
        if (!deleted) return;
        // O servidor já encerrou a sessão
        this.auth.sessionExpired();
        await this.router.navigate(['/entrar'], { queryParams: { excluida: 1 } });
      });
  }
}
