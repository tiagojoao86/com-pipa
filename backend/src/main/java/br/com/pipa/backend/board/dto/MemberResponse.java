package br.com.pipa.backend.board.dto;

import java.time.Instant;
import java.util.UUID;

import br.com.pipa.backend.board.BoardMembers;
import br.com.pipa.backend.board.BoardRole;

/** Não informa se o e-mail já tem conta (para não expor quem está cadastrado). */
public record MemberResponse(UUID id, String email, BoardRole role, Instant createdAt) {

    public static MemberResponse from(BoardMembers.Member m) {
        return new MemberResponse(m.id(), m.email(), m.role(), m.createdAt());
    }
}
