package br.com.pipa.backend.sync;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.stream.IntStream;
import java.util.stream.Stream;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import br.com.pipa.backend.board.BoardQueries;
import br.com.pipa.backend.board.BoardRole;
import br.com.pipa.backend.common.SyncLock;
import br.com.pipa.backend.content.ContentRepository;
import br.com.pipa.backend.content.ContentRepository.AccessEvent;
import br.com.pipa.backend.content.ContentRepository.RowState;
import br.com.pipa.backend.content.dto.BoardDto;
import br.com.pipa.backend.content.dto.ButtonDto;
import br.com.pipa.backend.content.dto.PageDto;
import br.com.pipa.backend.content.dto.SidebarButtonDto;
import br.com.pipa.backend.image.ImageService;
import br.com.pipa.backend.sync.SyncDtos.PushChange;
import br.com.pipa.backend.sync.SyncDtos.PushResult;
import br.com.pipa.backend.sync.SyncDtos.SyncChanges;
import jakarta.validation.Validator;

/**
 * Sync incremental registro a registro, nos dois sentidos.
 *
 * <ul>
 * <li><b>Push</b>: cada alteração é checada (permissão, consistência) e aplicada
 * na ordem em que chega. Conflito no mesmo registro: vale a última que chegou.
 * Editar algo que outra pessoa já excluiu é rejeitado (a exclusão vence).</li>
 * <li><b>Pull</b>: tudo com versão maior que o cursor, nas pranchas acessíveis,
 * mais a prancha completa quando a conta ganha acesso e a lista das que perdeu.</li>
 * </ul>
 */
@Service
public class SyncService {

    public static final int DEFAULT_LIMIT = 500;
    public static final int MAX_LIMIT = 1000;

    static final String FORBIDDEN = "forbidden";
    static final String DELETED = "deleted";
    static final String INVALID = "invalid";
    static final String PARENT_NOT_FOUND = "parent_not_found";
    static final String IMAGE_FORBIDDEN = "image_forbidden";

    /** Ordem de aplicação: pais antes dos filhos no upsert; filhos antes dos pais na exclusão. */
    private static final List<String> ORDER = List.of(
            "upsert:board", "upsert:page", "upsert:sidebarButton", "upsert:button",
            "delete:button", "delete:sidebarButton", "delete:page", "delete:board");

    private final ContentRepository content;
    private final BoardQueries boardQueries;
    private final ImageService images;
    private final SyncLock syncLock;
    private final Validator validator;

    public SyncService(ContentRepository content, BoardQueries boardQueries, ImageService images, SyncLock syncLock,
            Validator validator) {
        this.content = content;
        this.boardQueries = boardQueries;
        this.images = images;
        this.syncLock = syncLock;
        this.validator = validator;
    }

    // ── Push ─────────────────────────────────────────────────────

    @Transactional
    public List<PushResult> push(UUID userId, List<PushChange> changes) {
        syncLock.acquire();
        PushResult[] results = new PushResult[changes.size()];
        List<Integer> order = IntStream.range(0, changes.size()).boxed()
                .sorted(Comparator.comparingInt(i -> rank(changes.get(i))))
                .toList();
        for (int i : order) {
            results[i] = apply(userId, changes.get(i));
        }
        return List.of(results);
    }

    private PushResult apply(UUID userId, PushChange c) {
        if (c.id() == null || rank(c) == Integer.MAX_VALUE) {
            return PushResult.rejected(c, INVALID);
        }
        String reason = switch (c.op() + ":" + c.entity()) {
            case "upsert:board" -> upsertBoard(userId, c.id(), c.board());
            case "upsert:page" -> upsertPage(userId, c.id(), c.page());
            case "upsert:button" -> upsertButton(userId, c.id(), c.button());
            case "upsert:sidebarButton" -> upsertSidebarButton(userId, c.id(), c.sidebarButton());
            case "delete:board" -> deleteBoard(userId, c.id());
            case "delete:page" -> deleteChild(userId, content.findPage(c.id()), () -> content.deletePage(c.id(), userId));
            case "delete:button" -> deleteChild(userId, content.findButton(c.id()), () -> content.deleteButton(c.id(), userId));
            case "delete:sidebarButton" -> deleteChild(userId, content.findSidebarButton(c.id()),
                    () -> content.deleteSidebarButton(c.id(), userId));
            default -> INVALID;
        };
        return reason == null ? PushResult.ok(c) : PushResult.rejected(c, reason);
    }

    private String upsertBoard(UUID userId, UUID id, BoardDto d) {
        if (!valid(d)) {
            return INVALID;
        }
        Optional<RowState> existing = content.findBoard(id);
        if (existing.isEmpty()) {
            content.insertBoard(id, d, userId, userId); // nova prancha: dona é quem criou
            return null;
        }
        if (existing.get().deleted()) {
            return DELETED;
        }
        if (!canEdit(id, userId)) {
            return FORBIDDEN;
        }
        content.updateBoard(id, d, userId);
        return null;
    }

    private String upsertPage(UUID userId, UUID id, PageDto d) {
        if (!valid(d)) {
            return INVALID;
        }
        Optional<RowState> existing = content.findPage(id);
        if (existing.isPresent()) {
            if (existing.get().deleted()) {
                return DELETED;
            }
            if (!existing.get().boardId().equals(d.boardId())) {
                return INVALID; // página não muda de prancha
            }
        }
        String parent = checkBoardForChild(userId, d.boardId());
        if (parent != null) {
            return parent;
        }
        if (!images.linkIfImageRef(d.coverImageRef(), d.boardId(), userId)) {
            return IMAGE_FORBIDDEN;
        }
        if (existing.isPresent()) {
            content.updatePage(id, d, userId);
        } else {
            content.insertPage(id, d, userId);
        }
        return null;
    }

    private String upsertButton(UUID userId, UUID id, ButtonDto d) {
        if (!valid(d)) {
            return INVALID;
        }
        Optional<RowState> page = content.findPage(d.pageId());
        if (page.isEmpty() || page.get().deleted()) {
            return PARENT_NOT_FOUND;
        }
        UUID boardId = page.get().boardId();
        Optional<RowState> existing = content.findButton(id);
        if (existing.isPresent()) {
            if (existing.get().deleted()) {
                return DELETED;
            }
            if (!existing.get().boardId().equals(boardId)) {
                return INVALID; // botão só muda de página dentro da mesma prancha
            }
        }
        String parent = checkBoardForChild(userId, boardId);
        if (parent != null) {
            return parent;
        }
        if (!images.linkIfImageRef(d.imageRef(), boardId, userId)) {
            return IMAGE_FORBIDDEN;
        }
        if (existing.isPresent()) {
            content.updateButton(id, d, userId);
        } else {
            content.insertButton(id, boardId, d, userId);
        }
        return null;
    }

    private String upsertSidebarButton(UUID userId, UUID id, SidebarButtonDto d) {
        if (!valid(d)) {
            return INVALID;
        }
        Optional<RowState> existing = content.findSidebarButton(id);
        if (existing.isPresent()) {
            if (existing.get().deleted()) {
                return DELETED;
            }
            if (!existing.get().boardId().equals(d.boardId())) {
                return INVALID;
            }
        }
        String parent = checkBoardForChild(userId, d.boardId());
        if (parent != null) {
            return parent;
        }
        if (!images.linkIfImageRef(d.imageRef(), d.boardId(), userId)) {
            return IMAGE_FORBIDDEN;
        }
        if (existing.isPresent()) {
            content.updateSidebarButton(id, d, userId);
        } else {
            content.insertSidebarButton(id, d, userId);
        }
        return null;
    }

    /** Só o dono exclui a prancha (ela some para todos). Excluir de novo é aceito. */
    private String deleteBoard(UUID userId, UUID id) {
        Optional<RowState> board = content.findBoard(id);
        if (board.isEmpty() || board.get().deleted()) {
            return null;
        }
        if (!userId.equals(board.get().ownerId())) {
            return FORBIDDEN;
        }
        content.deleteBoard(id, userId);
        return null;
    }

    private String deleteChild(UUID userId, Optional<RowState> row, Runnable delete) {
        if (row.isEmpty() || row.get().deleted()) {
            return null; // idempotente
        }
        if (!canEdit(row.get().boardId(), userId)) {
            return FORBIDDEN;
        }
        delete.run();
        return null;
    }

    private String checkBoardForChild(UUID userId, UUID boardId) {
        Optional<RowState> board = content.findBoard(boardId);
        if (board.isEmpty()) {
            return PARENT_NOT_FOUND;
        }
        if (board.get().deleted()) {
            return DELETED;
        }
        return canEdit(boardId, userId) ? null : FORBIDDEN;
    }

    private boolean canEdit(UUID boardId, UUID userId) {
        return boardQueries.roleOf(boardId, userId).map(BoardRole::canEdit).orElse(false);
    }

    private boolean valid(Object payload) {
        return payload != null && validator.validate(payload).isEmpty();
    }

    private static int rank(PushChange c) {
        int i = ORDER.indexOf(c.op() + ":" + c.entity());
        return i < 0 ? Integer.MAX_VALUE : i;
    }

    // ── Pull ─────────────────────────────────────────────────────

    /**
     * REPEATABLE READ: as cinco consultas enxergam o mesmo snapshot. Sem isso, uma
     * escrita confirmada no meio do pull poderia aparecer numa tabela e não em
     * outra, e o cursor pularia uma versão que o tablet nunca receberia.
     */
    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public SyncChanges pull(UUID userId, long cursor, int requestedLimit) {
        int limit = Math.clamp(requestedLimit, 1, MAX_LIMIT);
        // Cada fonte é ordenada por versão; pedimos limit+1 de cada e cortamos o
        // conjunto unido nas `limit` menores versões (o resto vem no próximo pull).
        List<AccessEvent> access = content.accessEventsSince(userId, cursor, limit + 1);
        List<BoardDto> boards = content.boardsChangedSince(userId, cursor, limit + 1);
        List<PageDto> pages = content.pagesChangedSince(userId, cursor, limit + 1);
        List<ButtonDto> buttons = content.buttonsChangedSince(userId, cursor, limit + 1);
        List<SidebarButtonDto> sidebar = content.sidebarButtonsChangedSince(userId, cursor, limit + 1);

        List<Long> versions = Stream.of(
                access.stream().map(AccessEvent::version),
                boards.stream().map(BoardDto::version),
                pages.stream().map(PageDto::version),
                buttons.stream().map(ButtonDto::version),
                sidebar.stream().map(SidebarButtonDto::version))
                .flatMap(s -> s).sorted().toList();
        boolean hasMore = versions.size() > limit;
        long newCursor = versions.isEmpty() ? cursor : versions.get(Math.min(limit, versions.size()) - 1);

        Map<UUID, BoardRole> roles = content.roles(userId);
        Map<UUID, BoardDto> outBoards = new LinkedHashMap<>();
        Map<UUID, PageDto> outPages = new LinkedHashMap<>();
        Map<UUID, ButtonDto> outButtons = new LinkedHashMap<>();
        Map<UUID, SidebarButtonDto> outSidebar = new LinkedHashMap<>();
        List<UUID> revoked = new ArrayList<>();

        for (AccessEvent event : access) {
            if (event.version() > newCursor) {
                continue;
            }
            if (!event.deleted() && roles.containsKey(event.boardId())) {
                addSnapshot(event.boardId(), outBoards, outPages, outButtons, outSidebar);
            } else if (!roles.containsKey(event.boardId())) {
                revoked.add(event.boardId());
            }
        }
        boards.stream().filter(b -> b.version() <= newCursor).forEach(b -> outBoards.put(b.id(), b));
        pages.stream().filter(p -> p.version() <= newCursor).forEach(p -> outPages.put(p.id(), p));
        buttons.stream().filter(b -> b.version() <= newCursor).forEach(b -> outButtons.put(b.id(), b));
        sidebar.stream().filter(s -> s.version() <= newCursor).forEach(s -> outSidebar.put(s.id(), s));

        List<BoardDto> boardsWithRole = outBoards.values().stream()
                .map(b -> b.withRole(roles.get(b.id())))
                .toList();
        Set<UUID> revokedSet = Set.copyOf(revoked);
        return new SyncChanges(newCursor, hasMore, boardsWithRole,
                List.copyOf(outPages.values()), List.copyOf(outButtons.values()), List.copyOf(outSidebar.values()),
                revokedSet.stream().toList());
    }

    private void addSnapshot(UUID boardId, Map<UUID, BoardDto> boards, Map<UUID, PageDto> pages,
            Map<UUID, ButtonDto> buttons, Map<UUID, SidebarButtonDto> sidebar) {
        content.board(boardId).ifPresent(board -> {
            boards.put(board.id(), board);
            if (Boolean.TRUE.equals(board.deleted())) {
                return;
            }
            content.pagesOf(boardId).forEach(p -> pages.put(p.id(), p));
            content.buttonsOf(boardId).forEach(b -> buttons.put(b.id(), b));
            content.sidebarButtonsOf(boardId).forEach(s -> sidebar.put(s.id(), s));
        });
    }
}
