package br.com.pipa.backend;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.clearInvocations;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.regex.Matcher;
import java.util.regex.Pattern;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.http.MediaType;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.ResultActions;

import com.jayway.jsonpath.JsonPath;

import br.com.pipa.backend.common.MailService;
import jakarta.servlet.http.Cookie;

class PasswordResetApiTest extends ApiTestBase {

    private static final Pattern LINK = Pattern.compile("/redefinir-senha#codigo=([A-Za-z0-9_-]+)");

    @MockitoBean
    MailService mail;

    private Cookie xsrf;
    private String email;

    @BeforeEach
    void setUp() throws Exception {
        xsrf = mvc.perform(get("/api/v1/auth/csrf")).andReturn().getResponse().getCookie("XSRF-TOKEN");
        email = uniqueEmail("esqueceu");
        register(email);
        clearInvocations(mail);
    }

    @Test
    void linkDoEmailTrocaASenhaEDesconectaOApp() throws Exception {
        String refresh = refreshToken();

        forgot(email.toUpperCase()).andExpect(status().isNoContent());
        String token = tokenFromMail();

        reset(token, "nova-senha-456").andExpect(status().isNoContent());

        // Senha nova vale, a antiga não
        login(email, "nova-senha-456").andExpect(status().isOk());
        login(email, PASSWORD).andExpect(status().isUnauthorized());
        // Tablets precisam entrar de novo
        mvc.perform(post("/api/v1/auth/token/refresh").contentType(MediaType.APPLICATION_JSON)
                .content("{\"refreshToken\": \"%s\"}".formatted(refresh)))
                .andExpect(status().isUnauthorized());

        // O link é de uso único
        reset(token, "outra-senha-789").andExpect(status().isBadRequest());
    }

    @Test
    void emailSemContaRespondeIgualENaoEnvia() throws Exception {
        forgot(uniqueEmail("ninguem")).andExpect(status().isNoContent());
        verify(mail, never()).send(anyString(), anyString(), anyString());
    }

    @Test
    void novoPedidoInvalidaOLinkAnterior() throws Exception {
        forgot(email);
        String first = tokenFromMail();
        clearInvocations(mail);
        forgot(email);
        String second = tokenFromMail();

        reset(first, "nova-senha-456").andExpect(status().isBadRequest());
        reset(second, "nova-senha-456").andExpect(status().isNoContent());
    }

    @Test
    void linkVencidoNaoVale() throws Exception {
        forgot(email);
        String token = tokenFromMail();
        jdbc.sql("update password_resets set expires_at = now() - interval '1 minute' where used_at is null")
                .update();

        reset(token, "nova-senha-456").andExpect(status().isBadRequest());
        login(email, PASSWORD).andExpect(status().isOk());
    }

    @Test
    void limitaPedidosPorHora() throws Exception {
        for (int i = 0; i < 5; i++) {
            forgot(email).andExpect(status().isNoContent());
        }
        verify(mail, times(3)).send(eq(email), anyString(), anyString());
    }

    @Test
    void senhaCurtaERecusada() throws Exception {
        forgot(email);
        reset(tokenFromMail(), "curta").andExpect(status().isBadRequest());
    }

    @Test
    void semCsrfERecusado() throws Exception {
        mvc.perform(post("/api/v1/auth/forgot-password").contentType(MediaType.APPLICATION_JSON)
                .content("{\"email\": \"%s\"}".formatted(email)))
                .andExpect(status().isForbidden());
    }

    private ResultActions forgot(String address) throws Exception {
        return mvc.perform(post("/api/v1/auth/forgot-password").cookie(xsrf).header("X-XSRF-TOKEN", xsrf.getValue())
                .contentType(MediaType.APPLICATION_JSON).content("{\"email\": \"%s\"}".formatted(address)));
    }

    private ResultActions reset(String token, String newPassword) throws Exception {
        return mvc.perform(post("/api/v1/auth/reset-password").cookie(xsrf).header("X-XSRF-TOKEN", xsrf.getValue())
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"token\": \"%s\", \"newPassword\": \"%s\"}".formatted(token, newPassword)));
    }

    private ResultActions login(String address, String password) throws Exception {
        return mvc.perform(post("/api/v1/auth/token").contentType(MediaType.APPLICATION_JSON)
                .content("{\"email\": \"%s\", \"password\": \"%s\"}".formatted(address, password)));
    }

    private String refreshToken() throws Exception {
        String body = login(email, PASSWORD).andReturn().getResponse().getContentAsString();
        return JsonPath.read(body, "$.refreshToken");
    }

    private String tokenFromMail() {
        ArgumentCaptor<String> text = ArgumentCaptor.forClass(String.class);
        verify(mail).send(eq(email), anyString(), text.capture());
        Matcher m = LINK.matcher(text.getValue());
        assertThat(m.find()).isTrue();
        return m.group(1);
    }
}
