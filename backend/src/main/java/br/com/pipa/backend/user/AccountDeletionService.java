package br.com.pipa.backend.user;

import java.util.List;
import java.util.UUID;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import br.com.pipa.backend.common.ApiException;
import br.com.pipa.backend.common.SyncLock;
import br.com.pipa.backend.image.FileStorage;

/**
 * Exclusão da conta (LGPD): apaga de verdade os dados pessoais e o conteúdo.
 *
 * <ul>
 * <li>Pranchas da conta: excluídas para todos. Fica só a marca de exclusão (id,
 * versão, sem nome nem conteúdo) para que os tablets de quem tinha acesso também
 * as apaguem no próximo sync.</li>
 * <li>Acesso a pranchas de outras pessoas, tags, sessões e tokens: apagados.</li>
 * <li>Imagens enviadas pela conta: apagadas, menos as que continuam em uso numa
 * prancha de outra pessoa (ex.: uma cópia feita por um membro).</li>
 * <li>Cadastro: anonimizado (o registro fica porque as marcas de exclusão
 * apontam para ele). O e-mail fica livre para uma conta nova.</li>
 * </ul>
 */
@Service
public class AccountDeletionService {

    private static final Logger log = LoggerFactory.getLogger(AccountDeletionService.class);

    private final JdbcClient jdbc;
    private final UserRepository users;
    private final PasswordEncoder passwordEncoder;
    private final SyncLock syncLock;
    private final FileStorage storage;

    public AccountDeletionService(JdbcClient jdbc, UserRepository users, PasswordEncoder passwordEncoder,
            SyncLock syncLock, FileStorage storage) {
        this.jdbc = jdbc;
        this.users = users;
        this.passwordEncoder = passwordEncoder;
        this.syncLock = syncLock;
        this.storage = storage;
    }

    @Transactional
    public void delete(UUID userId, String password) {
        User user = users.findActiveById(userId)
                .orElseThrow(() -> ApiException.notFound("Conta não encontrada."));
        if (password == null || !passwordEncoder.matches(password, user.getPasswordHash())) {
            throw ApiException.badRequest("Senha incorreta.");
        }
        syncLock.acquire();

        // Imagens que podem ficar sem uso: as enviadas pela conta e as das pranchas dela
        List<UUID> candidateImages = jdbc.sql("""
                select image_id from image_uploads where user_id = :u
                union
                select bi.image_id from board_images bi join boards b on b.id = bi.board_id where b.owner_id = :u
                """).param("u", userId).query(UUID.class).list();

        // Pranchas da conta: marca de exclusão (vai para os tablets dos membros) sem nome
        jdbc.sql("""
                update boards set deleted_at = coalesce(deleted_at, now()), updated_at = now(), updated_by = null,
                       title = '', version = nextval('sync_version_seq')
                 where owner_id = :u
                """).param("u", userId).update();
        String owned = "(select id from boards where owner_id = :u)";
        jdbc.sql("delete from sidebar_buttons where board_id in " + owned).param("u", userId).update();
        jdbc.sql("delete from buttons where board_id in " + owned).param("u", userId).update();
        jdbc.sql("delete from pages where board_id in " + owned).param("u", userId).update();
        jdbc.sql("delete from board_images where board_id in " + owned).param("u", userId).update();
        jdbc.sql("delete from board_tags where board_id in " + owned).param("u", userId).update();
        // Convites pendentes guardam o e-mail de outra pessoa; membros com conta ficam
        // para receber a marca de exclusão
        jdbc.sql("delete from board_members where user_id is null and board_id in " + owned)
                .param("u", userId).update();

        // Dados da conta
        jdbc.sql("delete from board_members where user_id = :u").param("u", userId).update();
        jdbc.sql("delete from board_tags where user_id = :u").param("u", userId).update();
        jdbc.sql("delete from image_uploads where user_id = :u").param("u", userId).update();
        jdbc.sql("delete from refresh_tokens where user_id = :u").param("u", userId).update();
        jdbc.sql("delete from password_resets where user_id = :u").param("u", userId).update();
        jdbc.sql("delete from spring_session where principal_name = :name")
                .param("name", userId.toString()).update();

        // Imagens sem mais ninguém: nem quem enviou, nem prancha ativa usando
        List<String> orphanFiles = candidateImages.isEmpty() ? List.of() : jdbc.sql("""
                delete from images i
                 where i.id in (:ids)
                   and not exists (select 1 from image_uploads u where u.image_id = i.id)
                   and not exists (select 1 from board_images bi join boards b on b.id = bi.board_id
                                    where bi.image_id = i.id and b.deleted_at is null)
                returning i.sha256
                """).param("ids", candidateImages).query(String.class).list();

        jdbc.sql("""
                update users set email = 'excluida-' || id || '@invalid', password_hash = '!',
                       name = null, nickname = null, email_verified_at = null,
                       deleted_at = now(), updated_at = now()
                 where id = :u
                """).param("u", userId).update();

        // Arquivos só depois do commit (se algo falhar antes, nada some do disco)
        if (!orphanFiles.isEmpty()) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    orphanFiles.forEach(storage::delete);
                }
            });
        }
        log.info("Conta {} excluída ({} imagens removidas)", userId, orphanFiles.size());
    }
}
