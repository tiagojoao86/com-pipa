package br.com.pipa.backend.auth;

import java.time.Instant;
import java.util.ArrayDeque;
import java.util.Deque;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import org.springframework.stereotype.Service;

import br.com.pipa.backend.config.PipaProperties;

/**
 * Limita tentativas de login erradas por e-mail + IP (em memória; suficiente
 * para uma instância). A chave inclui o IP para que um atacante não consiga
 * bloquear o login legítimo de alguém só errando a senha dessa conta.
 */
@Service
public class LoginAttemptService {

    private final Map<String, Deque<Instant>> failures = new ConcurrentHashMap<>();
    private final PipaProperties.Login config;

    public LoginAttemptService(PipaProperties props) {
        this.config = props.login();
    }

    public boolean isBlocked(String email, String ip) {
        Deque<Instant> attempts = failures.get(key(email, ip));
        if (attempts == null) {
            return false;
        }
        synchronized (attempts) {
            prune(attempts);
            return attempts.size() >= config.maxAttempts();
        }
    }

    public void recordFailure(String email, String ip) {
        Deque<Instant> attempts = failures.computeIfAbsent(key(email, ip), k -> new ArrayDeque<>());
        synchronized (attempts) {
            prune(attempts);
            attempts.addLast(Instant.now());
        }
    }

    public void reset(String email, String ip) {
        failures.remove(key(email, ip));
    }

    private void prune(Deque<Instant> attempts) {
        Instant limit = Instant.now().minus(config.window());
        while (!attempts.isEmpty() && attempts.peekFirst().isBefore(limit)) {
            attempts.removeFirst();
        }
    }

    private static String key(String email, String ip) {
        return email + "|" + ip;
    }
}
