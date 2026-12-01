package br.com.pipa.backend.auth;

import java.util.UUID;

import org.springframework.security.core.Authentication;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;

/** Resolve o id da conta logada, venha ela de um JWT (app) ou da sessão (portal). */
public final class CurrentUser {

    private CurrentUser() {
    }

    public static UUID id(Authentication authentication) {
        if (authentication instanceof JwtAuthenticationToken jwt) {
            return UUID.fromString(jwt.getToken().getSubject());
        }
        if (authentication != null && authentication.getPrincipal() instanceof AuthUser user) {
            return user.id();
        }
        throw new IllegalStateException("Autenticação não suportada: " + authentication);
    }

    public static boolean isSession(Authentication authentication) {
        return authentication != null && authentication.getPrincipal() instanceof AuthUser;
    }
}
