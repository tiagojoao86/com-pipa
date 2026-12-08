package br.com.pipa.backend.auth;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.sql.Timestamp;
import java.time.Duration;
import java.time.Instant;
import java.util.Base64;
import java.util.HexFormat;
import java.util.Optional;
import java.util.UUID;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import br.com.pipa.backend.common.ApiException;
import br.com.pipa.backend.common.MailService;
import br.com.pipa.backend.config.PipaProperties;
import br.com.pipa.backend.user.User;
import br.com.pipa.backend.user.UserRepository;

/**
 * "Esqueci a senha": link por e-mail, válido por 1 hora e de uso único.
 *
 * <p>Só o hash do código fica no banco. A resposta do pedido é sempre a mesma,
 * exista ou não a conta, e o e-mail sai em segundo plano ({@link MailService}).
 * O código vai no fragmento do link (#), que o navegador não envia ao servidor
 * nem grava em log.
 */
@Service
public class PasswordResetService {

    static final Duration TTL = Duration.ofHours(1);
    /** Pedidos por conta dentro de uma hora (evita encher a caixa de alguém). */
    static final int MAX_PER_HOUR = 3;

    private final SecureRandom random = new SecureRandom();
    private final JdbcClient jdbc;
    private final UserRepository users;
    private final PasswordEncoder passwordEncoder;
    private final TokenService tokenService;
    private final MailService mail;
    private final String publicUrl;

    public PasswordResetService(JdbcClient jdbc, UserRepository users, PasswordEncoder passwordEncoder,
            TokenService tokenService, MailService mail, PipaProperties props) {
        this.jdbc = jdbc;
        this.users = users;
        this.passwordEncoder = passwordEncoder;
        this.tokenService = tokenService;
        this.mail = mail;
        this.publicUrl = props.mail().publicUrl().replaceAll("/+$", "");
    }

    @Transactional
    public void request(String email) {
        Optional<User> found = users.findActiveByEmail(email.trim());
        if (found.isEmpty()) {
            return;
        }
        User user = found.get();
        long recent = jdbc.sql("""
                select count(*) from password_resets where user_id = :u and created_at > now() - interval '1 hour'
                """).param("u", user.getId()).query(Long.class).single();
        if (recent >= MAX_PER_HOUR) {
            return;
        }

        // Um link por vez: o novo invalida os anteriores
        jdbc.sql("update password_resets set used_at = now() where user_id = :u and used_at is null")
                .param("u", user.getId()).update();
        byte[] bytes = new byte[32];
        random.nextBytes(bytes);
        String token = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
        Instant now = Instant.now();
        jdbc.sql("""
                insert into password_resets (id, user_id, token_hash, created_at, expires_at)
                values (:id, :u, :hash, :now, :expires)
                """)
                .param("id", UUID.randomUUID()).param("u", user.getId()).param("hash", sha256(token))
                .param("now", Timestamp.from(now))
                .param("expires", Timestamp.from(now.plus(TTL)))
                .update();

        String hello = user.getNickname() != null ? user.getNickname()
                : user.getName() != null ? user.getName() : null;
        mail.send(user.getEmail(), "Criar uma nova senha · CAA", """
                Olá%s!

                Recebemos um pedido para criar uma nova senha na sua conta do CAA.
                Abra o link abaixo para escolher a nova senha (ele vale por 1 hora):

                %s/redefinir-senha#codigo=%s

                Se não foi você que pediu, ignore este e-mail: sua senha continua a mesma.
                """.formatted(hello == null ? "" : ", " + hello, publicUrl, token));
    }

    /** Troca a senha e desconecta a conta em todos os lugares (app e portal). */
    @Transactional
    public void reset(String token, String newPassword) {
        ApiException invalid = ApiException.badRequest(
                "Este link não vale mais. Peça um novo em \"Esqueci a senha\".");
        if (token == null || token.isBlank()) {
            throw invalid;
        }
        UUID userId = jdbc.sql("""
                update password_resets set used_at = now()
                 where token_hash = :hash and used_at is null and expires_at > now()
                returning user_id
                """).param("hash", sha256(token.trim())).query(UUID.class).optional()
                .orElseThrow(() -> invalid);
        User user = users.findActiveById(userId).orElseThrow(() -> invalid);

        user.changePasswordHash(passwordEncoder.encode(newPassword));
        jdbc.sql("update password_resets set used_at = now() where user_id = :u and used_at is null")
                .param("u", userId).update();
        tokenService.revokeAll(userId);
        jdbc.sql("delete from spring_session where principal_name = :name")
                .param("name", userId.toString()).update();
    }

    private static String sha256(String value) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(value.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }
}
