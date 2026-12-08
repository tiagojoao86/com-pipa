package br.com.pipa.backend.user;

import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import br.com.pipa.backend.auth.CurrentUser;
import br.com.pipa.backend.user.dto.ChangePasswordRequest;
import br.com.pipa.backend.user.dto.MeResponse;
import br.com.pipa.backend.user.dto.UpdateProfileRequest;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/v1/me")
public class MeController {

    public record DeleteAccountRequest(String password) {
    }

    private final MeService meService;
    private final AccountDeletionService deletion;

    public MeController(MeService meService, AccountDeletionService deletion) {
        this.meService = meService;
        this.deletion = deletion;
    }

    @GetMapping
    public MeResponse get(Authentication auth) {
        return MeResponse.from(meService.get(CurrentUser.id(auth)));
    }

    @PatchMapping
    public MeResponse update(Authentication auth, @Valid @RequestBody UpdateProfileRequest req) {
        return MeResponse.from(meService.updateProfile(CurrentUser.id(auth), req));
    }

    @PostMapping("/password")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void changePassword(Authentication auth, @Valid @RequestBody ChangePasswordRequest req,
            HttpServletRequest request) {
        meService.changePassword(CurrentUser.id(auth), req);
        if (CurrentUser.isSession(auth)) {
            request.changeSessionId();
        }
    }

    /** Exclui a conta e tudo dela (ver {@link AccountDeletionService}). Pede a senha. */
    @DeleteMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(Authentication auth, @RequestBody DeleteAccountRequest req, HttpServletRequest request) {
        deletion.delete(CurrentUser.id(auth), req.password());
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
    }
}
