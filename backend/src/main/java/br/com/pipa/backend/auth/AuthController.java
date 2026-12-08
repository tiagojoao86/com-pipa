package br.com.pipa.backend.auth;

import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.context.SecurityContextRepository;
import org.springframework.security.web.csrf.CsrfToken;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import br.com.pipa.backend.auth.dto.LoginRequest;
import br.com.pipa.backend.auth.dto.RefreshRequest;
import br.com.pipa.backend.auth.dto.RegisterRequest;
import br.com.pipa.backend.auth.dto.TokenResponse;
import br.com.pipa.backend.common.ApiException;
import br.com.pipa.backend.user.User;
import br.com.pipa.backend.user.UserRepository;
import br.com.pipa.backend.user.dto.MeResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/**
 * Cadastro e login.
 * <ul>
 * <li>Portal: {@code POST/DELETE /auth/session} (cookie de sessão);</li>
 * <li>App: {@code POST /auth/token}, {@code /auth/token/refresh}, {@code /auth/token/revoke} (JWT);</li>
 * <li>Esqueci a senha: {@code POST /auth/forgot-password} e {@code /auth/reset-password}.</li>
 * </ul>
 */
@RestController
@RequestMapping("/api/v1/auth")
public class AuthController {

    private final AuthService authService;
    private final TokenService tokenService;
    private final SecurityContextRepository securityContextRepository;
    private final UserRepository users;
    private final PasswordResetService passwordReset;

    public AuthController(AuthService authService, TokenService tokenService,
            SecurityContextRepository securityContextRepository, UserRepository users,
            PasswordResetService passwordReset) {
        this.authService = authService;
        this.tokenService = tokenService;
        this.securityContextRepository = securityContextRepository;
        this.users = users;
        this.passwordReset = passwordReset;
    }

    /** Força a emissão do cookie XSRF-TOKEN; o portal chama ao iniciar. */
    @GetMapping("/csrf")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void csrf(CsrfToken token) {
        token.getToken();
    }

    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    public MeResponse register(@Valid @RequestBody RegisterRequest req) {
        return MeResponse.from(authService.register(req));
    }

    // ── Portal (sessão) ──────────────────────────────────────────

    @PostMapping("/session")
    public MeResponse login(@Valid @RequestBody LoginRequest req, HttpServletRequest request,
            HttpServletResponse response) {
        User user = authService.verifyCredentials(req.email(), req.password(), request.getRemoteAddr());

        // Novo id de sessão a cada login (evita fixação de sessão)
        HttpSession existing = request.getSession(false);
        if (existing != null) {
            existing.invalidate();
        }
        request.getSession(true);

        SecurityContext context = SecurityContextHolder.createEmptyContext();
        context.setAuthentication(AuthService.toAuthentication(user));
        SecurityContextHolder.setContext(context);
        securityContextRepository.saveContext(context, request, response);
        return MeResponse.from(user);
    }

    /**
     * Troca a sessão do portal por tokens do app, para o app compilado para web
     * rodar dentro do portal sem pedir a senha de novo. Exige sessão (não JWT) e
     * CSRF: fica fora de /auth/token*, que dispensa CSRF.
     */
    @PostMapping("/session/token")
    public TokenResponse tokenFromSession(Authentication auth) {
        if (!CurrentUser.isSession(auth)) {
            throw ApiException.forbidden("Use a sessão do portal.");
        }
        User user = users.findActiveById(CurrentUser.id(auth))
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "Sessão expirada."));
        return tokenService.issue(user, "Portal (navegador)");
    }

    @DeleteMapping("/session")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void logout(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        SecurityContextHolder.clearContext();
    }

    // ── Esqueci a senha ──────────────────────────────────────────

    public record ForgotPasswordRequest(
            @NotBlank(message = "Informe o e-mail.") @Email(message = "E-mail inválido.") @Size(max = 320) String email) {
    }

    public record ResetPasswordRequest(
            @NotBlank @Size(max = 200) String token,
            @NotBlank(message = "Informe a nova senha.") @Size(min = 8, max = 72, message = "A senha deve ter entre 8 e 72 caracteres.") String newPassword) {
    }

    /** Sempre 204, exista ou não a conta (não revela quem tem cadastro). */
    @PostMapping("/forgot-password")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void forgotPassword(@Valid @RequestBody ForgotPasswordRequest req) {
        passwordReset.request(req.email());
    }

    @PostMapping("/reset-password")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void resetPassword(@Valid @RequestBody ResetPasswordRequest req) {
        passwordReset.reset(req.token(), req.newPassword());
    }

    // ── App (JWT) ────────────────────────────────────────────────

    @PostMapping("/token")
    public TokenResponse token(@Valid @RequestBody LoginRequest req, HttpServletRequest request) {
        User user = authService.verifyCredentials(req.email(), req.password(), request.getRemoteAddr());
        return tokenService.issue(user, AuthService.blankToNull(req.deviceName()));
    }

    @PostMapping("/token/refresh")
    public TokenResponse refresh(@Valid @RequestBody RefreshRequest req) {
        return tokenService.refresh(req.refreshToken());
    }

    @PostMapping("/token/revoke")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void revoke(@Valid @RequestBody RefreshRequest req) {
        tokenService.revoke(req.refreshToken());
    }
}
