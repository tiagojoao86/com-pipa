import { HttpClient } from '@angular/common/http';
import { computed, inject, Injectable, signal } from '@angular/core';
import { firstValueFrom } from 'rxjs';

import { Me } from './models';

/**
 * Sessão do portal. A autenticação é um cookie HttpOnly definido pelo backend;
 * o portal nunca vê nem guarda token. O cookie XSRF-TOKEN é lido e enviado
 * automaticamente pelo HttpClient em POST/PATCH/DELETE.
 */
@Injectable({ providedIn: 'root' })
export class AuthService {
  private readonly http = inject(HttpClient);

  readonly user = signal<Me | null>(null);
  readonly isLoggedIn = computed(() => this.user() !== null);
  readonly displayName = computed(() => {
    const u = this.user();
    return u ? u.nickname || u.name || u.email : '';
  });

  /** Chamado ao iniciar o app: obtém o cookie CSRF e verifica se já existe sessão. */
  async init(): Promise<void> {
    try {
      await firstValueFrom(this.http.get('/api/v1/auth/csrf'));
      this.user.set(await firstValueFrom(this.http.get<Me>('/api/v1/me')));
    } catch {
      this.user.set(null);
    }
  }

  async login(email: string, password: string): Promise<void> {
    this.user.set(
      await firstValueFrom(this.http.post<Me>('/api/v1/auth/session', { email, password })),
    );
  }

  async register(data: { name: string; email: string; password: string }): Promise<void> {
    await firstValueFrom(this.http.post<Me>('/api/v1/auth/register', data));
    await this.login(data.email, data.password);
  }

  async logout(): Promise<void> {
    try {
      await firstValueFrom(this.http.delete('/api/v1/auth/session'));
    } finally {
      this.user.set(null);
    }
  }

  /** Sessão expirou no servidor (401): limpa o estado local. */
  sessionExpired(): void {
    this.user.set(null);
  }
}
