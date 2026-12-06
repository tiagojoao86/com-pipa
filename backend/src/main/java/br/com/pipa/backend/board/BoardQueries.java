package br.com.pipa.backend.board;

import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

import br.com.pipa.backend.board.dto.BoardSummary;

/** Consultas de leitura sobre pranchas, já filtradas pelo acesso da conta. */
@Repository
public class BoardQueries {

    private final JdbcClient jdbc;
    private final BoardTags tags;

    public BoardQueries(JdbcClient jdbc, BoardTags tags) {
        this.jdbc = jdbc;
        this.tags = tags;
    }

    /** Pranchas da conta + compartilhadas com ela, das mais recentes para as mais antigas. */
    public List<BoardSummary> listAccessible(UUID userId) {
        Map<UUID, List<String>> tagsByBoard = tags.byBoard(userId);
        return jdbc.sql("""
                select b.id, b.title, b.created_at, b.updated_at, 'OWNER' as role,
                       exists (select 1 from board_members m where m.board_id = b.id and m.deleted_at is null) as shared,
                       u.name as owner_name, u.email as owner_email
                  from boards b
                  join users u on u.id = b.owner_id
                 where b.owner_id = :userId and b.deleted_at is null
                union all
                select b.id, b.title, b.created_at, b.updated_at, m.role,
                       true as shared,
                       u.name as owner_name, u.email as owner_email
                  from board_members m
                  join boards b on b.id = m.board_id
                  join users u on u.id = b.owner_id
                 where m.user_id = :userId and m.deleted_at is null and b.deleted_at is null
                 order by updated_at desc
                """)
                .param("userId", userId)
                .query((rs, i) -> new BoardSummary(
                        rs.getObject("id", UUID.class),
                        rs.getString("title"),
                        rs.getTimestamp("created_at").toInstant(),
                        rs.getTimestamp("updated_at").toInstant(),
                        BoardRole.valueOf(rs.getString("role")),
                        rs.getBoolean("shared"),
                        rs.getString("owner_name"),
                        rs.getString("owner_email"),
                        tagsByBoard.getOrDefault(rs.getObject("id", UUID.class), List.of())))
                .list();
    }

    /** Papel da conta na prancha; vazio se a prancha não existe ou a conta não tem acesso. */
    public Optional<BoardRole> roleOf(UUID boardId, UUID userId) {
        return jdbc.sql("""
                select case when b.owner_id = :userId then 'OWNER' else m.role end as role
                  from boards b
                  left join board_members m on m.board_id = b.id and m.user_id = :userId and m.deleted_at is null
                 where b.id = :boardId and b.deleted_at is null
                   and (b.owner_id = :userId or m.user_id is not null)
                """)
                .param("boardId", boardId)
                .param("userId", userId)
                .query((rs, i) -> BoardRole.valueOf(rs.getString("role")))
                .optional();
    }

    public Optional<String> ownerEmail(UUID boardId) {
        return jdbc.sql("select u.email from boards b join users u on u.id = b.owner_id where b.id = :boardId")
                .param("boardId", boardId)
                .query(String.class)
                .optional();
    }
}
