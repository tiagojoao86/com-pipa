package br.com.pipa.backend.content.dto;

import java.time.Instant;
import java.util.UUID;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record PageDto(
        UUID id,
        @NotNull UUID boardId,
        @NotBlank @Size(max = 200) String title,
        @NotNull Integer sortOrder,
        /** Cor ARGB (ex.: 0xFFFFFFFF = 4294967295). */
        @NotNull @Min(0) @Max(0xFFFFFFFFL) Long bgColor,
        @Size(max = 1000) String coverImageRef,
        @Min(1) @Max(16) Integer layoutRows,
        @Min(1) @Max(16) Integer layoutCols,
        Instant createdAt,
        Instant updatedAt,
        Long version,
        Boolean deleted) {
}
