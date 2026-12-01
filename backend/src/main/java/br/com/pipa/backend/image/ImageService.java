package br.com.pipa.backend.image;

import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.Arrays;
import java.util.HexFormat;
import java.util.Optional;
import java.util.UUID;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import br.com.pipa.backend.common.ApiException;
import br.com.pipa.backend.image.ImageRepository.ImageRow;

/**
 * Imagens enviadas pelos usuários (fotos, desenhos próprios). Pictogramas do
 * banco embutido no app ("assets/...") não passam por aqui.
 *
 * <p>Nos botões, uma imagem enviada é referenciada como {@code image:<id>}.
 */
@Service
public class ImageService {

    public static final String REF_PREFIX = "image:";
    public static final long MAX_BYTES = 5L * 1024 * 1024;

    public record StoredImage(byte[] content, String contentType, String sha256) {
    }

    private final ImageRepository images;
    private final FileStorage storage;

    public ImageService(ImageRepository images, FileStorage storage) {
        this.images = images;
        this.storage = storage;
    }

    @Transactional
    public ImageRow upload(UUID userId, byte[] content) {
        if (content.length == 0) {
            throw ApiException.badRequest("Arquivo vazio.");
        }
        if (content.length > MAX_BYTES) {
            throw ApiException.badRequest("A imagem deve ter no máximo 5 MB.");
        }
        String contentType = detectType(content)
                .orElseThrow(() -> ApiException.badRequest("Formato não suportado. Envie PNG, JPEG ou WebP."));
        String sha = sha256(content);
        storage.save(sha, content);
        ImageRow image = images.findBySha(sha).orElseGet(() -> images.insert(sha, contentType, content.length, userId));
        images.addUploader(image.id(), userId);
        return image;
    }

    @Transactional(readOnly = true)
    public StoredImage load(UUID imageId, UUID userId) {
        ImageRow image = images.find(imageId)
                .filter(i -> images.canAccess(i.id(), userId))
                .orElseThrow(() -> ApiException.notFound("Imagem não encontrada."));
        return new StoredImage(storage.read(image.sha256()), image.contentType(), image.sha256());
    }

    /** Conteúdo para exportação (.pipa); o chamador já validou o acesso à prancha. */
    public Optional<byte[]> contentForExport(UUID imageId) {
        return images.find(imageId).map(i -> storage.read(i.sha256()));
    }

    /**
     * Registra que a prancha usa a imagem referenciada (se for {@code image:<id>}).
     *
     * @return false se a referência aponta para uma imagem que a conta não pode usar
     */
    public boolean linkIfImageRef(String ref, UUID boardId, UUID userId) {
        Optional<UUID> imageId = parseRef(ref);
        if (imageId.isEmpty()) {
            return ref == null || !ref.startsWith(REF_PREFIX);
        }
        if (images.find(imageId.get()).isEmpty() || !images.canAccess(imageId.get(), userId)) {
            return false;
        }
        images.link(boardId, imageId.get());
        return true;
    }

    public void copyLinks(UUID fromBoardId, UUID toBoardId) {
        images.copyLinks(fromBoardId, toBoardId);
    }

    public static Optional<UUID> parseRef(String ref) {
        if (ref == null || !ref.startsWith(REF_PREFIX)) {
            return Optional.empty();
        }
        try {
            return Optional.of(UUID.fromString(ref.substring(REF_PREFIX.length())));
        } catch (IllegalArgumentException e) {
            return Optional.empty();
        }
    }

    /** Pelo conteúdo (assinatura do arquivo), não pelo nome ou Content-Type enviados. */
    static Optional<String> detectType(byte[] b) {
        if (startsWith(b, 0, 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A)) {
            return Optional.of("image/png");
        }
        if (startsWith(b, 0, 0xFF, 0xD8, 0xFF)) {
            return Optional.of("image/jpeg");
        }
        if (startsWith(b, 0, 'R', 'I', 'F', 'F') && startsWith(b, 8, 'W', 'E', 'B', 'P')) {
            return Optional.of("image/webp");
        }
        return Optional.empty();
    }

    private static boolean startsWith(byte[] data, int offset, int... signature) {
        if (data.length < offset + signature.length) {
            return false;
        }
        int[] actual = new int[signature.length];
        for (int i = 0; i < signature.length; i++) {
            actual[i] = data[offset + i] & 0xFF;
        }
        return Arrays.equals(actual, signature);
    }

    private static String sha256(byte[] content) {
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(content));
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }
}
