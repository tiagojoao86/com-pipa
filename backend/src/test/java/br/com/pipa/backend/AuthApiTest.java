package br.com.pipa.backend;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MvcResult;

import com.jayway.jsonpath.JsonPath;

import jakarta.servlet.http.Cookie;

class AuthApiTest extends ApiTestBase {

    @Test
    void cadastroDuplicadoIgnoraMaiusculas() throws Exception {
        String email = uniqueEmail("dup");
        register(email);
        mvc.perform(post("/api/v1/auth/register")
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {"email": "%s", "password": "%s"}
                        """.formatted(email.toUpperCase(), PASSWORD)))
                .andExpect(status().isConflict());
    }

    @Test
    void cadastroValidaSenhaCurta() throws Exception {
        mvc.perform(post("/api/v1/auth/register")
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {"email": "%s", "password": "curta"}
                        """.formatted(uniqueEmail("curta"))))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.fields.password").exists());
    }

    @Test
    void semAutenticacaoResponde401() throws Exception {
        mvc.perform(get("/api/v1/me")).andExpect(status().isUnauthorized());
        mvc.perform(get("/api/v1/me").header("Authorization", "Bearer token-invalido"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void appLoginRefreshComRotacaoEDeteccaoDeReuso() throws Exception {
        String email = uniqueEmail("app");
        register(email);

        String login = tokenLogin(email, PASSWORD).getResponse().getContentAsString();
        String access = JsonPath.read(login, "$.accessToken");
        String refresh1 = JsonPath.read(login, "$.refreshToken");

        mvc.perform(get("/api/v1/me").header("Authorization", "Bearer " + access))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.email").value(email));

        String refreshed = refresh(refresh1).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        String refresh2 = JsonPath.read(refreshed, "$.refreshToken");
        assertThat(refresh2).isNotEqualTo(refresh1);

        // Reusar o token já trocado revoga tudo — inclusive o novo
        refresh(refresh1).andExpect(status().isUnauthorized());
        refresh(refresh2).andExpect(status().isUnauthorized());
    }

    @Test
    void senhaErradaELimiteDeTentativas() throws Exception {
        String email = uniqueEmail("limite");
        register(email);
        for (int i = 0; i < 5; i++) {
            mvc.perform(tokenRequest(email, "senha-errada")).andExpect(status().isUnauthorized());
        }
        // Bloqueado mesmo com a senha certa
        mvc.perform(tokenRequest(email, PASSWORD)).andExpect(status().isTooManyRequests());
    }

    @Test
    void emailInexistenteTemMesmaRespostaQueSenhaErrada() throws Exception {
        mvc.perform(tokenRequest(uniqueEmail("nao-existe"), PASSWORD))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.detail").value("E-mail ou senha inválidos."));
    }

    @Test
    void portalLoginExigeCsrfComoOAngularEnvia() throws Exception {
        String email = uniqueEmail("portal");
        UUID userId = register(email);
        String loginBody = """
                {"email": "%s", "password": "%s"}
                """.formatted(email, PASSWORD);

        // Sem token CSRF: recusado
        mvc.perform(post("/api/v1/auth/session").contentType(MediaType.APPLICATION_JSON).content(loginBody))
                .andExpect(status().isForbidden());

        // Fluxo do Angular: GET /csrf → cookie XSRF-TOKEN → header X-XSRF-TOKEN
        Cookie xsrf = mvc.perform(get("/api/v1/auth/csrf"))
                .andExpect(status().isNoContent())
                .andReturn().getResponse().getCookie("XSRF-TOKEN");
        assertThat(xsrf).isNotNull();
        assertThat(xsrf.isHttpOnly()).isFalse();

        MvcResult login = mvc.perform(post("/api/v1/auth/session")
                .cookie(xsrf).header("X-XSRF-TOKEN", xsrf.getValue())
                .contentType(MediaType.APPLICATION_JSON).content(loginBody))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.email").value(email))
                .andReturn();
        // O Spring Session escreve o cabeçalho Set-Cookie diretamente
        String setCookie = login.getResponse().getHeaders("Set-Cookie").stream()
                .filter(h -> h.startsWith("PIPA_SESSION=")).findFirst().orElse(null);
        assertThat(setCookie).isNotNull().contains("HttpOnly").contains("SameSite=Lax");
        Cookie session = new Cookie("PIPA_SESSION", setCookie.substring("PIPA_SESSION=".length(), setCookie.indexOf(';')));

        // Sessão gravada no Postgres (sobrevive a reinício do backend)
        Integer stored = jdbc.sql("select count(*) from spring_session where principal_name = :id")
                .param("id", userId.toString()).query(Integer.class).single();
        assertThat(stored).isEqualTo(1);

        mvc.perform(get("/api/v1/me").cookie(session)).andExpect(status().isOk());

        // Escrita com sessão sem CSRF: recusada
        mvc.perform(patch("/api/v1/me").cookie(session)
                .contentType(MediaType.APPLICATION_JSON).content("{\"nickname\": \"X\"}"))
                .andExpect(status().isForbidden());

        mvc.perform(patch("/api/v1/me").cookie(session, xsrf).header("X-XSRF-TOKEN", xsrf.getValue())
                .contentType(MediaType.APPLICATION_JSON).content("{\"name\": \"Nome Novo\", \"nickname\": \"Apelido\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.name").value("Nome Novo"))
                .andExpect(jsonPath("$.nickname").value("Apelido"));

        mvc.perform(delete("/api/v1/auth/session").cookie(session, xsrf).header("X-XSRF-TOKEN", xsrf.getValue()))
                .andExpect(status().isNoContent());
        mvc.perform(get("/api/v1/me").cookie(session)).andExpect(status().isUnauthorized());
    }

    @Test
    void sessaoDoPortalViraTokenDoAppWeb() throws Exception {
        String email = uniqueEmail("appweb");
        register(email);
        Cookie xsrf = mvc.perform(get("/api/v1/auth/csrf")).andReturn().getResponse().getCookie("XSRF-TOKEN");
        MvcResult login = mvc.perform(post("/api/v1/auth/session")
                .cookie(xsrf).header("X-XSRF-TOKEN", xsrf.getValue())
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"email\": \"%s\", \"password\": \"%s\"}".formatted(email, PASSWORD)))
                .andExpect(status().isOk()).andReturn();
        String setCookie = login.getResponse().getHeaders("Set-Cookie").stream()
                .filter(h -> h.startsWith("PIPA_SESSION=")).findFirst().orElseThrow();
        Cookie session = new Cookie("PIPA_SESSION", setCookie.substring("PIPA_SESSION=".length(), setCookie.indexOf(';')));

        // Sem sessão: 401; com sessão mas sem CSRF: 403
        mvc.perform(post("/api/v1/auth/session/token").cookie(xsrf).header("X-XSRF-TOKEN", xsrf.getValue()))
                .andExpect(status().isUnauthorized());
        mvc.perform(post("/api/v1/auth/session/token").cookie(session))
                .andExpect(status().isForbidden());

        String body = mvc.perform(post("/api/v1/auth/session/token")
                .cookie(session, xsrf).header("X-XSRF-TOKEN", xsrf.getValue()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.refreshToken").isNotEmpty())
                .andReturn().getResponse().getContentAsString();
        String access = com.jayway.jsonpath.JsonPath.read(body, "$.accessToken");
        mvc.perform(get("/api/v1/me").header("Authorization", "Bearer " + access))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.email").value(email));

        // Um token não gera outro token por aqui (só a sessão do portal)
        mvc.perform(post("/api/v1/auth/session/token").header("Authorization", "Bearer " + access))
                .andExpect(status().isForbidden());
    }

    @Test
    void trocarSenhaRevogaTokensDoApp() throws Exception {
        String email = uniqueEmail("senha");
        register(email);
        String login = tokenLogin(email, PASSWORD).getResponse().getContentAsString();
        String access = "Bearer " + JsonPath.read(login, "$.accessToken");
        String refresh = JsonPath.read(login, "$.refreshToken");

        mvc.perform(post("/api/v1/me/password").header("Authorization", access)
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {"currentPassword": "errada-123", "newPassword": "nova-senha-456"}
                        """))
                .andExpect(status().isBadRequest());

        mvc.perform(post("/api/v1/me/password").header("Authorization", access)
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {"currentPassword": "%s", "newPassword": "nova-senha-456"}
                        """.formatted(PASSWORD)))
                .andExpect(status().isNoContent());

        refresh(refresh).andExpect(status().isUnauthorized());
        mvc.perform(tokenRequest(email, PASSWORD)).andExpect(status().isUnauthorized());
        mvc.perform(tokenRequest(email, "nova-senha-456")).andExpect(status().isOk());
    }

    private MvcResult tokenLogin(String email, String password) throws Exception {
        return mvc.perform(tokenRequest(email, password)).andExpect(status().isOk()).andReturn();
    }

    private org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder tokenRequest(String email,
            String password) {
        return post("/api/v1/auth/token")
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {"email": "%s", "password": "%s", "deviceName": "Tablet teste"}
                        """.formatted(email, password));
    }

    private org.springframework.test.web.servlet.ResultActions refresh(String refreshToken) throws Exception {
        return mvc.perform(post("/api/v1/auth/token/refresh")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"refreshToken\": \"%s\"}".formatted(refreshToken)));
    }
}
