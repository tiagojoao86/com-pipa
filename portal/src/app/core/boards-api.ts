import { HttpClient } from '@angular/common/http';
import { inject, Injectable } from '@angular/core';

import { BoardSummary, Member, MemberRole } from './models';

@Injectable({ providedIn: 'root' })
export class BoardsApi {
  private readonly http = inject(HttpClient);

  list() {
    return this.http.get<BoardSummary[]>('/api/v1/boards');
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

  leave(boardId: string) {
    return this.http.delete<void>(`/api/v1/boards/${boardId}/members/me`);
  }
}
