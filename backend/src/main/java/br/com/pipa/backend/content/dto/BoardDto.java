package br.com.pipa.backend.content.dto;

import java.time.Instant;
import java.util.UUID;

import br.com.pipa.backend.board.BoardRole;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Prancha no sync. Na escrita, {@code updatedAt}, {@code version}, {@code deleted}
 * e {@code role} são ignorados (definidos pelo servidor).
 */
public record BoardDto(
        UUID id,
        @NotBlank @Size(max = 200) String title,
        @NotNull @Min(1) @Max(16) Integer defaultLayoutRows,
        @NotNull @Min(1) @Max(16) Integer defaultLayoutCols,
        @NotNull Boolean showActivityBar,
        @NotNull Boolean showSidebar,
        @NotNull @Min(1) @Max(16) Integer sidebarRows,
        Instant createdAt,
        Instant updatedAt,
        Long version,
        Boolean deleted,
        BoardRole role) {

    public BoardDto withRole(BoardRole role) {
        return new BoardDto(id, title, defaultLayoutRows, defaultLayoutCols, showActivityBar, showSidebar,
                sidebarRows, createdAt, updatedAt, version, deleted, role);
    }
}
