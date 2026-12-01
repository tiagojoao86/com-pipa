import { HttpClient } from '@angular/common/http';
import { inject, Injectable } from '@angular/core';

import { Me } from './models';

@Injectable({ providedIn: 'root' })
export class AccountApi {
  private readonly http = inject(HttpClient);

  updateProfile(data: { name: string | null; nickname: string | null }) {
    return this.http.patch<Me>('/api/v1/me', data);
  }

  changePassword(currentPassword: string, newPassword: string) {
    return this.http.post<void>('/api/v1/me/password', { currentPassword, newPassword });
  }
}
