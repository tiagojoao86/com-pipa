package br.com.pipa.backend.board.dto;

import java.util.List;

import jakarta.validation.constraints.NotNull;

public record UpdateTagsRequest(@NotNull List<String> tags) {
}
