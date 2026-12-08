package br.com.pipa.backend.common;

import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.core.env.Environment;
import org.springframework.core.env.Profiles;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import br.com.pipa.backend.config.PipaProperties;
import jakarta.annotation.PreDestroy;

/**
 * Envio de e-mail por SMTP (qualquer provedor; configuração em application.yml).
 *
 * <p>O envio é em segundo plano e só depois do commit: a resposta da API não
 * depende do provedor e leva o mesmo tempo existindo ou não a conta (não revela
 * quem tem cadastro). Sem SMTP configurado nada é enviado; no perfil dev o
 * e-mail vai para o log, para testar localmente.
 */
@Service
public class MailService {

    private static final Logger log = LoggerFactory.getLogger(MailService.class);

    private final ObjectProvider<JavaMailSender> sender;
    private final String from;
    private final boolean dev;
    private final ExecutorService executor = Executors.newSingleThreadExecutor(r -> {
        Thread t = new Thread(r, "pipa-mail");
        t.setDaemon(true);
        return t;
    });

    public MailService(ObjectProvider<JavaMailSender> sender, PipaProperties props, Environment env) {
        // spring.mail.host vazio ainda cria o JavaMailSender: trata como sem SMTP
        boolean configured = !env.getProperty("spring.mail.host", "").isBlank();
        this.sender = configured ? sender : null;
        this.from = props.mail().from();
        this.dev = env.acceptsProfiles(Profiles.of("dev"));
    }

    public void send(String to, String subject, String text) {
        Runnable task = () -> deliver(to, subject, text);
        if (TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    executor.execute(task);
                }
            });
        } else {
            executor.execute(task);
        }
    }

    private void deliver(String to, String subject, String text) {
        JavaMailSender mail = sender == null ? null : sender.getIfAvailable();
        if (mail == null) {
            if (dev) {
                log.info("E-mail (SMTP não configurado) para {}: {}\n{}", to, subject, text);
            } else {
                log.warn("E-mail não enviado (defina PIPA_SMTP_HOST): {}", subject);
            }
            return;
        }
        try {
            SimpleMailMessage message = new SimpleMailMessage();
            message.setFrom(from);
            message.setTo(to);
            message.setSubject(subject);
            message.setText(text);
            mail.send(message);
        } catch (RuntimeException e) {
            log.error("Falha ao enviar e-mail \"{}\": {}", subject, e.getMessage());
        }
    }

    @PreDestroy
    void shutdown() {
        executor.shutdown();
    }
}
