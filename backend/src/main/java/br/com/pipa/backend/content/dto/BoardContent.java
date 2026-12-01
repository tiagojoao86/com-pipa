package br.com.pipa.backend.content.dto;

import java.util.List;

/** Prancha completa (sem itens excluídos), com o papel da conta em {@code board.role}. */
public record BoardContent(BoardDto board, List<PageDto> pages, List<ButtonDto> buttons,
        List<SidebarButtonDto> sidebarButtons) {
}
