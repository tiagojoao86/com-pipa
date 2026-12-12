package br.com.pipa.backend.content;

import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import br.com.pipa.backend.board.BoardQueries;
import br.com.pipa.backend.board.BoardRole;
import br.com.pipa.backend.board.BoardTags;
import br.com.pipa.backend.board.dto.BoardSummary;
import br.com.pipa.backend.common.ApiException;
import br.com.pipa.backend.common.SyncLock;
import br.com.pipa.backend.content.dto.BoardContent;
import br.com.pipa.backend.content.dto.BoardDto;
import br.com.pipa.backend.content.dto.ButtonDto;
import br.com.pipa.backend.content.dto.PageDto;
import br.com.pipa.backend.content.dto.SidebarButtonDto;
import br.com.pipa.backend.image.ImageService;

/** Ações sobre a prancha inteira: criar, ler, duplicar, excluir e exportar. */
@Service
public class BoardContentService {

    private final ContentRepository content;
    private final BoardQueries boardQueries;
    private final ImageService images;
    private final PipaExporter exporter;
    private final SyncLock syncLock;
    private final BoardTags boardTags;

    public BoardContentService(ContentRepository content, BoardQueries boardQueries, ImageService images,
            PipaExporter exporter, SyncLock syncLock, BoardTags boardTags) {
        this.content = content;
        this.boardQueries = boardQueries;
        this.images = images;
        this.exporter = exporter;
        this.syncLock = syncLock;
        this.boardTags = boardTags;
    }

    @Transactional(readOnly = true)
    public BoardContent get(UUID boardId, UUID userId) {
        BoardRole role = requireAccess(boardId, userId);
        BoardDto board = content.board(boardId).orElseThrow().withRole(role);
        return new BoardContent(board, content.pagesOf(boardId), content.buttonsOf(boardId),
                content.sidebarButtonsOf(boardId));
    }

    /**
     * Prancha nova e vazia, com a primeira página (igual ao "Nova prancha" do app).
     * Chega aos tablets e ao app web pelo sync.
     */
    @Transactional
    public BoardSummary create(UUID userId, String title) {
        syncLock.acquire();
        UUID boardId = UUID.randomUUID();
        content.insertBoard(boardId, new BoardDto(boardId, truncate(title.trim(), 200), 4, 4, true, true, 4, false, false,
                null, null, null, null, null), userId, userId);
        UUID pageId = UUID.randomUUID();
        content.insertPage(pageId, new PageDto(pageId, boardId, "Página 1", 0, 0xFFFFFFFFL, null, null, null,
                null, null, null, null), userId);
        return boardQueries.listAccessible(userId).stream()
                .filter(s -> s.id().equals(boardId)).findFirst().orElseThrow();
    }

    /**
     * Cópia independente na conta de quem duplicou (qualquer papel pode duplicar).
     * Links de navegação entre páginas apontam para as páginas da cópia.
     */
    @Transactional
    public BoardSummary duplicate(UUID boardId, UUID userId, String title) {
        BoardContent source = get(boardId, userId);
        syncLock.acquire();

        UUID newBoardId = UUID.randomUUID();
        BoardDto b = source.board();
        String newTitle = title != null && !title.isBlank() ? title.trim() : "Cópia de " + b.title();
        content.insertBoard(newBoardId, new BoardDto(newBoardId, truncate(newTitle, 200), b.defaultLayoutRows(),
                b.defaultLayoutCols(), b.showActivityBar(), b.showSidebar(), b.sidebarRows(), b.useTu(),
                b.conjugationLongPress(), null, null, null, null,
                null), userId, userId);

        Map<UUID, UUID> pageIds = new HashMap<>();
        source.pages().forEach(p -> pageIds.put(p.id(), UUID.randomUUID()));

        for (PageDto p : source.pages()) {
            UUID id = pageIds.get(p.id());
            content.insertPage(id, new PageDto(id, newBoardId, p.title(), p.sortOrder(), p.bgColor(),
                    p.coverImageRef(), p.layoutRows(), p.layoutCols(), null, null, null, null), userId);
        }
        for (ButtonDto bt : source.buttons()) {
            UUID id = UUID.randomUUID();
            content.insertButton(id, newBoardId, new ButtonDto(id, newBoardId, pageIds.get(bt.pageId()),
                    bt.subPageIndex(), bt.gridRow(), bt.gridCol(), bt.textDisplay(), bt.textTts(), bt.imageRef(),
                    bt.bgColor(), bt.borderColor(), bt.actionVocalize(), pageIds.get(bt.actionNavigateToPageId()),
                    bt.conjugateVerb(),
                    null, null, null, null), userId);
        }
        for (SidebarButtonDto s : source.sidebarButtons()) {
            UUID id = UUID.randomUUID();
            content.insertSidebarButton(id, new SidebarButtonDto(id, newBoardId, s.sortOrder(), s.textDisplay(),
                    s.textTts(), s.imageRef(), s.bgColor(), s.borderColor(), s.actionVocalize(),
                    pageIds.get(s.actionNavigateToPageId()), null, null, null, null), userId);
        }
        images.copyLinks(boardId, newBoardId);
        boardTags.copy(userId, boardId, newBoardId);

        return boardQueries.listAccessible(userId).stream()
                .filter(s -> s.id().equals(newBoardId)).findFirst().orElseThrow();
    }

    /** Só o dono exclui; a prancha some para todas as pessoas com acesso (no portal e nos tablets). */
    @Transactional
    public void delete(UUID boardId, UUID userId) {
        if (requireAccess(boardId, userId) != BoardRole.OWNER) {
            throw ApiException.forbidden("Só o dono pode excluir a prancha.");
        }
        syncLock.acquire();
        content.deleteBoard(boardId, userId);
    }

    @Transactional(readOnly = true)
    public byte[] exportPipa(UUID boardId, UUID userId) {
        return exporter.export(get(boardId, userId));
    }

    private BoardRole requireAccess(UUID boardId, UUID userId) {
        return boardQueries.roleOf(boardId, userId)
                .orElseThrow(() -> ApiException.notFound("Prancha não encontrada."));
    }

    private static String truncate(String value, int max) {
        return value.length() <= max ? value : value.substring(0, max);
    }
}
