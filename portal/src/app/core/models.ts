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

/** Conteúdo completo de uma prancha (GET /boards/{id}). Cores em ARGB. */
export interface BoardContent {
  board: {
    id: string;
    title: string;
    defaultLayoutRows: number;
    defaultLayoutCols: number;
    showActivityBar: boolean;
    showSidebar: boolean;
    sidebarRows: number;
    role: BoardRole;
  };
  pages: ContentPage[];
  buttons: ContentButton[];
  sidebarButtons: ContentSidebarButton[];
}

export interface ContentPage {
  id: string;
  title: string;
  sortOrder: number;
  bgColor: number;
  layoutRows: number | null;
  layoutCols: number | null;
}

/** Campos comuns aos botões da grade e da barra lateral. */
export interface ButtonFace {
  id: string;
  textDisplay: string;
  textTts: string | null;
  imageRef: string | null;
  bgColor: number | null;
  borderColor: number | null;
  actionVocalize: boolean;
  actionNavigateToPageId: string | null;
}

export interface ContentButton extends ButtonFace {
  pageId: string;
  subPageIndex: number;
  gridRow: number;
  gridCol: number;
}

export interface ContentSidebarButton extends ButtonFace {
  sortOrder: number;
}

export const ROLE_LABELS: Record<BoardRole, string> = {
  OWNER: 'Dono',
  EDITOR: 'Editor',
  VIEWER: 'Leitor',
};
