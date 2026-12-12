package br.com.pipa.backend.content.dto;

import java.time.Instant;
import java.util.UUID;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/** {@code boardId} é derivado da página pelo servidor (o app não precisa enviar). */
public record ButtonDto(
        UUID id,
        UUID boardId,
        @NotNull UUID pageId,
        @NotNull @Min(0) Integer subPageIndex,
        @NotNull @Min(0) @Max(15) Integer gridRow,
        @NotNull @Min(0) @Max(15) Integer gridCol,
        @NotNull @Size(max = 500) String textDisplay,
        @Size(max = 2000) String textTts,
        @Size(max = 1000) String imageRef,
        @Min(0) @Max(0xFFFFFFFFL) Long bgColor,
        @Min(0) @Max(0xFFFFFFFFL) Long borderColor,
        @NotNull Boolean actionVocalize,
        UUID actionNavigateToPageId,
        /** Abre o popup de conjugação do verbo. Nulo (app antigo) mantém o valor atual. */
        Boolean conjugateVerb,
        Instant createdAt,
        Instant updatedAt,
        Long version,
        Boolean deleted) {
}
