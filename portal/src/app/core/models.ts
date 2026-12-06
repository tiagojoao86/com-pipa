export type BoardRole = 'OWNER' | 'EDITOR' | 'VIEWER';
export type MemberRole = Exclude<BoardRole, 'OWNER'>;

export interface Me {
  id: string;
  email: string;
  name: string | null;
  nickname: string | null;
  createdAt: string;
}

export interface BoardSummary {
  id: string;
  title: string;
  createdAt: string;
  updatedAt: string;
  /** Papel da conta logada nesta prancha. */
  role: BoardRole;
  /** Compartilhada com alguém (ou comigo). */
  shared: boolean;
  ownerName: string | null;
  ownerEmail: string;
  /** Tags pessoais da conta logada (ninguém mais vê). */
  tags: string[];
}

export interface Member {
  id: string;
  email: string;
  role: MemberRole;
  createdAt: string;
}

export const ROLE_LABELS: Record<BoardRole, string> = {
  OWNER: 'Dono',
  EDITOR: 'Editor',
  VIEWER: 'Leitor',
};
