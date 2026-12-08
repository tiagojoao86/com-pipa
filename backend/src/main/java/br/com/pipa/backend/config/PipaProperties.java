package br.com.pipa.backend.config;

import java.time.Duration;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "pipa")
public record PipaProperties(Jwt jwt, Login login, Mail mail) {

    /**
     * @param secret     chave HMAC (mínimo 32 caracteres), vinda de PIPA_JWT_SECRET
     * @param accessTtl  validade do access token do app
     * @param refreshTtl validade do refresh token do app
     */
    public record Jwt(String secret, String issuer, Duration accessTtl, Duration refreshTtl) {
    }

    /** Limite de tentativas de login erradas por e-mail + IP dentro da janela. */
    public record Login(int maxAttempts, Duration window) {
    }

    /**
     * @param from      remetente dos e-mails (ex.: "CAA &lt;nao-responda@dominio&gt;")
     * @param publicUrl endereço do portal, para os links dos e-mails (sem barra no fim)
     */
    public record Mail(String from, String publicUrl) {
    }
}
