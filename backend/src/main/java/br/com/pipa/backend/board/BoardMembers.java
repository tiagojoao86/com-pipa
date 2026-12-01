package br.com.pipa.backend.board;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

/**
 * Compartilhamentos (tabela board_members). Toda mudança gera nova versão do
 * sync e remover é exclusão lógica, para que o tablet da pessoa saiba que
 * ganhou ou perdeu acesso. Chamar com {@code SyncLock} adquirido.
 */
@Repository
public class BoardMembers {

    /** {@code userId} nulo = convite para e-mail que ainda não tem conta. */
    public record Member(UUID id, UUID boardId, String email, UUID userId, BoardRole role, Instant createdAt,
            Instant deletedAt) {

        public boolean isDeleted() {
            return deletedAt != null;
        }
    }

    private static final String COLUMNS = "id, board_id, email, user_id, role, created_at, deleted_at";

    private static final RowMapper<Member> MAPPER = (rs, i) -> new Member(
            rs.getObject("id", UUID.class),
            rs.getObject("board_id", UUID.class),
            rs.getString("email"),
            rs.getObject("user_id", UUID.class),
            BoardRole.valueOf(rs.getString("role")),
            rs.getTimestamp("created_at").toInstant(),
            rs.getTimestamp("deleted_at") == null ? null : rs.getTimestamp("deleted_at").toInstant());

    private final JdbcClient jdbc;

    public BoardMembers(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    public List<Member> listActive(UUID boardId) {
        return jdbc.sql("select " + COLUMNS + " from board_members where board_id = :b and deleted_at is null order by created_at")
                .param("b", boardId).query(MAPPER).list();
    }

    /** Inclui removidos — usado para reativar em vez de criar de novo. */
    public Optional<Member> findByEmail(UUID boardId, String email) {
        return jdbc.sql("select " + COLUMNS + " from board_members where board_id = :b and lower(email) = lower(:e)")
                .param("b", boardId).param("e", email).query(MAPPER).optional();
    }

    public Optional<Member> findActive(UUID id, UUID boardId) {
        return jdbc.sql("select " + COLUMNS + " from board_members where id = :id and board_id = :b and deleted_at is null")
                .param("id", id).param("b", boardId).query(MAPPER).optional();
    }

    public Optional<Member> findActiveByUser(UUID boardId, UUID userId) {
        return jdbc.sql("select " + COLUMNS + " from board_members where board_id = :b and user_id = :u and deleted_at is null")
                .param("b", boardId).param("u", userId).query(MAPPER).optional();
    }

    public Member insert(UUID boardId, String email, UUID userId, BoardRole role, UUID invitedBy) {
        requireMemberRole(role);
        UUID id = UUID.randomUUID();
        Timestamp now = Timestamp.from(Instant.now());
        jdbc.sql("""
                insert into board_members (id, board_id, email, user_id, role, invited_by, created_at, updated_at)
                values (:id, :b, :email, :u, :role, :by, :now, :now)
                """)
                .param("id", id).param("b", boardId).param("email", email).param("u", userId)
                .param("role", role.name()).param("by", invitedBy).param("now", now)
                .update();
        return findActive(id, boardId).orElseThrow();
    }

    /** Reativa um compartilhamento removido antes (mesmo e-mail na mesma prancha). */
    public Member revive(UUID id, UUID boardId, UUID userId, BoardRole role, UUID invitedBy) {
        requireMemberRole(role);
        Timestamp now = Timestamp.from(Instant.now());
        jdbc.sql("""
                update board_members
                   set deleted_at = null, user_id = :u, role = :role, invited_by = :by,
                       created_at = :now, updated_at = :now, version = nextval('sync_version_seq')
                 where id = :id
                """)
                .param("id", id).param("u", userId).param("role", role.name()).param("by", invitedBy)
                .param("now", now).update();
        return findActive(id, boardId).orElseThrow();
    }

    public void updateRole(UUID id, BoardRole role) {
        requireMemberRole(role);
        jdbc.sql("""
                update board_members set role = :role, updated_at = now(), version = nextval('sync_version_seq')
                 where id = :id
                """)
                .param("id", id).param("role", role.name()).update();
    }

    public void softDelete(UUID id) {
        jdbc.sql("""
                update board_members set deleted_at = now(), updated_at = now(), version = nextval('sync_version_seq')
                 where id = :id and deleted_at is null
                """)
                .param("id", id).update();
    }

    /** Liga os convites feitos para este e-mail à conta recém-criada. */
    public int linkPendingInvites(String email, UUID userId) {
        return jdbc.sql("""
                update board_members set user_id = :u, updated_at = now(), version = nextval('sync_version_seq')
                 where lower(email) = lower(:e) and user_id is null and deleted_at is null
                """)
                .param("u", userId).param("e", email).update();
    }

    private static void requireMemberRole(BoardRole role) {
        if (role == BoardRole.OWNER) {
            throw new IllegalArgumentException("O dono não é um membro");
        }
    }
}
