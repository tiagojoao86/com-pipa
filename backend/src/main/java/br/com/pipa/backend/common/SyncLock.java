package br.com.pipa.backend.common;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;

/**
 * Serializa as escritas que geram versão (sync_version_seq).
 *
 * <p>Sem isso, a transação A poderia pegar a versão 104, a B pegar a 105 e
 * confirmar antes da A; um tablet que lesse nesse intervalo avançaria o cursor
 * para 105 e nunca receberia a 104. Com o lock, as versões ficam visíveis na
 * mesma ordem em que são geradas. Deve ser chamado dentro de uma transação
 * (o lock é liberado no commit/rollback).
 */
@Component
public class SyncLock {

    /** "PIPASYNC" em ASCII. */
    private static final long LOCK_KEY = 0x5049504153594E43L;

    private final JdbcClient jdbc;

    public SyncLock(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    public void acquire() {
        jdbc.sql("select pg_advisory_xact_lock(:key)").param("key", LOCK_KEY).query((rs, i) -> 1).list();
    }
}
