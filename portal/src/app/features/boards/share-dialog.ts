import { Component, computed, inject, OnInit, signal } from '@angular/core';
import { FormBuilder, FormGroupDirective, ReactiveFormsModule, Validators } from '@angular/forms';
import { MAT_DIALOG_DATA, MatDialogModule, MatDialogRef } from '@angular/material/dialog';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatIconModule } from '@angular/material/icon';
import { MatInputModule } from '@angular/material/input';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { MatSelectModule } from '@angular/material/select';
import { MatTooltipModule } from '@angular/material/tooltip';
import { firstValueFrom } from 'rxjs';

import { errorMessage } from '../../core/api-error';
import { AuthService } from '../../core/auth.service';
import { BoardsApi } from '../../core/boards-api';
import { BoardSummary, Member, MemberRole } from '../../core/models';

export interface ShareDialogData {
  board: BoardSummary;
}

/** Fecha com `true` se o compartilhamento mudou (para recarregar a lista). */
@Component({
  selector: 'app-share-dialog',
  imports: [
    ReactiveFormsModule,
    MatDialogModule,
    MatFormFieldModule,
    MatInputModule,
    MatSelectModule,
    MatIconModule,
    MatProgressSpinnerModule,
    MatTooltipModule,
  ],
  templateUrl: './share-dialog.html',
  styleUrl: './share-dialog.scss',
})
export class ShareDialog implements OnInit {
  protected readonly data = inject<ShareDialogData>(MAT_DIALOG_DATA);
  private readonly api = inject(BoardsApi);
  private readonly dialogRef = inject<MatDialogRef<ShareDialog, boolean>>(MatDialogRef);

  protected readonly auth = inject(AuthService);

  /** Rótulos só deste diálogo; a lista continua com editor/leitor. */
  protected readonly roles: { value: MemberRole; label: string }[] = [
    { value: 'EDITOR', label: 'Pode editar' },
    { value: 'VIEWER', label: 'Só visualizar' },
  ];

  /** Só o dono abre este diálogo: a primeira linha é a conta logada. */
  protected readonly ownerName = computed(
    () => this.auth.user()?.name || this.auth.displayName(),
  );
  protected readonly ownerInitial = computed(() => this.ownerName().charAt(0).toUpperCase());

  protected readonly form = inject(FormBuilder).nonNullable.group({
    email: ['', [Validators.required, Validators.email]],
    role: ['EDITOR' as MemberRole, Validators.required],
  });
  protected readonly members = signal<Member[]>([]);
  protected readonly loading = signal(true);
  protected readonly saving = signal(false);
  protected readonly error = signal<string | null>(null);
  private changed = false;

  constructor() {
    // Esc e clique fora fecham como "Concluído" (avisando se algo mudou)
    this.dialogRef.disableClose = true;
    this.dialogRef.backdropClick().subscribe(() => this.close());
    this.dialogRef.keydownEvents().subscribe((event) => {
      if (event.key === 'Escape') this.close();
    });
  }

  /** Cor do avatar por hash do e-mail; todas com contraste ≥ 4.5:1 para branco. */
  protected avatarColor(email: string): string {
    const colors = ['var(--va-mare)', 'var(--va-oliva-texto)', 'var(--va-terracota-texto)'];
    let hash = 0;
    for (const ch of email) hash = (hash * 31 + ch.charCodeAt(0)) | 0;
    return colors[Math.abs(hash) % colors.length];
  }

  async ngOnInit(): Promise<void> {
    try {
      this.members.set(await firstValueFrom(this.api.members(this.data.board.id)));
    } catch (err) {
      this.error.set(errorMessage(err, 'Não foi possível carregar as pessoas.'));
    } finally {
      this.loading.set(false);
    }
  }

  async add(formDir: FormGroupDirective): Promise<void> {
    if (this.form.invalid || this.saving()) {
      this.form.markAllAsTouched();
      return;
    }
    this.saving.set(true);
    this.error.set(null);
    try {
      const { email, role } = this.form.getRawValue();
      const member = await firstValueFrom(this.api.addMember(this.data.board.id, email, role));
      this.members.update((list) => [...list, member]);
      // resetForm também limpa o estado "enviado", senão o campo vazio aparece em vermelho
      formDir.resetForm({ email: '', role });
      this.changed = true;
    } catch (err) {
      this.error.set(errorMessage(err));
    } finally {
      this.saving.set(false);
    }
  }

  async changeRole(member: Member, role: MemberRole): Promise<void> {
    if (member.role === role) return;
    this.error.set(null);
    try {
      const updated = await firstValueFrom(
        this.api.changeRole(this.data.board.id, member.id, role),
      );
      this.members.update((list) => list.map((m) => (m.id === updated.id ? updated : m)));
      this.changed = true;
    } catch (err) {
      this.error.set(errorMessage(err));
      // Força o select a voltar para o valor anterior
      this.members.update((list) => [...list]);
    }
  }

  async remove(member: Member): Promise<void> {
    this.error.set(null);
    try {
      await firstValueFrom(this.api.removeMember(this.data.board.id, member.id));
      this.members.update((list) => list.filter((m) => m.id !== member.id));
      this.changed = true;
    } catch (err) {
      this.error.set(errorMessage(err));
    }
  }

  close(): void {
    this.dialogRef.close(this.changed);
  }
}
