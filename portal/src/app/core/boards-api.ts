import { HttpClient } from '@angular/common/http';
import { inject, Injectable } from '@angular/core';

import { BoardInfo, BoardSummary, Member, MemberRole } from './models';

@Injectable({ providedIn: 'root' })
export class BoardsApi {
  private readonly http = inject(HttpClient);

  list() {
    return this.http.get<BoardSummary[]>('/api/v1/boards');
  }

  /** Prancha nova, com a primeira página. */
  create(title: string) {
    return this.http.post<BoardSummary>('/api/v1/boards', { title });
  }

  members(boardId: string) {
    return this.http.get<Member[]>(`/api/v1/boards/${boardId}/members`);
  }

  addMember(boardId: string, email: string, role: MemberRole) {
    return this.http.post<Member>(`/api/v1/boards/${boardId}/members`, { email, role });
  }

  changeRole(boardId: string, memberId: string, role: MemberRole) {
    return this.http.patch<Member>(`/api/v1/boards/${boardId}/members/${memberId}`, { role });
  }

  removeMember(boardId: string, memberId: string) {
    return this.http.delete<void>(`/api/v1/boards/${boardId}/members/${memberId}`);
  }

  duplicate(boardId: string, title?: string) {
    return this.http.post<BoardSummary>(
      `/api/v1/boards/${boardId}/duplicate`,
      title ? { title } : null,
    );
  }

  /** Substitui as tags pessoais; devolve a lista normalizada pelo servidor. */
  updateTags(boardId: string, tags: string[]) {
    return this.http.put<string[]>(`/api/v1/boards/${boardId}/tags`, { tags });
  }

  delete(boardId: string) {
    return this.http.delete<void>(`/api/v1/boards/${boardId}`);
  }

  /** Nome e papel da conta (página da prancha; o conteúdo quem mostra é o app). */
  info(boardId: string) {
    return this.http.get<BoardInfo>(`/api/v1/boards/${boardId}`);
  }

  leave(boardId: string) {
    return this.http.delete<void>(`/api/v1/boards/${boardId}/members/me`);
  }
}
