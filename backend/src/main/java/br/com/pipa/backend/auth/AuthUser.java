package br.com.pipa.backend.auth;

import java.io.Serializable;
import java.util.UUID;

import org.springframework.security.core.AuthenticatedPrincipal;

/**
 * Principal guardado na sessão do portal. {@link #getName()} devolve o id da conta,
 * que o Spring Session grava em spring_session.principal_name (permite localizar
 * todas as sessões de uma conta).
 */
public record AuthUser(UUID id, String email) implements AuthenticatedPrincipal, Serializable {

    @Override
    public String getName() {
        return id.toString();
    }
}
