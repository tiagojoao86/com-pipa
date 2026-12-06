package br.com.pipa.backend;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.empty;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.IntStream;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.ResultActions;

/** Tags pessoais: cada conta tem as suas, inclusive em pranchas compartilhadas. */
class BoardTagsApiTest extends ApiTestBase {

    private String owner;
    private String member;
    private String stranger;
    private UUID boardId;

    @BeforeEach
    void setUp() throws Exception {
        String ownerEmail = uniqueEmail("dono");
        String memberEmail = uniqueEmail("fono");
        String strangerEmail = uniqueEmail("estranho");
        UUID ownerId = register(ownerEmail);
        register(memberEmail);
        register(strangerEmail);
        owner = bearer(ownerEmail);
        member = bearer(memberEmail);
        stranger = bearer(strangerEmail);
        boardId = createBoard(ownerId, "Rotina");
        mvc.perform(post("/api/v1/boards/{id}/members", boardId).header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {"email": "%s", "role": "VIEWER"}
                        """.formatted(memberEmail)))
                .andExpect(status().isCreated());
    }

    @Test
    void tagsSaoNormalizadasEAparecemNaLista() throws Exception {
        putTags(owner, "\"  Escola \"", "\"escola\"", "\"Rotina   da manhã\"", "\"  \"")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", contains("Escola", "Rotina da manhã")));

        mvc.perform(get("/api/v1/boards").header("Authorization", owner))
                .andExpect(jsonPath("$[0].tags", contains("Escola", "Rotina da manhã")));
    }

    @Test
    void cadaContaVeSoAsSuasTagsMesmoSendoLeitor() throws Exception {
        putTags(owner, "\"Casa\"").andExpect(status().isOk());
        putTags(member, "\"Paciente João\"").andExpect(status().isOk());

        mvc.perform(get("/api/v1/boards").header("Authorization", owner))
                .andExpect(jsonPath("$[0].tags", contains("Casa")));
        mvc.perform(get("/api/v1/boards").header("Authorization", member))
                .andExpect(jsonPath("$[0].tags", contains("Paciente João")));

        // Lista vazia apaga as tags da conta, sem mexer nas da outra
        putTags(member).andExpect(status().isOk()).andExpect(jsonPath("$", empty()));
        mvc.perform(get("/api/v1/boards").header("Authorization", owner))
                .andExpect(jsonPath("$[0].tags", contains("Casa")));
    }

    @Test
    void semAcessoELimites() throws Exception {
        putTags(stranger, "\"X\"").andExpect(status().isNotFound());

        String eleven = IntStream.range(0, 11).mapToObj(i -> "\"t" + i + "\"").collect(Collectors.joining(","));
        putTags(owner, eleven).andExpect(status().isBadRequest());
        putTags(owner, "\"" + "a".repeat(31) + "\"").andExpect(status().isBadRequest());
    }

    @Test
    void copiaHerdaAsTagsDeQuemDuplicou() throws Exception {
        putTags(owner, "\"Casa\"").andExpect(status().isOk());
        putTags(member, "\"Fono\"").andExpect(status().isOk());

        mvc.perform(post("/api/v1/boards/{id}/duplicate", boardId).header("Authorization", member))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.role").value("OWNER"))
                .andExpect(jsonPath("$.tags", contains("Fono")));
    }

    private ResultActions putTags(String auth, String... jsonTags) throws Exception {
        return mvc.perform(put("/api/v1/boards/{id}/tags", boardId).header("Authorization", auth)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"tags\": [" + String.join(",", jsonTags) + "]}"));
    }
}
