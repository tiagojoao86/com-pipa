package br.com.pipa.backend.user;

import java.util.UUID;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import br.com.pipa.backend.auth.TokenService;
import br.com.pipa.backend.common.ApiException;
import br.com.pipa.backend.user.dto.ChangePasswordRequest;
import br.com.pipa.backend.user.dto.UpdateProfileRequest;

@Service
public class MeService {

    private final UserRepository users;
    private final PasswordEncoder passwordEncoder;
    private final TokenService tokenService;

    public MeService(UserRepository users, PasswordEncoder passwordEncoder, TokenService tokenService) {
        this.users = users;
        this.passwordEncoder = passwordEncoder;
        this.tokenService = tokenService;
    }

    @Transactional(readOnly = true)
    public User get(UUID userId) {
        return users.findActiveById(userId)
                .orElseThrow(() -> ApiException.notFound("Conta não encontrada."));
    }

    @Transactional
    public User updateProfile(UUID userId, UpdateProfileRequest req) {
        User user = get(userId);
        user.updateProfile(trimToNull(req.name()), trimToNull(req.nickname()));
        return user;
    }

    /** Troca a senha e desconecta o app em todos os dispositivos (revoga os refresh tokens). */
    @Transactional
    public void changePassword(UUID userId, ChangePasswordRequest req) {
        User user = get(userId);
        if (!passwordEncoder.matches(req.currentPassword(), user.getPasswordHash())) {
            throw ApiException.badRequest("Senha atual incorreta.");
        }
        if (req.currentPassword().equals(req.newPassword())) {
            throw ApiException.badRequest("A nova senha deve ser diferente da atual.");
        }
        user.changePasswordHash(passwordEncoder.encode(req.newPassword()));
        tokenService.revokeAll(userId);
    }

    private static String trimToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
