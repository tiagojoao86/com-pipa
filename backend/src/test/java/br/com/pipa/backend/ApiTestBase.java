package br.com.pipa.backend;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.UUID;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import com.jayway.jsonpath.JsonPath;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig.class)
public abstract class ApiTestBase {

    protected static final String PASSWORD = "senha-forte-123";

    @Autowired
    protected MockMvc mvc;

    @Autowired
    protected JdbcClient jdbc;

    /** E-mail único por teste, já que o banco é compartilhado entre os testes. */
    protected static String uniqueEmail(String prefix) {
        return prefix + "-" + UUID.randomUUID().toString().substring(0, 8) + "@teste.dev";
    }

    protected UUID register(String email) throws Exception {
        String body = mvc.perform(post("/api/v1/auth/register")
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {"email": "%s", "password": "%s", "name": "Pessoa Teste"}
                        """.formatted(email, PASSWORD)))
                .andExpect(status().isCreated())
                .andReturn().getResponse().getContentAsString();
        return UUID.fromString(JsonPath.read(body, "$.id"));
    }

    /** Login do app; devolve o header Authorization pronto. */
    protected String bearer(String email) throws Exception {
        String body = mvc.perform(post("/api/v1/auth/token")
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {"email": "%s", "password": "%s"}
                        """.formatted(email, PASSWORD)))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        return "Bearer " + JsonPath.read(body, "$.accessToken");
    }

    // ── Sync ────────────────────────────────────────────────────

    /** Envia alterações (JSON de cada item, ver {@link SyncJson}) e devolve a resposta. */
    protected String push(String auth, String... changes) throws Exception {
        return mvc.perform(post("/api/v1/sync/push").header("Authorization", auth)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"changes\": [" + String.join(",", changes) + "]}"))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
    }

    protected String pull(String auth, long cursor) throws Exception {
        return pull(auth, cursor, 500);
    }

    protected String pull(String auth, long cursor, int limit) throws Exception {
        return mvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                .get("/api/v1/sync/changes").header("Authorization", auth)
                .param("cursor", String.valueOf(cursor)).param("limit", String.valueOf(limit)))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
    }

    protected static long cursorOf(String pullResponse) {
        return ((Number) JsonPath.read(pullResponse, "$.cursor")).longValue();
    }

    protected UUID createBoard(UUID ownerId, String title) {
        UUID id = UUID.randomUUID();
        Timestamp now = Timestamp.from(Instant.now());
        jdbc.sql("""
                insert into boards (id, owner_id, title, created_at, updated_at)
                values (:id, :owner, :title, :now, :now)
                """)
                .param("id", id).param("owner", ownerId).param("title", title).param("now", now)
                .update();
        return id;
    }
}
