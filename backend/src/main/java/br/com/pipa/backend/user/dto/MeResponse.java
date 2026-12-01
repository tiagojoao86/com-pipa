package br.com.pipa.backend.user.dto;

import java.time.Instant;
import java.util.UUID;

import br.com.pipa.backend.user.User;

public record MeResponse(UUID id, String email, String name, String nickname, Instant createdAt) {

    public static MeResponse from(User user) {
        return new MeResponse(user.getId(), user.getEmail(), user.getName(), user.getNickname(),
                user.getCreatedAt());
    }
}
