package br.com.pipa.backend.image;

import java.io.IOException;
import java.time.Duration;
import java.util.UUID;

import org.springframework.http.CacheControl;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import br.com.pipa.backend.auth.CurrentUser;
import br.com.pipa.backend.image.ImageRepository.ImageRow;

@RestController
@RequestMapping("/api/v1/images")
public class ImageController {

    /** {@code ref} é o valor a gravar em imageRef / coverImageRef. */
    public record UploadResponse(UUID id, String ref, String contentType, long sizeBytes) {
    }

    private final ImageService images;

    public ImageController(ImageService images) {
        this.images = images;
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public UploadResponse upload(Authentication auth, @RequestParam("file") MultipartFile file) throws IOException {
        ImageRow image = images.upload(CurrentUser.id(auth), file.getBytes());
        return new UploadResponse(image.id(), ImageService.REF_PREFIX + image.id(), image.contentType(),
                image.sizeBytes());
    }

    @GetMapping("/{imageId}")
    public ResponseEntity<byte[]> download(Authentication auth, @PathVariable UUID imageId) {
        ImageService.StoredImage image = images.load(imageId, CurrentUser.id(auth));
        // Conteúdo nunca muda para o mesmo id (endereçado pelo hash): cache longo e privado
        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(image.contentType()))
                .cacheControl(CacheControl.maxAge(Duration.ofDays(365)).cachePrivate().immutable())
                .eTag(image.sha256())
                .body(image.content());
    }
}
