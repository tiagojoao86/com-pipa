package br.com.pipa.backend.image;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

/**
 * Arquivos de imagem em disco, nomeados pelo SHA-256 do conteúdo
 * ({dir}/ab/abcdef...). Na v1 é um volume Docker; trocar por S3/R2 depois
 * significa reimplementar só esta classe.
 */
@Component
public class FileStorage {

    private final Path root;

    public FileStorage(@Value("${pipa.storage.dir:data/images}") String dir) {
        this.root = Path.of(dir).toAbsolutePath().normalize();
    }

    public void save(String sha256, byte[] content) {
        Path target = pathOf(sha256);
        if (Files.exists(target)) {
            return;
        }
        try {
            Files.createDirectories(target.getParent());
            Path tmp = Files.createTempFile(target.getParent(), sha256, ".tmp");
            Files.write(tmp, content);
            Files.move(tmp, target, StandardCopyOption.ATOMIC_MOVE, StandardCopyOption.REPLACE_EXISTING);
        } catch (IOException e) {
            throw new UncheckedIOException("Falha ao gravar imagem " + sha256, e);
        }
    }

    public byte[] read(String sha256) {
        try {
            return Files.readAllBytes(pathOf(sha256));
        } catch (IOException e) {
            throw new UncheckedIOException("Imagem não encontrada no disco: " + sha256, e);
        }
    }

    /** Remove o arquivo; se não existir, não faz nada. */
    public void delete(String sha256) {
        try {
            Files.deleteIfExists(pathOf(sha256));
        } catch (IOException e) {
            throw new UncheckedIOException("Falha ao apagar imagem " + sha256, e);
        }
    }

    private Path pathOf(String sha256) {
        if (!sha256.matches("[0-9a-f]{64}")) {
            throw new IllegalArgumentException("Hash inválido");
        }
        return root.resolve(sha256.substring(0, 2)).resolve(sha256);
    }
}
