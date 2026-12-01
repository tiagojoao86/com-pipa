package br.com.pipa.backend.auth.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** {@code deviceName} só é usado no login do app (identifica o refresh token). */
public record LoginRequest(
        @NotBlank(message = "Informe o e-mail.") @Size(max = 320) String email,
        @NotBlank(message = "Informe a senha.") @Size(max = 72) String password,
        @Size(max = 120) String deviceName) {
}
