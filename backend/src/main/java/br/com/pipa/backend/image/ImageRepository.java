package br.com.pipa.backend.image;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
public class ImageRepository {

    public record ImageRow(UUID id, String sha256, String contentType, long sizeBytes) {
    }

    private static final RowMapper<ImageRow> MAPPER = (rs, i) -> new ImageRow(
            rs.getObject("id", UUID.class), rs.getString("sha256"), rs.getString("content_type"),
            rs.getLong("size_bytes"));

    private final JdbcClient jdbc;

    public ImageRepository(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    public Optional<ImageRow> find(UUID id) {
        return jdbc.sql("select id, sha256, content_type, size_bytes from images where id = :id")
                .param("id", id).query(MAPPER).optional();
    }

    public Optional<ImageRow> findBySha(String sha256) {
        return jdbc.sql("select id, sha256, content_type, size_bytes from images where sha256 = :sha")
                .param("sha", sha256).query(MAPPER).optional();
    }

    public ImageRow insert(String sha256, String contentType, long size, UUID userId) {
        UUID id = UUID.randomUUID();
        jdbc.sql("""
                insert into images (id, sha256, content_type, size_bytes, created_by, created_at)
                values (:id, :sha, :type, :size, :user, now())
                on conflict (sha256) do nothing
                """)
                .param("id", id).param("sha", sha256).param("type", contentType).param("size", size)
                .param("user", userId).update();
        return findBySha(sha256).orElseThrow();
    }

    public void addUploader(UUID imageId, UUID userId) {
        jdbc.sql("""
                insert into image_uploads (image_id, user_id, created_at) values (:image, :user, :now)
                on conflict do nothing
                """)
                .param("image", imageId).param("user", userId).param("now", Timestamp.from(Instant.now()))
                .update();
    }

    /** A conta enviou a imagem ou tem acesso a alguma prancha que a usa. */
    public boolean canAccess(UUID imageId, UUID userId) {
        return jdbc.sql("""
                select exists (select 1 from image_uploads where image_id = :image and user_id = :user)
                    or exists (select 1 from board_images bi
                                 join boards b on b.id = bi.board_id and b.deleted_at is null
                                where bi.image_id = :image
                                  and (b.owner_id = :user or exists (
                                       select 1 from board_members m
                                        where m.board_id = b.id and m.user_id = :user and m.deleted_at is null)))
                """)
                .param("image", imageId).param("user", userId).query(Boolean.class).single();
    }

    public void link(UUID boardId, UUID imageId) {
        jdbc.sql("insert into board_images (board_id, image_id) values (:board, :image) on conflict do nothing")
                .param("board", boardId).param("image", imageId).update();
    }

    public void copyLinks(UUID fromBoardId, UUID toBoardId) {
        jdbc.sql("""
                insert into board_images (board_id, image_id)
                select :to, image_id from board_images where board_id = :from
                on conflict do nothing
                """)
                .param("from", fromBoardId).param("to", toBoardId).update();
    }
}
