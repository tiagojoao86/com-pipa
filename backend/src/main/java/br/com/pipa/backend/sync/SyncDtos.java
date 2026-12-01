package br.com.pipa.backend.sync;

import java.util.List;
import java.util.UUID;

import br.com.pipa.backend.content.dto.BoardDto;
import br.com.pipa.backend.content.dto.ButtonDto;
import br.com.pipa.backend.content.dto.PageDto;
import br.com.pipa.backend.content.dto.SidebarButtonDto;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/** Formato do sync incremental — ver "Sincronização (nova)" em docs/PORTAL_PLANO.md. */
public final class SyncDtos {

    private SyncDtos() {
    }

    /** Resposta do pull: tudo que mudou depois do cursor, nas pranchas que a conta acessa. */
    public record SyncChanges(
            long cursor,
            boolean hasMore,
            List<BoardDto> boards,
            List<PageDto> pages,
            List<ButtonDto> buttons,
            List<SidebarButtonDto> sidebarButtons,
            /** Pranchas a que a conta perdeu acesso: o app apaga tudo delas localmente. */
            List<UUID> revokedBoards) {
    }

    public record PushRequest(@NotNull @Size(max = 1000, message = "Envie no máximo 1000 alterações por vez.") List<PushChange> changes) {
    }

    /**
     * Uma alteração local. {@code entity}: board | page | button | sidebarButton;
     * {@code op}: upsert | delete. No upsert, vai preenchido o campo da entidade.
     */
    public record PushChange(String entity, String op, UUID id, BoardDto board, PageDto page, ButtonDto button,
            SidebarButtonDto sidebarButton) {
    }

    /**
     * Resultado de cada alteração, na mesma ordem do pedido. {@code status}: ok | rejected.
     * Rejeitada não deve ser reenviada; o próximo pull traz o estado do servidor.
     */
    public record PushResult(String entity, UUID id, String status, Long version, String reason) {

        static PushResult ok(PushChange c) {
            return new PushResult(c.entity(), c.id(), "ok", null, null);
        }

        static PushResult rejected(PushChange c, String reason) {
            return new PushResult(c.entity(), c.id(), "rejected", null, reason);
        }
    }

    public record PushResponse(List<PushResult> results) {
    }
}
