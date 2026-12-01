package br.com.pipa.backend.dev;

import java.sql.Timestamp;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.UUID;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/**
 * Dados de exemplo para desenvolver o portal enquanto o sync do app (F2/F3) não existe.
 * Só roda no perfil "dev" e só se o banco estiver vazio.
 *
 * <pre>
 *   ana@pipa.dev   / senha1234  — dona de 3 pranchas (1 compartilhada com o Bruno)
 *   bruno@pipa.dev / senha1234  — dono de 1 prancha compartilhada com a Ana (leitora)
 * </pre>
 */
@Component
@Profile("dev")
public class DevDataSeeder implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(DevDataSeeder.class);

    private final JdbcClient jdbc;
    private final PasswordEncoder passwordEncoder;

    public DevDataSeeder(JdbcClient jdbc, PasswordEncoder passwordEncoder) {
        this.jdbc = jdbc;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        Integer users = jdbc.sql("select count(*) from users").query(Integer.class).single();
        if (users > 0) {
            return;
        }
        String hash = passwordEncoder.encode("senha1234");
        UUID ana = user("ana@pipa.dev", "Ana Souza", "Ana", hash);
        UUID bruno = user("bruno@pipa.dev", "Bruno Lima", "Bruno", hash);

        board(ana, "Rotina da manhã", 30, 2);
        UUID escola = board(ana, "Escola", 20, 1);
        board(ana, "Comidas e bebidas", 10, 5);
        UUID terapia = board(bruno, "Terapia — sentimentos", 15, 3);

        member(escola, "bruno@pipa.dev", bruno, "EDITOR", ana);
        member(terapia, "ana@pipa.dev", ana, "VIEWER", bruno);
        log.info("Dados de desenvolvimento criados: ana@pipa.dev / bruno@pipa.dev (senha1234)");
    }

    private UUID user(String email, String name, String nickname, String hash) {
        UUID id = UUID.randomUUID();
        Timestamp now = Timestamp.from(Instant.now());
        jdbc.sql("""
                insert into users (id, email, password_hash, name, nickname, created_at, updated_at)
                values (:id, :email, :hash, :name, :nickname, :now, :now)
                """)
                .param("id", id).param("email", email).param("hash", hash)
                .param("name", name).param("nickname", nickname).param("now", now)
                .update();
        return id;
    }

    private UUID board(UUID owner, String title, int createdDaysAgo, int updatedDaysAgo) {
        UUID id = UUID.randomUUID();
        Instant now = Instant.now();
        jdbc.sql("""
                insert into boards (id, owner_id, title, created_at, updated_at, updated_by)
                values (:id, :owner, :title, :created, :updated, :owner)
                """)
                .param("id", id).param("owner", owner).param("title", title)
                .param("created", Timestamp.from(now.minus(createdDaysAgo, ChronoUnit.DAYS)))
                .param("updated", Timestamp.from(now.minus(updatedDaysAgo, ChronoUnit.DAYS)))
                .update();
        return id;
    }

    private void member(UUID board, String email, UUID user, String role, UUID invitedBy) {
        Timestamp now = Timestamp.from(Instant.now());
        jdbc.sql("""
                insert into board_members (id, board_id, email, user_id, role, invited_by, created_at, updated_at)
                values (:id, :board, :email, :user, :role, :invitedBy, :now, :now)
                """)
                .param("id", UUID.randomUUID()).param("board", board).param("email", email)
                .param("user", user).param("role", role).param("invitedBy", invitedBy).param("now", now)
                .update();
    }
}
