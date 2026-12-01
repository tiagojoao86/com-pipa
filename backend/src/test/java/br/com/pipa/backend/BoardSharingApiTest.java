package br.com.pipa.backend;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.ResultActions;

import com.jayway.jsonpath.JsonPath;

class BoardSharingApiTest extends ApiTestBase {

    private String ownerEmail;
    private String owner;
    private String member;
    private String memberEmail;
    private String stranger;
    private UUID boardId;

    @BeforeEach
    void setUp() throws Exception {
        ownerEmail = uniqueEmail("dono");
        memberEmail = uniqueEmail("membro");
        String strangerEmail = uniqueEmail("estranho");
        UUID ownerId = register(ownerEmail);
        register(memberEmail);
        register(strangerEmail);
        owner = bearer(ownerEmail);
        member = bearer(memberEmail);
        stranger = bearer(strangerEmail);
        boardId = createBoard(ownerId, "Rotina");
    }

    @Test
    void donoCompartilhaEMembroVeAPrancha() throws Exception {
        mvc.perform(get("/api/v1/boards").header("Authorization", owner))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].role").value("OWNER"))
                .andExpect(jsonPath("$[0].shared").value(false));
        mvc.perform(get("/api/v1/boards").header("Authorization", member))
                .andExpect(jsonPath("$", hasSize(0)));

        share(owner, memberEmail, "VIEWER").andExpect(status().isCreated());

        mvc.perform(get("/api/v1/boards").header("Authorization", owner))
                .andExpect(jsonPath("$[0].shared").value(true));
        mvc.perform(get("/api/v1/boards").header("Authorization", member))
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].id").value(boardId.toString()))
                .andExpect(jsonPath("$[0].role").value("VIEWER"))
                .andExpect(jsonPath("$[0].ownerEmail").value(ownerEmail));
    }

    @Test
    void soODonoGerenciaECompartilhamento() throws Exception {
        share(owner, memberEmail, "EDITOR").andExpect(status().isCreated());

        // Editor não compartilha nem vê a lista de pessoas
        share(member, uniqueEmail("outro"), "VIEWER").andExpect(status().isForbidden());
        mvc.perform(get("/api/v1/boards/{id}/members", boardId).header("Authorization", member))
                .andExpect(status().isForbidden());

        // Quem não tem acesso nem sabe que a prancha existe
        mvc.perform(get("/api/v1/boards/{id}/members", boardId).header("Authorization", stranger))
                .andExpect(status().isNotFound());
        share(stranger, uniqueEmail("x"), "VIEWER").andExpect(status().isNotFound());
        mvc.perform(get("/api/v1/boards/{id}/members", UUID.randomUUID()).header("Authorization", owner))
                .andExpect(status().isNotFound());
    }

    @Test
    void naoCompartilhaComOProprioDonoNemDuasVezes() throws Exception {
        share(owner, ownerEmail.toUpperCase(), "EDITOR").andExpect(status().isBadRequest());
        share(owner, memberEmail, "EDITOR").andExpect(status().isCreated());
        share(owner, memberEmail.toUpperCase(), "VIEWER").andExpect(status().isConflict());
        share(owner, memberEmail, "OWNER").andExpect(status().isBadRequest());
    }

    @Test
    void conviteParaEmailSemContaApareceAposCadastro() throws Exception {
        String futuroEmail = uniqueEmail("futuro");
        share(owner, futuroEmail, "EDITOR").andExpect(status().isCreated());

        register(futuroEmail);
        mvc.perform(get("/api/v1/boards").header("Authorization", bearer(futuroEmail)))
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].role").value("EDITOR"));
    }

    @Test
    void mudarPermissaoRemoverESair() throws Exception {
        String body = share(owner, memberEmail, "VIEWER").andReturn().getResponse().getContentAsString();
        String memberId = JsonPath.read(body, "$.id");

        mvc.perform(patch("/api/v1/boards/{b}/members/{m}", boardId, memberId).header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON).content("{\"role\": \"EDITOR\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.role").value("EDITOR"));
        mvc.perform(get("/api/v1/boards").header("Authorization", member))
                .andExpect(jsonPath("$[0].role").value("EDITOR"));

        mvc.perform(delete("/api/v1/boards/{b}/members/{m}", boardId, memberId).header("Authorization", owner))
                .andExpect(status().isNoContent());
        mvc.perform(get("/api/v1/boards").header("Authorization", member))
                .andExpect(jsonPath("$", hasSize(0)));

        // Compartilha de novo e o membro sai por conta própria
        share(owner, memberEmail, "VIEWER").andExpect(status().isCreated());
        mvc.perform(delete("/api/v1/boards/{b}/members/me", boardId).header("Authorization", member))
                .andExpect(status().isNoContent());
        mvc.perform(get("/api/v1/boards").header("Authorization", member))
                .andExpect(jsonPath("$", hasSize(0)));

        // Dono não pode "sair"
        mvc.perform(delete("/api/v1/boards/{b}/members/me", boardId).header("Authorization", owner))
                .andExpect(status().isBadRequest());
    }

    @Test
    void pranchaExcluidaSomeDaLista() throws Exception {
        share(owner, memberEmail, "VIEWER").andExpect(status().isCreated());
        jdbc.sql("update boards set deleted_at = now() where id = :id").param("id", boardId).update();
        mvc.perform(get("/api/v1/boards").header("Authorization", owner)).andExpect(jsonPath("$", hasSize(0)));
        mvc.perform(get("/api/v1/boards").header("Authorization", member)).andExpect(jsonPath("$", hasSize(0)));
    }

    private ResultActions share(String auth, String email, String role) throws Exception {
        return mvc.perform(post("/api/v1/boards/{id}/members", boardId).header("Authorization", auth)
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {"email": "%s", "role": "%s"}
                        """.formatted(email, role)));
    }
}
