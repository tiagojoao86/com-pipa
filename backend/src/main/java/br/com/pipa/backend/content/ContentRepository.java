package br.com.pipa.backend.content;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

import br.com.pipa.backend.board.BoardRole;
import br.com.pipa.backend.content.dto.BoardDto;
import br.com.pipa.backend.content.dto.ButtonDto;
import br.com.pipa.backend.content.dto.PageDto;
import br.com.pipa.backend.content.dto.SidebarButtonDto;

/**
 * SQL das pranchas, páginas e botões. Toda escrita gera nova versão do sync
 * (sync_version_seq) e exclusão é lógica (deleted_at). Escritas devem ser
 * feitas com {@code SyncLock} adquirido. Não faz checagem de permissão — isso é
 * responsabilidade de quem chama.
 */
@Repository
public class ContentRepository {

    /** Pranchas que a conta acessa (dona ou membro ativo), inclusive excluídas. */
    private static final String ACCESSIBLE = """
            (select b.id from boards b where b.owner_id = :userId
             union
             select m.board_id from board_members m where m.user_id = :userId and m.deleted_at is null)
            """;

    private static final String NEXT_VERSION = "nextval('sync_version_seq')";

    /** Estado mínimo de um registro para checar permissão e consistência. */
    public record RowState(UUID id, UUID boardId, UUID pageId, UUID ownerId, boolean deleted) {
    }

    /** Ganho, mudança ou perda de acesso a uma prancha compartilhada. */
    public record AccessEvent(UUID boardId, BoardRole role, long version, boolean deleted) {
    }

    private final JdbcClient jdbc;

    public ContentRepository(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    // ── Estado (inclui excluídos) ─────────────────────────────────

    public Optional<RowState> findBoard(UUID id) {
        return jdbc.sql("select id, owner_id, deleted_at from boards where id = :id").param("id", id)
                .query((rs, i) -> new RowState(id, id, null, uuid(rs, "owner_id"), rs.getTimestamp("deleted_at") != null))
                .optional();
    }

    public Optional<RowState> findPage(UUID id) {
        return jdbc.sql("select board_id, deleted_at from pages where id = :id").param("id", id)
                .query((rs, i) -> new RowState(id, uuid(rs, "board_id"), id, null, rs.getTimestamp("deleted_at") != null))
                .optional();
    }

    public Optional<RowState> findButton(UUID id) {
        return jdbc.sql("select board_id, page_id, deleted_at from buttons where id = :id").param("id", id)
                .query((rs, i) -> new RowState(id, uuid(rs, "board_id"), uuid(rs, "page_id"), null,
                        rs.getTimestamp("deleted_at") != null))
                .optional();
    }

    public Optional<RowState> findSidebarButton(UUID id) {
        return jdbc.sql("select board_id, deleted_at from sidebar_buttons where id = :id").param("id", id)
                .query((rs, i) -> new RowState(id, uuid(rs, "board_id"), null, null, rs.getTimestamp("deleted_at") != null))
                .optional();
    }

    // ── Pranchas ─────────────────────────────────────────────────

    public void insertBoard(UUID id, BoardDto d, UUID ownerId, UUID by) {
        jdbc.sql("""
                insert into boards (id, owner_id, title, default_layout_rows, default_layout_cols,
                                    show_activity_bar, show_sidebar, sidebar_rows, use_tu, conjugation_long_press,
                                    created_at, updated_at, updated_by)
                values (:id, :owner, :title, :rows, :cols, :activity, :sidebar, :sidebarRows,
                        coalesce(:useTu, false), coalesce(:longPress, false), :created, now(), :by)
                """)
                .param("id", id).param("owner", ownerId).param("title", d.title())
                .param("rows", d.defaultLayoutRows()).param("cols", d.defaultLayoutCols())
                .param("activity", d.showActivityBar()).param("sidebar", d.showSidebar())
                .param("sidebarRows", d.sidebarRows()).param("useTu", d.useTu())
                .param("longPress", d.conjugationLongPress()).param("created", createdAt(d.createdAt()))
                .param("by", by)
                .update();
    }

    public void updateBoard(UUID id, BoardDto d, UUID by) {
        jdbc.sql("""
                update boards set title = :title, default_layout_rows = :rows, default_layout_cols = :cols,
                       show_activity_bar = :activity, show_sidebar = :sidebar, sidebar_rows = :sidebarRows,
                       use_tu = coalesce(:useTu, use_tu),
                       conjugation_long_press = coalesce(:longPress, conjugation_long_press),
                       updated_at = now(), updated_by = :by, version = %s
                 where id = :id
                """.formatted(NEXT_VERSION))
                .param("id", id).param("title", d.title())
                .param("rows", d.defaultLayoutRows()).param("cols", d.defaultLayoutCols())
                .param("activity", d.showActivityBar()).param("sidebar", d.showSidebar())
                .param("sidebarRows", d.sidebarRows()).param("useTu", d.useTu())
                .param("longPress", d.conjugationLongPress()).param("by", by)
                .update();
    }

    public void deleteBoard(UUID id, UUID by) {
        softDelete("boards", id, by);
    }

    // ── Páginas ──────────────────────────────────────────────────

    public void insertPage(UUID id, PageDto d, UUID by) {
        jdbc.sql("""
                insert into pages (id, board_id, title, sort_order, bg_color, cover_image_ref, layout_rows, layout_cols,
                                   created_at, updated_at, updated_by)
                values (:id, :board, :title, :sort, :bg, :cover, :rows, :cols, :created, now(), :by)
                """)
                .param("id", id).param("board", d.boardId()).param("title", d.title())
                .param("sort", d.sortOrder()).param("bg", d.bgColor()).param("cover", d.coverImageRef())
                .param("rows", d.layoutRows()).param("cols", d.layoutCols())
                .param("created", createdAt(d.createdAt())).param("by", by)
                .update();
    }

    public void updatePage(UUID id, PageDto d, UUID by) {
        jdbc.sql("""
                update pages set title = :title, sort_order = :sort, bg_color = :bg, cover_image_ref = :cover,
                       layout_rows = :rows, layout_cols = :cols, updated_at = now(), updated_by = :by, version = %s
                 where id = :id
                """.formatted(NEXT_VERSION))
                .param("id", id).param("title", d.title()).param("sort", d.sortOrder()).param("bg", d.bgColor())
                .param("cover", d.coverImageRef()).param("rows", d.layoutRows()).param("cols", d.layoutCols())
                .param("by", by)
                .update();
    }

    /** Exclui a página e os botões dela (outros aparelhos recebem os dois tombstones). */
    public void deletePage(UUID id, UUID by) {
        jdbc.sql("""
                update buttons set deleted_at = now(), updated_at = now(), updated_by = :by, version = %s
                 where page_id = :id and deleted_at is null
                """.formatted(NEXT_VERSION))
                .param("id", id).param("by", by).update();
        softDelete("pages", id, by);
    }

    // ── Botões ───────────────────────────────────────────────────

    public void insertButton(UUID id, UUID boardId, ButtonDto d, UUID by) {
        jdbc.sql("""
                insert into buttons (id, board_id, page_id, sub_page_index, grid_row, grid_col, text_display, text_tts,
                                     image_ref, bg_color, border_color, action_vocalize, action_navigate_to_page_id,
                                     conjugate_verb, created_at, updated_at, updated_by)
                values (:id, :board, :page, :sub, :row, :col, :text, :tts, :image, :bg, :border, :vocalize, :nav,
                        coalesce(:conjugate, false), :created, now(), :by)
                """)
                .param("id", id).param("board", boardId).param("page", d.pageId())
                .param("sub", d.subPageIndex()).param("row", d.gridRow()).param("col", d.gridCol())
                .param("text", d.textDisplay()).param("tts", d.textTts()).param("image", d.imageRef())
                .param("bg", d.bgColor()).param("border", d.borderColor()).param("vocalize", d.actionVocalize())
                .param("nav", d.actionNavigateToPageId()).param("conjugate", d.conjugateVerb())
                .param("created", createdAt(d.createdAt())).param("by", by)
                .update();
    }

    public void updateButton(UUID id, ButtonDto d, UUID by) {
        jdbc.sql("""
                update buttons set page_id = :page, sub_page_index = :sub, grid_row = :row, grid_col = :col,
                       text_display = :text, text_tts = :tts, image_ref = :image, bg_color = :bg,
                       border_color = :border, action_vocalize = :vocalize, action_navigate_to_page_id = :nav,
                       conjugate_verb = coalesce(:conjugate, conjugate_verb),
                       updated_at = now(), updated_by = :by, version = %s
                 where id = :id
                """.formatted(NEXT_VERSION))
                .param("id", id).param("page", d.pageId())
                .param("sub", d.subPageIndex()).param("row", d.gridRow()).param("col", d.gridCol())
                .param("text", d.textDisplay()).param("tts", d.textTts()).param("image", d.imageRef())
                .param("bg", d.bgColor()).param("border", d.borderColor()).param("vocalize", d.actionVocalize())
                .param("nav", d.actionNavigateToPageId()).param("conjugate", d.conjugateVerb())
                .param("by", by)
                .update();
    }

    public void deleteButton(UUID id, UUID by) {
        softDelete("buttons", id, by);
    }

    // ── Barra lateral ────────────────────────────────────────────

    public void insertSidebarButton(UUID id, SidebarButtonDto d, UUID by) {
        jdbc.sql("""
                insert into sidebar_buttons (id, board_id, sort_order, text_display, text_tts, image_ref, bg_color,
                                             border_color, action_vocalize, action_navigate_to_page_id,
                                             created_at, updated_at, updated_by)
                values (:id, :board, :sort, :text, :tts, :image, :bg, :border, :vocalize, :nav, :created, now(), :by)
                """)
                .param("id", id).param("board", d.boardId()).param("sort", d.sortOrder())
                .param("text", d.textDisplay()).param("tts", d.textTts()).param("image", d.imageRef())
                .param("bg", d.bgColor()).param("border", d.borderColor()).param("vocalize", d.actionVocalize())
                .param("nav", d.actionNavigateToPageId()).param("created", createdAt(d.createdAt()))
                .param("by", by)
                .update();
    }

    public void updateSidebarButton(UUID id, SidebarButtonDto d, UUID by) {
        jdbc.sql("""
                update sidebar_buttons set sort_order = :sort, text_display = :text, text_tts = :tts,
                       image_ref = :image, bg_color = :bg, border_color = :border, action_vocalize = :vocalize,
                       action_navigate_to_page_id = :nav, updated_at = now(), updated_by = :by, version = %s
                 where id = :id
                """.formatted(NEXT_VERSION))
                .param("id", id).param("sort", d.sortOrder())
                .param("text", d.textDisplay()).param("tts", d.textTts()).param("image", d.imageRef())
                .param("bg", d.bgColor()).param("border", d.borderColor()).param("vocalize", d.actionVocalize())
                .param("nav", d.actionNavigateToPageId()).param("by", by)
                .update();
    }

    public void deleteSidebarButton(UUID id, UUID by) {
        softDelete("sidebar_buttons", id, by);
    }

    // ── Leitura para o sync ──────────────────────────────────────

    /** Papel da conta em cada prancha acessível (inclusive pranchas excluídas). */
    public Map<UUID, BoardRole> roles(UUID userId) {
        Map<UUID, BoardRole> roles = new HashMap<>();
        jdbc.sql("""
                select id as board_id, 'OWNER' as role from boards where owner_id = :userId
                union all
                select board_id, role from board_members where user_id = :userId and deleted_at is null
                """)
                .param("userId", userId)
                .query((rs, i) -> roles.put(uuid(rs, "board_id"), BoardRole.valueOf(rs.getString("role"))))
                .list();
        return roles;
    }

    public List<AccessEvent> accessEventsSince(UUID userId, long cursor, int limit) {
        return jdbc.sql("""
                select board_id, role, version, deleted_at from board_members
                 where user_id = :userId and version > :cursor
                 order by version limit :limit
                """)
                .param("userId", userId).param("cursor", cursor).param("limit", limit)
                .query((rs, i) -> new AccessEvent(uuid(rs, "board_id"), BoardRole.valueOf(rs.getString("role")),
                        rs.getLong("version"), rs.getTimestamp("deleted_at") != null))
                .list();
    }

    public List<BoardDto> boardsChangedSince(UUID userId, long cursor, int limit) {
        return jdbc.sql("select * from boards where id in " + ACCESSIBLE
                + " and version > :cursor order by version limit :limit")
                .param("userId", userId).param("cursor", cursor).param("limit", limit)
                .query(BOARD).list();
    }

    public List<PageDto> pagesChangedSince(UUID userId, long cursor, int limit) {
        return jdbc.sql("select * from pages where board_id in " + ACCESSIBLE
                + " and version > :cursor order by version limit :limit")
                .param("userId", userId).param("cursor", cursor).param("limit", limit)
                .query(PAGE).list();
    }

    public List<ButtonDto> buttonsChangedSince(UUID userId, long cursor, int limit) {
        return jdbc.sql("select * from buttons where board_id in " + ACCESSIBLE
                + " and version > :cursor order by version limit :limit")
                .param("userId", userId).param("cursor", cursor).param("limit", limit)
                .query(BUTTON).list();
    }

    public List<SidebarButtonDto> sidebarButtonsChangedSince(UUID userId, long cursor, int limit) {
        return jdbc.sql("select * from sidebar_buttons where board_id in " + ACCESSIBLE
                + " and version > :cursor order by version limit :limit")
                .param("userId", userId).param("cursor", cursor).param("limit", limit)
                .query(SIDEBAR).list();
    }

    // ── Prancha completa (sem excluídos) ─────────────────────────

    /** Inclui prancha excluída (para enviar o tombstone). */
    public Optional<BoardDto> board(UUID boardId) {
        return jdbc.sql("select * from boards where id = :id").param("id", boardId).query(BOARD).optional();
    }

    public List<PageDto> pagesOf(UUID boardId) {
        return jdbc.sql("select * from pages where board_id = :b and deleted_at is null order by sort_order, created_at")
                .param("b", boardId).query(PAGE).list();
    }

    public List<ButtonDto> buttonsOf(UUID boardId) {
        return jdbc.sql("""
                select bt.* from buttons bt
                  join pages p on p.id = bt.page_id and p.deleted_at is null
                 where bt.board_id = :b and bt.deleted_at is null
                 order by bt.page_id, bt.sub_page_index, bt.grid_row, bt.grid_col
                """)
                .param("b", boardId).query(BUTTON).list();
    }

    public List<SidebarButtonDto> sidebarButtonsOf(UUID boardId) {
        return jdbc.sql("select * from sidebar_buttons where board_id = :b and deleted_at is null order by sort_order")
                .param("b", boardId).query(SIDEBAR).list();
    }

    // ── Helpers ──────────────────────────────────────────────────

    private void softDelete(String table, UUID id, UUID by) {
        jdbc.sql("""
                update %s set deleted_at = now(), updated_at = now(), updated_by = :by, version = %s
                 where id = :id and deleted_at is null
                """.formatted(table, NEXT_VERSION))
                .param("id", id).param("by", by).update();
    }

    private static Timestamp createdAt(Instant value) {
        return Timestamp.from(value != null ? value : Instant.now());
    }

    private static UUID uuid(ResultSet rs, String column) throws SQLException {
        return rs.getObject(column, UUID.class);
    }

    private static Instant instant(ResultSet rs, String column) throws SQLException {
        Timestamp ts = rs.getTimestamp(column);
        return ts == null ? null : ts.toInstant();
    }

    private static Integer integer(ResultSet rs, String column) throws SQLException {
        int value = rs.getInt(column);
        return rs.wasNull() ? null : value;
    }

    private static Long longOrNull(ResultSet rs, String column) throws SQLException {
        long value = rs.getLong(column);
        return rs.wasNull() ? null : value;
    }

    private static final RowMapper<BoardDto> BOARD = (rs, i) -> new BoardDto(
            uuid(rs, "id"), rs.getString("title"),
            rs.getInt("default_layout_rows"), rs.getInt("default_layout_cols"),
            rs.getBoolean("show_activity_bar"), rs.getBoolean("show_sidebar"), rs.getInt("sidebar_rows"),
            rs.getBoolean("use_tu"), rs.getBoolean("conjugation_long_press"),
            instant(rs, "created_at"), instant(rs, "updated_at"), rs.getLong("version"),
            rs.getTimestamp("deleted_at") != null, null);

    private static final RowMapper<PageDto> PAGE = (rs, i) -> new PageDto(
            uuid(rs, "id"), uuid(rs, "board_id"), rs.getString("title"), rs.getInt("sort_order"),
            rs.getLong("bg_color"), rs.getString("cover_image_ref"),
            integer(rs, "layout_rows"), integer(rs, "layout_cols"),
            instant(rs, "created_at"), instant(rs, "updated_at"), rs.getLong("version"),
            rs.getTimestamp("deleted_at") != null);

    private static final RowMapper<ButtonDto> BUTTON = (rs, i) -> new ButtonDto(
            uuid(rs, "id"), uuid(rs, "board_id"), uuid(rs, "page_id"),
            rs.getInt("sub_page_index"), rs.getInt("grid_row"), rs.getInt("grid_col"),
            rs.getString("text_display"), rs.getString("text_tts"), rs.getString("image_ref"),
            longOrNull(rs, "bg_color"), longOrNull(rs, "border_color"), rs.getBoolean("action_vocalize"),
            uuid(rs, "action_navigate_to_page_id"), rs.getBoolean("conjugate_verb"),
            instant(rs, "created_at"), instant(rs, "updated_at"), rs.getLong("version"),
            rs.getTimestamp("deleted_at") != null);

    private static final RowMapper<SidebarButtonDto> SIDEBAR = (rs, i) -> new SidebarButtonDto(
            uuid(rs, "id"), uuid(rs, "board_id"), rs.getInt("sort_order"),
            rs.getString("text_display"), rs.getString("text_tts"), rs.getString("image_ref"),
            longOrNull(rs, "bg_color"), longOrNull(rs, "border_color"), rs.getBoolean("action_vocalize"),
            uuid(rs, "action_navigate_to_page_id"),
            instant(rs, "created_at"), instant(rs, "updated_at"), rs.getLong("version"),
            rs.getTimestamp("deleted_at") != null);
}
