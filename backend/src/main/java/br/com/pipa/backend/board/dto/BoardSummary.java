package br.com.pipa.backend.board.dto;

import java.time.Instant;
import java.util.UUID;

import br.com.pipa.backend.board.BoardRole;

/**
 * Item da lista de pranchas.
 *
 * @param role   papel da conta logada nesta prancha
 * @param shared prancha compartilhada com alguém (ou comigo)
 */
public record BoardSummary(UUID id, String title, Instant createdAt, Instant updatedAt, BoardRole role,
        boolean shared, String ownerName, String ownerEmail) {
}
