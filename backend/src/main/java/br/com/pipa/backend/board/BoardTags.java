package br.com.pipa.backend.board;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

/** Tags pessoais das pranchas (uma lista por conta e prancha). */
@Repository
public class BoardTags {

    private final JdbcClient jdbc;

    public BoardTags(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    /** Tags da conta, por prancha, em ordem alfabética. */
    public Map<UUID, List<String>> byBoard(UUID userId) {
        Map<UUID, List<String>> tags = new HashMap<>();
        jdbc.sql("select board_id, tag from board_tags where user_id = :userId order by lower(tag)")
                .param("userId", userId)
                .query((rs, i) -> tags.computeIfAbsent(rs.getObject("board_id", UUID.class), k -> new ArrayList<>())
                        .add(rs.getString("tag")))
                .list();
        return tags;
    }

    /** Substitui as tags da conta nesta prancha. */
    public void replace(UUID userId, UUID boardId, List<String> tags) {
        jdbc.sql("delete from board_tags where user_id = :userId and board_id = :boardId")
                .param("userId", userId).param("boardId", boardId).update();
        for (String tag : tags) {
            jdbc.sql("insert into board_tags (user_id, board_id, tag) values (:userId, :boardId, :tag)")
                    .param("userId", userId).param("boardId", boardId).param("tag", tag).update();
        }
    }

    /** Cópia de prancha herda as tags de quem duplicou. */
    public void copy(UUID userId, UUID fromBoardId, UUID toBoardId) {
        jdbc.sql("""
                insert into board_tags (user_id, board_id, tag)
                select user_id, :to, tag from board_tags where user_id = :userId and board_id = :from
                """)
                .param("userId", userId).param("from", fromBoardId).param("to", toBoardId).update();
    }
}
