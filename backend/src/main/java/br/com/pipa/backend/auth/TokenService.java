package br.com.pipa.backend.auth;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.time.Instant;
import java.util.Base64;
import java.util.HexFormat;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import br.com.pipa.backend.auth.dto.TokenResponse;
import br.com.pipa.backend.common.ApiException;
import br.com.pipa.backend.config.PipaProperties;
import br.com.pipa.backend.user.User;
import br.com.pipa.backend.user.UserRepository;

/**
 * Tokens do app: access token JWT curto + refresh token opaco com rotação.
 * O banco guarda só o SHA-256 do refresh token. Reutilizar um refresh token já
 * trocado indica vazamento: todos os tokens da conta são revogados.
 */
@Service
public class TokenService {

    private static final SecureRandom RANDOM = new SecureRandom();

    private final JwtEncoder jwtEncoder;
    private final RefreshTokenRepository refreshTokens;
    private final UserRepository users;
    private final PipaProperties.Jwt config;

    public TokenService(JwtEncoder jwtEncoder, RefreshTokenRepository refreshTokens, UserRepository users,
            PipaProperties props) {
        this.jwtEncoder = jwtEncoder;
        this.refreshTokens = refreshTokens;
        this.users = users;
        this.config = props.jwt();
    }

    @Transactional
    public TokenResponse issue(User user, String deviceName) {
        return issue(user.getId(), user.getEmail(), deviceName);
    }

    @Transactional(noRollbackFor = ApiException.class)
    public TokenResponse refresh(String rawRefreshToken) {
        RefreshToken current = refreshTokens.findByTokenHash(sha256(rawRefreshToken))
                .orElseThrow(TokenService::invalid);
        if (current.isRevoked()) {
            refreshTokens.revokeAllForUser(current.getUserId(), Instant.now());
            throw invalid();
        }
        if (current.isExpired()) {
            throw invalid();
        }
        User user = users.findActiveById(current.getUserId()).orElse(null);
        if (user == null) {
            current.revoke();
            throw invalid();
        }
        current.revoke();
        return issue(user.getId(), user.getEmail(), current.getDeviceName());
    }

    @Transactional
    public void revoke(String rawRefreshToken) {
        refreshTokens.findByTokenHash(sha256(rawRefreshToken)).ifPresent(RefreshToken::revoke);
    }

    @Transactional
    public void revokeAll(UUID userId) {
        refreshTokens.revokeAllForUser(userId, Instant.now());
    }

    private TokenResponse issue(UUID userId, String email, String deviceName) {
        Instant now = Instant.now();
        JwtClaimsSet claims = JwtClaimsSet.builder()
                .issuer(config.issuer())
                .subject(userId.toString())
                .claim("email", email)
                .issuedAt(now)
                .expiresAt(now.plus(config.accessTtl()))
                .build();
        String accessToken = jwtEncoder
                .encode(JwtEncoderParameters.from(JwsHeader.with(MacAlgorithm.HS256).build(), claims))
                .getTokenValue();

        byte[] bytes = new byte[32];
        RANDOM.nextBytes(bytes);
        String refreshToken = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
        refreshTokens.save(new RefreshToken(userId, sha256(refreshToken), deviceName,
                now.plus(config.refreshTtl())));

        return new TokenResponse(accessToken, "Bearer", config.accessTtl().toSeconds(), refreshToken);
    }

    private static ApiException invalid() {
        return new ApiException(HttpStatus.UNAUTHORIZED, "Sessão expirada. Entre novamente.");
    }

    static String sha256(String value) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(value.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }
}
