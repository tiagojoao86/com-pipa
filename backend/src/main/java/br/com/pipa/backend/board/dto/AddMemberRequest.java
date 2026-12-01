package br.com.pipa.backend.board.dto;

import br.com.pipa.backend.board.BoardRole;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record AddMemberRequest(
        @NotBlank(message = "Informe o e-mail.") @Email(message = "E-mail inválido.") @Size(max = 320) String email,
        @NotNull(message = "Escolha a permissão.") BoardRole role) {
}
