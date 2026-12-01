package br.com.pipa.backend.user.dto;

import jakarta.validation.constraints.Size;

public record UpdateProfileRequest(
        @Size(max = 120, message = "O nome pode ter no máximo 120 caracteres.") String name,
        @Size(max = 60, message = "O apelido pode ter no máximo 60 caracteres.") String nickname) {
}
