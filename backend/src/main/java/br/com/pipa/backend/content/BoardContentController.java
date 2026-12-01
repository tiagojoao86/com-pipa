package br.com.pipa.backend.content;

import java.nio.charset.StandardCharsets;
import java.util.UUID;

import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import br.com.pipa.backend.auth.CurrentUser;
import br.com.pipa.backend.board.dto.BoardSummary;
import br.com.pipa.backend.content.dto.BoardContent;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Size;

@RestController
@RequestMapping("/api/v1/boards/{boardId}")
public class BoardContentController {

    public record DuplicateRequest(@Size(max = 200) String title) {
    }

    private final BoardContentService service;

    public BoardContentController(BoardContentService service) {
        this.service = service;
    }

    @GetMapping
    public BoardContent get(Authentication auth, @PathVariable UUID boardId) {
        return service.get(boardId, CurrentUser.id(auth));
    }

    @PostMapping("/duplicate")
    @ResponseStatus(HttpStatus.CREATED)
    public BoardSummary duplicate(Authentication auth, @PathVariable UUID boardId,
            @Valid @RequestBody(required = false) DuplicateRequest req) {
        return service.duplicate(boardId, CurrentUser.id(auth), req == null ? null : req.title());
    }

    @DeleteMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(Authentication auth, @PathVariable UUID boardId) {
        service.delete(boardId, CurrentUser.id(auth));
    }

    @GetMapping("/export.pipa")
    public ResponseEntity<byte[]> export(Authentication auth, @PathVariable UUID boardId) {
        UUID userId = CurrentUser.id(auth);
        byte[] file = service.exportPipa(boardId, userId);
        String title = service.get(boardId, userId).board().title();
        return ResponseEntity.ok()
                .contentType(MediaType.APPLICATION_OCTET_STREAM)
                .header(HttpHeaders.CONTENT_DISPOSITION, ContentDisposition.attachment()
                        .filename(safeName(title) + ".pipa", StandardCharsets.UTF_8).build().toString())
                .body(file);
    }

    /** Mesmo critério de nome de arquivo do app (_safeName). */
    static String safeName(String name) {
        String cleaned = name.replaceAll("[^\\p{L}\\p{N}_\\s-]", "").trim().replace(' ', '_');
        return cleaned.isEmpty() ? "prancha" : cleaned;
    }
}
