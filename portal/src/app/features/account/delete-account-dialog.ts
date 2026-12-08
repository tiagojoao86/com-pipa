import { Component, inject, signal } from '@angular/core';
import { MatDialogModule, MatDialogRef } from '@angular/material/dialog';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatIconModule } from '@angular/material/icon';
import { MatInputModule } from '@angular/material/input';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { firstValueFrom } from 'rxjs';

import { AccountApi } from '../../core/account-api';
import { errorMessage } from '../../core/api-error';

/** Confirma a exclusão da conta com a senha. Fecha com true se excluiu. */
@Component({
  selector: 'app-delete-account-dialog',
  imports: [
    MatDialogModule,
    MatFormFieldModule,
    MatIconModule,
    MatInputModule,
    MatProgressSpinnerModule,
  ],
  template: `
    <form (submit)="$event.preventDefault(); confirm()">
      <div class="head">
        <h2 mat-dialog-title>Excluir conta?</h2>
        <button type="button" class="va-round filled" aria-label="Fechar" mat-dialog-close>
          <mat-icon>close</mat-icon>
        </button>
      </div>

      <mat-dialog-content>
        <p>Isso apaga de vez:</p>
        <ul>
          <li>
            <strong>suas pranchas</strong>, também para as pessoas com quem você compartilhou (os
            tablets delas apagam na próxima sincronização);
          </li>
          <li>as fotos que você enviou, as tags e os seus dados de cadastro;</li>
          <li>o seu acesso às pranchas que outras pessoas compartilharam com você.</li>
        </ul>
        <p>
          Nos seus tablets, o app sai da conta. O que já estava neles continua lá, sem sincronizar.
          <strong>Não dá para desfazer.</strong>
        </p>

        <mat-form-field class="field" subscriptSizing="dynamic">
          <mat-label>Sua senha, para confirmar</mat-label>
          <input
            matInput
            id="delete-password"
            type="password"
            autocomplete="current-password"
            [value]="password()"
            (input)="password.set($any($event.target).value)"
          />
        </mat-form-field>

        @if (error(); as message) {
          <p class="va-notice error" role="alert">
            <mat-icon aria-hidden="true">error_outline</mat-icon>
            {{ message }}
          </p>
        }
      </mat-dialog-content>

      <mat-dialog-actions align="end">
        <button type="button" class="va-btn outline" mat-dialog-close>Cancelar</button>
        <button type="submit" class="va-btn danger" [disabled]="deleting() || !password()">
          @if (deleting()) {
            <mat-spinner diameter="20" />
          } @else {
            Excluir minha conta
          }
        </button>
      </mat-dialog-actions>
    </form>
  `,
  styles: `
    .head {
      display: flex;
      align-items: flex-start;
      gap: 16px;
      margin-bottom: 8px;
    }
    h2[mat-dialog-title] {
      flex: 1;
      margin: 0;
      font: 700 28px/1.15 var(--va-font-titulo);
      color: var(--va-marinho);

      &::before {
        display: none;
      }
    }
    p,
    li {
      color: var(--va-texto);
      line-height: 1.45;
    }
    ul {
      margin: 0 0 12px;
      padding-left: 20px;
    }
    li + li {
      margin-top: 6px;
    }
    .field {
      width: 100%;
      margin-top: 8px;
    }
    .va-notice {
      margin: 12px 0 0;
    }
    mat-dialog-actions {
      gap: 12px;
    }
  `,
})
export class DeleteAccountDialog {
  private readonly api = inject(AccountApi);
  private readonly dialogRef = inject<MatDialogRef<DeleteAccountDialog, boolean>>(MatDialogRef);

  protected readonly password = signal('');
  protected readonly deleting = signal(false);
  protected readonly error = signal<string | null>(null);

  protected async confirm(): Promise<void> {
    if (!this.password() || this.deleting()) return;
    this.deleting.set(true);
    this.error.set(null);
    try {
      await firstValueFrom(this.api.deleteAccount(this.password()));
      this.dialogRef.close(true);
    } catch (err) {
      this.error.set(errorMessage(err, 'Não foi possível excluir a conta.'));
      this.deleting.set(false);
    }
  }
}
