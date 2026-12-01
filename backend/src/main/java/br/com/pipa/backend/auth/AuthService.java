package br.com.pipa.backend.auth;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import br.com.pipa.backend.auth.dto.RegisterRequest;
import br.com.pipa.backend.board.BoardMembers;
import br.com.pipa.backend.common.ApiException;
import br.com.pipa.backend.common.SyncLock;
import br.com.pipa.backend.user.Emails;
import br.com.pipa.backend.user.User;
import br.com.pipa.backend.user.UserRepository;

@Service
public class AuthService {

    private static final String INVALID_CREDENTIALS = "E-mail ou senha inválidos.";

    private final UserRepository users;
    private final BoardMembers boardMembers;
    private final SyncLock syncLock;
    private final PasswordEncoder passwordEncoder;
    private final LoginAttemptService loginAttempts;
    /** Hash fixo para comparar quando o e-mail não existe, igualando o tempo de resposta. */
    private final String dummyHash;

    public AuthService(UserRepository users, BoardMembers boardMembers, SyncLock syncLock,
            PasswordEncoder passwordEncoder, LoginAttemptService loginAttempts) {
        this.users = users;
        this.boardMembers = boardMembers;
        this.syncLock = syncLock;
        this.passwordEncoder = passwordEncoder;
        this.loginAttempts = loginAttempts;
        this.dummyHash = passwordEncoder.encode("senha-que-nunca-confere");
    }

    @Transactional
    public User register(RegisterRequest req) {
        String email = Emails.normalize(req.email());
        if (users.existsByEmailIgnoreCase(email)) {
            throw ApiException.conflict("Já existe uma conta com este e-mail.");
        }
        User user = users.saveAndFlush(new User(email, passwordEncoder.encode(req.password()),
                blankToNull(req.name()), blankToNull(req.nickname())));
        // Pranchas compartilhadas com este e-mail antes do cadastro passam a aparecer na conta
        syncLock.acquire();
        boardMembers.linkPendingInvites(email, user.getId());
        return user;
    }

    /** Valida e-mail e senha, com limite de tentativas. Usado pelo login do app e do portal. */
    @Transactional(readOnly = true)
    public User verifyCredentials(String rawEmail, String password, String clientIp) {
        String email = Emails.normalize(rawEmail);
        if (loginAttempts.isBlocked(email, clientIp)) {
            throw new ApiException(HttpStatus.TOO_MANY_REQUESTS,
                    "Muitas tentativas de login. Aguarde alguns minutos e tente novamente.");
        }
        User user = users.findActiveByEmail(email).orElse(null);
        boolean matches = passwordEncoder.matches(password, user != null ? user.getPasswordHash() : dummyHash);
        if (user == null || !matches) {
            loginAttempts.recordFailure(email, clientIp);
            throw new ApiException(HttpStatus.UNAUTHORIZED, INVALID_CREDENTIALS);
        }
        loginAttempts.reset(email, clientIp);
        return user;
    }

    public static Authentication toAuthentication(User user) {
        return UsernamePasswordAuthenticationToken.authenticated(
                new AuthUser(user.getId(), user.getEmail()), null,
                List.of(new SimpleGrantedAuthority("ROLE_USER")));
    }

    static String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
