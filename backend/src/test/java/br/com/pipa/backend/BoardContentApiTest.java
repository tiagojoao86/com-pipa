package br.com.pipa.backend;

import static br.com.pipa.backend.SyncJson.board;
import static br.com.pipa.backend.SyncJson.button;
import static br.com.pipa.backend.SyncJson.page;
import static br.com.pipa.backend.SyncJson.sidebarButton;
import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.Base64;
import java.util.List;
import java.util.UUID;

import javax.crypto.Cipher;
import javax.crypto.spec.IvParameterSpec;
import javax.crypto.spec.SecretKeySpec;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;

import com.jayway.jsonpath.JsonPath;

class BoardContentApiTest extends ApiTestBase {

    /** PNG mínimo: a detecção de tipo olha a assinatura do arquivo. */
    static final byte[] PNG = { (byte) 0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 13, 'I', 'H', 'D', 'R', 1, 2, 3 };

    @Value("${pipa.export.key}")
    String exportKey;

    private String owner;
    private String member;
    private String memberEmail;
    private String stranger;

    private final UUID boardId = UUID.randomUUID();
    private final UUID page1 = UUID.randomUUID();
    private final UUID page2 = UUID.randomUUID();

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

        push(owner, board(boardId, "Escola"), page(page1, boardId, "Início", 0), page(page2, boardId, "Lanche", 1),
                button(UUID.randomUUID(), page1, "Ir ao lanche", 0, 0, page2, null),
                button(UUID.randomUUID(), page2, "Maçã", 0, 1, null, "assets/image-bank/maca.png"),
                sidebarButton(UUID.randomUUID(), boardId, "Sim"));
    }

    @Test
    void criaPranchaNovaComAPrimeiraPagina() throws Exception {
        String created = mvc.perform(post("/api/v1/boards").header("Authorization", member)
                .contentType(MediaType.APPLICATION_JSON).content("{\"title\":\"  Rotina  \"}"))
                .andExpect(status().isCreated())
                .andReturn().getResponse().getContentAsString();
        assertThat(JsonPath.<String>read(created, "$.title")).isEqualTo("Rotina");
        assertThat(JsonPath.<String>read(created, "$.role")).isEqualTo("OWNER");
        String id = JsonPath.read(created, "$.id");

        String content = mvc.perform(get("/api/v1/boards/{id}", id).header("Authorization", member))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        assertThat(JsonPath.<List<String>>read(content, "$.pages[*].title")).containsExactly("Página 1");
        assertThat(JsonPath.<List<Object>>read(content, "$.buttons")).isEmpty();
        // Chega aos tablets pelo sync
        String changes = mvc.perform(get("/api/v1/sync/changes").param("cursor", "0").header("Authorization", member))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        assertThat(JsonPath.<List<String>>read(changes, "$.boards[*].id")).contains(id);
        assertThat(JsonPath.<List<String>>read(changes, "$.pages[*].boardId")).contains(id);

        mvc.perform(post("/api/v1/boards").header("Authorization", member)
                .contentType(MediaType.APPLICATION_JSON).content("{\"title\":\"  \"}"))
                .andExpect(status().isBadRequest());
    }

    @Test
    void leitorDuplicaECopiaFicaIndependente() throws Exception {
        push(owner, board(boardId, "Escola").replace("\"sidebarRows\": 4,", "\"sidebarRows\": 4, \"useTu\": true,"),
                button(UUID.randomUUID(), page1, "comer", 1, 0).replace("\"actionVocalize\": true,",
                        "\"actionVocalize\": true, \"conjugateVerb\": true,"));
        share(memberEmail, "VIEWER");

        String copy = mvc.perform(post("/api/v1/boards/{id}/duplicate", boardId).header("Authorization", member))
                .andExpect(status().isCreated())
                .andReturn().getResponse().getContentAsString();
        assertThat(JsonPath.<String>read(copy, "$.title")).isEqualTo("Cópia de Escola");
        assertThat(JsonPath.<String>read(copy, "$.role")).isEqualTo("OWNER");
        assertThat(JsonPath.<Boolean>read(copy, "$.shared")).isFalse();
        String copyId = JsonPath.read(copy, "$.id");

        String content = mvc.perform(get("/api/v1/boards/{id}", copyId).header("Authorization", member))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        List<String> pageIds = JsonPath.read(content, "$.pages[*].id");
        assertThat(pageIds).hasSize(2).doesNotContain(page1.toString(), page2.toString());
        // O botão de navegação aponta para a página "Lanche" da cópia, não da original
        String nav = JsonPath.<List<String>>read(content, "$.buttons[?(@.textDisplay == 'Ir ao lanche')].actionNavigateToPageId").get(0);
        assertThat(nav).isEqualTo(pageIds.get(1));
        assertThat(JsonPath.<List<?>>read(content, "$.sidebarButtons")).hasSize(1);
        // A conjugação vem junto
        assertThat(JsonPath.<Boolean>read(content, "$.board.useTu")).isTrue();
        assertThat(JsonPath.<List<Boolean>>read(content, "$.buttons[?(@.textDisplay == 'comer')].conjugateVerb"))
                .containsExactly(true);

        // O dono da original não vê a cópia
        String ownerList = mvc.perform(get("/api/v1/boards").header("Authorization", owner))
                .andReturn().getResponse().getContentAsString();
        assertThat(JsonPath.<List<String>>read(ownerList, "$[*].id")).doesNotContain(copyId);
    }

    @Test
    void soODonoExcluiPeloPortal() throws Exception {
        share(memberEmail, "EDITOR");
        mvc.perform(delete("/api/v1/boards/{id}", boardId).header("Authorization", member))
                .andExpect(status().isForbidden());
        mvc.perform(delete("/api/v1/boards/{id}", boardId).header("Authorization", stranger))
                .andExpect(status().isNotFound());
        mvc.perform(delete("/api/v1/boards/{id}", boardId).header("Authorization", owner))
                .andExpect(status().isNoContent());
        mvc.perform(get("/api/v1/boards/{id}", boardId).header("Authorization", member))
                .andExpect(status().isNotFound());
    }

    @Test
    void exportaPipaNoFormatoDoApp() throws Exception {
        String imageRef = upload(owner, PNG);
        push(owner, button(UUID.randomUUID(), page1, "Foto", 1, 0, null, imageRef));

        byte[] file = mvc.perform(get("/api/v1/boards/{id}/export.pipa", boardId).header("Authorization", owner))
                .andExpect(status().isOk())
                .andExpect(header().string("Content-Disposition", org.hamcrest.Matchers.containsString("Escola.pipa")))
                .andReturn().getResponse().getContentAsByteArray();

        assertThat(new String(file, 0, 4, StandardCharsets.US_ASCII)).isEqualTo("PIPA");
        assertThat(file[4]).isEqualTo((byte) 1);
        String json = decrypt(file);

        assertThat(JsonPath.<String>read(json, "$.type")).isEqualTo("board");
        assertThat(JsonPath.<String>read(json, "$.board.title")).isEqualTo("Escola");
        assertThat(JsonPath.<Integer>read(json, "$.board.sidebarRows")).isEqualTo(4);
        assertThat(JsonPath.<List<String>>read(json, "$.pages[*].exportId")).containsExactly("page-0", "page-1");
        assertThat(JsonPath.<List<String>>read(json, "$.pages[0].buttons[?(@.textDisplay == 'Ir ao lanche')].actionNavigateToPageId"))
                .containsExactly("page-1");
        assertThat(JsonPath.<String>read(json, "$.pages[1].buttons[0].imageRef"))
                .isEqualTo("assets/image-bank/maca.png");
        // Imagem enviada vai embutida em base64 (o app grava como arquivo local ao importar)
        String imageData = JsonPath.<List<String>>read(json, "$.pages[0].buttons[?(@.textDisplay == 'Foto')].imageData").get(0);
        assertThat(Base64.getDecoder().decode(imageData)).isEqualTo(PNG);
        assertThat(JsonPath.<List<?>>read(json, "$.sidebarButtons")).hasSize(1);
    }

    @Test
    void imagemSoParaQuemTemAcesso() throws Exception {
        String ref = upload(owner, PNG);
        String imageId = ref.substring("image:".length());

        mvc.perform(get("/api/v1/images/{id}", imageId).header("Authorization", owner))
                .andExpect(status().isOk())
                .andExpect(header().string("Content-Type", "image/png"));
        mvc.perform(get("/api/v1/images/{id}", imageId).header("Authorization", member))
                .andExpect(status().isNotFound());

        // Usada num botão de uma prancha compartilhada: membro passa a acessar
        push(owner, button(UUID.randomUUID(), page1, "Foto", 1, 0, null, ref));
        share(memberEmail, "VIEWER");
        mvc.perform(get("/api/v1/images/{id}", imageId).header("Authorization", member))
                .andExpect(status().isOk());

        // Quem não tem acesso não consegue "pegar emprestada" a imagem para a própria prancha
        UUID strangerBoard = UUID.randomUUID();
        UUID strangerPage = UUID.randomUUID();
        String res = push(stranger, board(strangerBoard, "Minha"), page(strangerPage, strangerBoard, "P", 0),
                button(UUID.randomUUID(), strangerPage, "Roubada", 0, 0, null, ref));
        assertThat(JsonPath.<String>read(res, "$.results[2].reason")).isEqualTo("image_forbidden");
        mvc.perform(get("/api/v1/images/{id}", imageId).header("Authorization", stranger))
                .andExpect(status().isNotFound());
    }

    @Test
    void uploadRecusaArquivoQueNaoEImagem() throws Exception {
        mvc.perform(multipart("/api/v1/images")
                .file(new MockMultipartFile("file", "foto.png", "image/png", "<script>alert(1)</script>".getBytes()))
                .header("Authorization", owner))
                .andExpect(status().isBadRequest());
    }

    @Test
    void mesmaImagemEnviadaDuasVezesReaproveitaOArquivo() throws Exception {
        assertThat(upload(owner, PNG)).isEqualTo(upload(owner, PNG));
    }

    private String upload(String auth, byte[] content) throws Exception {
        String body = mvc.perform(multipart("/api/v1/images")
                .file(new MockMultipartFile("file", "foto.png", MediaType.IMAGE_PNG_VALUE, content))
                .header("Authorization", auth))
                .andExpect(status().isCreated())
                .andReturn().getResponse().getContentAsString();
        return JsonPath.read(body, "$.ref");
    }

    private void share(String email, String role) throws Exception {
        mvc.perform(post("/api/v1/boards/{id}/members", boardId).header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"email\": \"%s\", \"role\": \"%s\"}".formatted(email, role)))
                .andExpect(status().isCreated());
    }

    private String decrypt(byte[] file) throws Exception {
        Cipher cipher = Cipher.getInstance("AES/CBC/PKCS5Padding");
        cipher.init(Cipher.DECRYPT_MODE, new SecretKeySpec(Base64.getDecoder().decode(exportKey), "AES"),
                new IvParameterSpec(Arrays.copyOfRange(file, 5, 21)));
        return new String(cipher.doFinal(Arrays.copyOfRange(file, 21, file.length)), StandardCharsets.UTF_8);
    }
}
