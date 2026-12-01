package br.com.pipa.backend.content.dto;

import java.time.Instant;
import java.util.UUID;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record SidebarButtonDto(
        UUID id,
        @NotNull UUID boardId,
        @NotNull Integer sortOrder,
        @NotNull @Size(max = 500) String textDisplay,
        @Size(max = 2000) String textTts,
        @Size(max = 1000) String imageRef,
        @Min(0) @Max(0xFFFFFFFFL) Long bgColor,
        @Min(0) @Max(0xFFFFFFFFL) Long borderColor,
        @NotNull Boolean actionVocalize,
        UUID actionNavigateToPageId,
        Instant createdAt,
        Instant updatedAt,
        Long version,
        Boolean deleted) {
}
