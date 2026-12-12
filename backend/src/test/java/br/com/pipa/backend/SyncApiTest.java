package br.com.pipa.backend;

import static br.com.pipa.backend.SyncJson.board;
import static br.com.pipa.backend.SyncJson.button;
import static br.com.pipa.backend.SyncJson.delete;
import static br.com.pipa.backend.SyncJson.page;
import static br.com.pipa.backend.SyncJson.sidebarButton;
import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;

import com.jayway.jsonpath.JsonPath;

class SyncApiTest extends ApiTestBase {

    private String owner;
    private String member;
    private String memberEmail;
    private String stranger;

    private final UUID boardId = UUID.randomUUID();
    private final UUID pageId = UUID.randomUUID();
    private final UUID buttonId = UUID.randomUUID();

    @BeforeEach
    void setUp() throws Exception {
        String ownerEmail = uniqueEmail("dono");
        memberEmail = uniqueEmail("membro");
        String strangerEmail = uniqueEmail("estranho");
        register(ownerEmail);
        register(memberEmail);
        register(strangerEmail);
        owner = bearer(ownerEmail);
        member = bearer(memberEmail);
        stranger = bearer(strangerEmail);
    }

    private void createBoardWithContent() throws Exception {
        String res = push(owner, board(boardId, "Rotina"), page(pageId, boardId, "Início", 0),
                button(buttonId, pageId, "Água", 0, 0), sidebarButton(UUID.randomUUID(), boardId, "Sim"));
        assertThat(JsonPath.<List<String>>read(res, "$.results[*].status")).containsOnly("ok");
    }

    @Test
    void donoCriaPeloSyncEOutroAparelhoRecebe() throws Exception {
        createBoardWithContent();

        String changes = pull(owner, 0);
        assertThat(JsonPath.<List<String>>read(changes, "$.boards[*].id")).containsExactly(boardId.toString());
        assertThat(JsonPath.<String>read(changes, "$.boards[0].role")).isEqualTo("OWNER");
        assertThat(JsonPath.<Integer>read(changes, "$.boards[0].sidebarRows")).isEqualTo(4);
        assertThat(JsonPath.<String>read(changes, "$.buttons[0].boardId")).isEqualTo(boardId.toString());
        assertThat(JsonPath.<String>read(changes, "$.buttons[0].textDisplay")).isEqualTo("Água");
        assertThat(JsonPath.<List<?>>read(changes, "$.sidebarButtons")).hasSize(1);
        assertThat(JsonPath.<Boolean>read(changes, "$.hasMore")).isFalse();

        // Nada novo desde o último cursor
        String again = pull(owner, cursorOf(changes));
        assertThat(JsonPath.<List<?>>read(again, "$.boards")).isEmpty();
        assertThat(JsonPath.<List<?>>read(again, "$.buttons")).isEmpty();
        assertThat(cursorOf(again)).isEqualTo(cursorOf(changes));

        // A prancha criada no tablet aparece no portal
        String list = mvc.perform(get("/api/v1/boards").header("Authorization", owner))
                .andReturn().getResponse().getContentAsString();
        assertThat(JsonPath.<List<String>>read(list, "$[*].title")).containsExactly("Rotina");
    }

    @Test
    void conjugacaoViajaPeloSyncEAppAntigoNaoApaga() throws Exception {
        String boardJson = board(boardId, "Verbos").replace("\"sidebarRows\": 4,",
                "\"sidebarRows\": 4, \"useTu\": true, \"conjugationLongPress\": true,");
        String buttonJson = button(buttonId, pageId, "comer", 0, 0).replace("\"actionVocalize\": true,",
                "\"actionVocalize\": true, \"conjugateVerb\": true,");
        push(owner, boardJson, page(pageId, boardId, "Início", 0), buttonJson);

        String changes = pull(owner, 0);
        assertThat(JsonPath.<Boolean>read(changes, "$.boards[0].useTu")).isTrue();
        assertThat(JsonPath.<Boolean>read(changes, "$.boards[0].conjugationLongPress")).isTrue();
        assertThat(JsonPath.<Boolean>read(changes, "$.buttons[0].conjugateVerb")).isTrue();

        // App sem a conjugação não manda os campos: o valor salvo continua
        push(owner, board(boardId, "Verbos 2"), button(buttonId, pageId, "comer", 0, 1));
        String after = pull(owner, cursorOf(changes));
        assertThat(JsonPath.<String>read(after, "$.boards[0].title")).isEqualTo("Verbos 2");
        assertThat(JsonPath.<Boolean>read(after, "$.boards[0].useTu")).isTrue();
        assertThat(JsonPath.<Boolean>read(after, "$.boards[0].conjugationLongPress")).isTrue();
        assertThat(JsonPath.<Boolean>read(after, "$.buttons[0].conjugateVerb")).isTrue();
    }

    @Test
    void membroRecebePranchaCompletaAoGanharAcesso() throws Exception {
        createBoardWithContent();
        long memberCursor = cursorOf(pull(member, 0));

        share(memberEmail, "VIEWER");

        String changes = pull(member, memberCursor);
        assertThat(JsonPath.<String>read(changes, "$.boards[0].id")).isEqualTo(boardId.toString());
        assertThat(JsonPath.<String>read(changes, "$.boards[0].role")).isEqualTo("VIEWER");
        assertThat(JsonPath.<List<String>>read(changes, "$.pages[*].id")).containsExactly(pageId.toString());
        assertThat(JsonPath.<List<String>>read(changes, "$.buttons[*].id")).containsExactly(buttonId.toString());
        assertThat(JsonPath.<List<?>>read(changes, "$.sidebarButtons")).hasSize(1);
    }

    @Test
    void leitorNaoEditaEditorEditaEDonoRecebe() throws Exception {
        createBoardWithContent();
        String memberId = share(memberEmail, "VIEWER");
        long ownerCursor = cursorOf(pull(owner, 0));

        String res = push(member, button(buttonId, pageId, "Suco", 0, 0));
        assertThat(JsonPath.<String>read(res, "$.results[0].status")).isEqualTo("rejected");
        assertThat(JsonPath.<String>read(res, "$.results[0].reason")).isEqualTo("forbidden");

        mvc.perform(patch("/api/v1/boards/{b}/members/{m}", boardId, memberId).header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON).content("{\"role\": \"EDITOR\"}"))
                .andExpect(status().isOk());
        assertThat(JsonPath.<String>read(pull(member, 0), "$.boards[0].role")).isEqualTo("EDITOR");

        res = push(member, button(buttonId, pageId, "Suco", 0, 0));
        assertThat(JsonPath.<String>read(res, "$.results[0].status")).isEqualTo("ok");

        String changes = pull(owner, ownerCursor);
        assertThat(JsonPath.<String>read(changes, "$.buttons[0].textDisplay")).isEqualTo("Suco");
    }

    @Test
    void excluirPaginaExcluiOsBotoesEPropaga() throws Exception {
        createBoardWithContent();
        long cursor = cursorOf(pull(owner, 0));

        push(owner, delete("page", pageId));

        String changes = pull(owner, cursor);
        assertThat(JsonPath.<Boolean>read(changes, "$.pages[0].deleted")).isTrue();
        assertThat(JsonPath.<String>read(changes, "$.buttons[0].id")).isEqualTo(buttonId.toString());
        assertThat(JsonPath.<Boolean>read(changes, "$.buttons[0].deleted")).isTrue();

        // Editar algo já excluído é rejeitado: a exclusão vence
        String res = push(owner, button(buttonId, pageId, "Água", 0, 0));
        assertThat(JsonPath.<String>read(res, "$.results[0].reason")).isEqualTo("parent_not_found");
        res = push(owner, page(pageId, boardId, "De volta", 0));
        assertThat(JsonPath.<String>read(res, "$.results[0].reason")).isEqualTo("deleted");
    }

    @Test
    void perderAcessoRemoveDoTablet() throws Exception {
        createBoardWithContent();
        String memberId = share(memberEmail, "EDITOR");
        long cursor = cursorOf(pull(member, 0));

        mvc.perform(delete("/api/v1/boards/{b}/members/{m}", boardId, memberId).header("Authorization", owner))
                .andExpect(status().isNoContent());
        push(owner, button(UUID.randomUUID(), pageId, "Depois de sair", 1, 1));

        String changes = pull(member, cursor);
        assertThat(JsonPath.<List<String>>read(changes, "$.revokedBoards")).containsExactly(boardId.toString());
        assertThat(JsonPath.<List<?>>read(changes, "$.buttons")).isEmpty();

        String res = push(member, button(buttonId, pageId, "Tentativa", 0, 0));
        assertThat(JsonPath.<String>read(res, "$.results[0].reason")).isEqualTo("forbidden");
    }

    @Test
    void estranhoNaoEscreveEmPranchaAlheia() throws Exception {
        createBoardWithContent();

        String res = push(stranger,
                page(UUID.randomUUID(), boardId, "Invasão", 9),
                board(boardId, "Sequestrada"),
                delete("button", buttonId),
                button(UUID.randomUUID(), UUID.randomUUID(), "Sem página", 0, 0),
                """
                {"entity": "page", "op": "upsert", "id": "%s", "page": {"boardId": "%s"}}
                """.formatted(UUID.randomUUID(), boardId),
                """
                {"entity": "planeta", "op": "upsert", "id": "%s"}
                """.formatted(UUID.randomUUID()));
        assertThat(JsonPath.<List<String>>read(res, "$.results[*].reason"))
                .containsExactly("forbidden", "forbidden", "forbidden", "parent_not_found", "invalid", "invalid");

        String changes = pull(owner, 0);
        assertThat(JsonPath.<String>read(changes, "$.boards[0].title")).isEqualTo("Rotina");
        assertThat(JsonPath.<List<?>>read(changes, "$.pages")).hasSize(1);
    }

    @Test
    void soODonoExcluiAPrancha() throws Exception {
        createBoardWithContent();
        share(memberEmail, "EDITOR");
        long cursor = cursorOf(pull(member, 0));

        String res = push(member, delete("board", boardId));
        assertThat(JsonPath.<String>read(res, "$.results[0].reason")).isEqualTo("forbidden");

        res = push(owner, delete("board", boardId));
        assertThat(JsonPath.<String>read(res, "$.results[0].status")).isEqualTo("ok");

        String changes = pull(member, cursor);
        assertThat(JsonPath.<Boolean>read(changes, "$.boards[0].deleted")).isTrue();
        String list = mvc.perform(get("/api/v1/boards").header("Authorization", member))
                .andReturn().getResponse().getContentAsString();
        assertThat(JsonPath.<List<?>>read(list, "$")).isEmpty();
    }

    @Test
    void paginacaoEntregaTudoSemRepetirNemPerder() throws Exception {
        String[] changes = new String[7];
        changes[0] = board(boardId, "Grande");
        changes[1] = page(pageId, boardId, "P", 0);
        for (int i = 0; i < 5; i++) {
            changes[i + 2] = button(UUID.randomUUID(), pageId, "B" + i, 0, i);
        }
        push(owner, changes);

        Set<String> seen = new HashSet<>();
        long cursor = 0;
        int rounds = 0;
        boolean hasMore = true;
        while (hasMore) {
            String res = pull(owner, cursor, 3);
            List<String> ids = JsonPath.read(res, "$..[?(@.version)].id");
            for (String id : ids) {
                assertThat(seen.add(id)).as("item repetido: " + id).isTrue();
            }
            cursor = cursorOf(res);
            hasMore = JsonPath.read(res, "$.hasMore");
            rounds++;
        }
        assertThat(seen).hasSize(7);
        assertThat(rounds).isGreaterThanOrEqualTo(3);
    }

    private String share(String email, String role) throws Exception {
        String body = mvc.perform(post("/api/v1/boards/{id}/members", boardId).header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"email\": \"%s\", \"role\": \"%s\"}".formatted(email, role)))
                .andExpect(status().isCreated())
                .andReturn().getResponse().getContentAsString();
        return JsonPath.read(body, "$.id");
    }
}
