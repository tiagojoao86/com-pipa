package br.com.pipa.backend.sync;

import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import br.com.pipa.backend.auth.CurrentUser;
import br.com.pipa.backend.sync.SyncDtos.PushRequest;
import br.com.pipa.backend.sync.SyncDtos.PushResponse;
import br.com.pipa.backend.sync.SyncDtos.SyncChanges;
import jakarta.validation.Valid;

/** Ciclo do app: push das alterações locais pendentes → pull a partir do cursor (repetir enquanto hasMore). */
@RestController
@RequestMapping("/api/v1/sync")
public class SyncController {

    private final SyncService sync;

    public SyncController(SyncService sync) {
        this.sync = sync;
    }

    @GetMapping("/changes")
    public SyncChanges changes(Authentication auth, @RequestParam(defaultValue = "0") long cursor,
            @RequestParam(defaultValue = "" + SyncService.DEFAULT_LIMIT) int limit) {
        return sync.pull(CurrentUser.id(auth), cursor, limit);
    }

    @PostMapping("/push")
    public PushResponse push(Authentication auth, @Valid @RequestBody PushRequest req) {
        return new PushResponse(sync.push(CurrentUser.id(auth), req.changes()));
    }
}
