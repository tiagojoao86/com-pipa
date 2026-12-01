package br.com.pipa.backend.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.session.web.http.CookieSerializer;
import org.springframework.session.web.http.DefaultCookieSerializer;

/**
 * Cookie da sessão do portal, definido explicitamente para valer igual em
 * qualquer ambiente (servidor embarcado, testes): HttpOnly, SameSite=Lax e
 * Secure em produção (PIPA_COOKIE_SECURE).
 */
@Configuration
public class SessionConfig {

    @Bean
    CookieSerializer cookieSerializer(@Value("${pipa.session.cookie-secure:true}") boolean secure) {
        DefaultCookieSerializer serializer = new DefaultCookieSerializer();
        serializer.setCookieName("PIPA_SESSION");
        serializer.setCookiePath("/");
        serializer.setUseHttpOnlyCookie(true);
        serializer.setSameSite("Lax");
        serializer.setUseSecureCookie(secure);
        return serializer;
    }
}
