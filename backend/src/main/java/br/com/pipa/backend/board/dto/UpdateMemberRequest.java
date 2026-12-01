package br.com.pipa.backend.board.dto;

import br.com.pipa.backend.board.BoardRole;
import jakarta.validation.constraints.NotNull;

public record UpdateMemberRequest(@NotNull(message = "Escolha a permissão.") BoardRole role) {
}
