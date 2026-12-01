package br.com.pipa.backend.board;

/** Papel de uma conta numa prancha. OWNER vem de boards.owner_id; os demais de board_members. */
public enum BoardRole {
    OWNER, EDITOR, VIEWER;

    public boolean canEdit() {
        return this == OWNER || this == EDITOR;
    }
}
