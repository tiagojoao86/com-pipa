package br.com.pipa.backend;

import static br.com.pipa.backend.SyncJson.board;
import static br.com.pipa.backend.SyncJson.button;
import static br.com.pipa.backend.SyncJson.page;
import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.Arrays;
import java.util.List;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;

import com.jayway.jsonpath.JsonPath;

class AccountDeletionApiTest extends ApiTestBase {

    private String ownerEmail;
    private UUID ownerId;
    private String owner;
    private String memberEmail;
    private String member;

    private final UUID ownBoard = UUID.randomUUID();
    private final UUID ownPage = UUID.randomUUID();
    private final UUID memberBoard = UUID.randomUUID();
    private String imageRef;

    @BeforeEach
    void setUp() throws Exception {
        ownerEmail = uniqueEmail("sai");
        memberEmail = uniqueEmail("fica");
        ownerId = register(ownerEmail);
        register(memberEmail);
        owner = bearer(ownerEmail);
        member = bearer(memberEmail);

        // Prancha da conta que vai sair, com foto, compartilhada e com convite pendente
        imageRef = upload(owner);
        push(owner, board(ownBoard, "Rotina do João"), page(ownPage, ownBoard, "Início", 0),
                button(UUID.randomUUID(), ownPage, "Escola", 0, 0, null, imageRef));
        share(owner, ownBoard, memberEmail, "EDITOR");
        share(owner, ownBoard, uniqueEmail("sem-conta"), "VIEWER");

        // E ela é editora numa prancha de outra pessoa
        push(member, board(memberBoard, "Da outra pessoa"));
        share(member, memberBoard, ownerEmail, "EDITOR");
    }

    @Test
    void senhaErradaNaoExclui() throws Exception {
        deleteAccount(owner, "errada").andExpect(status().isBadRequest());
        mvc.perform(get("/api/v1/me").header("Authorization", owner)).andExpect(status().isOk());
    }

    @Test
    void excluiAContaETudoDela() throws Exception {
        long memberCursor = cursorOf(pull(member, 0));

        deleteAccount(owner, PASSWORD).andExpect(status().isNoContent());

        // Perde o acesso na hora, inclusive com o token que já tinha
        mvc.perform(get("/api/v1/me").header("Authorization", owner)).andExpect(status().isUnauthorized());
        mvc.perform(get("/api/v1/sync/changes").param("cursor", "0").header("Authorization", owner))
                .andExpect(status().isUnauthorized());
        mvc.perform(post("/api/v1/auth/token").contentType(MediaType.APPLICATION_JSON)
                .content("{\"email\": \"%s\", \"password\": \"%s\"}".formatted(ownerEmail, PASSWORD)))
                .andExpect(status().isUnauthorized());

        // O tablet de quem tinha acesso recebe a exclusão da prancha, sem nome
        String changes = pull(member, memberCursor);
        assertThat(JsonPath.<List<Boolean>>read(changes, "$.boards[?(@.id == '%s')].deleted".formatted(ownBoard)))
                .containsExactly(true);
        assertThat(JsonPath.<List<String>>read(changes, "$.boards[?(@.id == '%s')].title".formatted(ownBoard)))
                .containsExactly("");
        String list = mvc.perform(get("/api/v1/boards").header("Authorization", member))
                .andReturn().getResponse().getContentAsString();
        assertThat(JsonPath.<List<String>>read(list, "$[*].id")).doesNotContain(ownBoard.toString())
                .contains(memberBoard.toString());

        // Some da lista de pessoas da prancha da outra conta
        String members = mvc.perform(get("/api/v1/boards/{id}/members", memberBoard).header("Authorization", member))
                .andReturn().getResponse().getContentAsString();
        assertThat(members).doesNotContain(ownerEmail);

        // Nada de conteúdo, convites, imagens ou dados pessoais no banco
        assertThat(count("select count(*) from pages where board_id = '%s'".formatted(ownBoard))).isZero();
        assertThat(count("select count(*) from buttons where board_id = '%s'".formatted(ownBoard))).isZero();
        assertThat(count("select count(*) from board_members where board_id = '%s' and user_id is null"
                .formatted(ownBoard))).isZero();
        assertThat(count("select count(*) from images where id = '%s'".formatted(imageRef.substring(6)))).isZero();
        assertThat(count("select count(*) from users where lower(email) = lower('%s')".formatted(ownerEmail)))
                .isZero();
        assertThat(count("select count(*) from users where id = '%s' and name is null and deleted_at is not null"
                .formatted(ownerId))).isOne();

        // O e-mail fica livre para uma conta nova, que começa vazia
        register(ownerEmail);
        String fresh = mvc.perform(get("/api/v1/boards").header("Authorization", bearer(ownerEmail)))
                .andReturn().getResponse().getContentAsString();
        assertThat(JsonPath.<List<Object>>read(fresh, "$")).isEmpty();
    }

    @Test
    void imagemEmUsoNaCopiaDeOutraPessoaFica() throws Exception {
        mvc.perform(post("/api/v1/boards/{id}/duplicate", ownBoard).header("Authorization", member))
                .andExpect(status().isCreated());

        deleteAccount(owner, PASSWORD).andExpect(status().isNoContent());

        assertThat(count("select count(*) from images where id = '%s'".formatted(imageRef.substring(6)))).isOne();
    }

    private org.springframework.test.web.servlet.ResultActions deleteAccount(String auth, String password)
            throws Exception {
        return mvc.perform(delete("/api/v1/me").header("Authorization", auth)
                .contentType(MediaType.APPLICATION_JSON).content("{\"password\": \"%s\"}".formatted(password)));
    }

    private long count(String sql) {
        return jdbc.sql(sql).query(Long.class).single();
    }

    private void share(String auth, UUID boardId, String email, String role) throws Exception {
        mvc.perform(post("/api/v1/boards/{id}/members", boardId).header("Authorization", auth)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"email\": \"%s\", \"role\": \"%s\"}".formatted(email, role)))
                .andExpect(status().isCreated());
    }

    /** PNG único (as imagens são deduplicadas pelo conteúdo entre todos os testes). */
    private String upload(String auth) throws Exception {
        byte[] png = Arrays.copyOf(BoardContentApiTest.PNG, BoardContentApiTest.PNG.length + 16);
        byte[] random = UUID.randomUUID().toString().getBytes();
        System.arraycopy(random, 0, png, BoardContentApiTest.PNG.length, 16);
        String body = mvc.perform(multipart("/api/v1/images")
                .file(new MockMultipartFile("file", "foto.png", MediaType.IMAGE_PNG_VALUE, png))
                .header("Authorization", auth))
                .andExpect(status().isCreated())
                .andReturn().getResponse().getContentAsString();
        return JsonPath.read(body, "$.ref");
    }
}
