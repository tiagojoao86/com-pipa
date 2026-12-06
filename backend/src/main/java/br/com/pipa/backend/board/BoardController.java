package br.com.pipa.backend.board;

import java.util.List;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import br.com.pipa.backend.auth.CurrentUser;
import br.com.pipa.backend.board.dto.AddMemberRequest;
import br.com.pipa.backend.board.dto.BoardSummary;
import br.com.pipa.backend.board.dto.MemberResponse;
import br.com.pipa.backend.board.dto.UpdateMemberRequest;
import br.com.pipa.backend.board.dto.UpdateTagsRequest;
import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/v1/boards")
public class BoardController {

    private final BoardSharingService sharing;

    public BoardController(BoardSharingService sharing) {
        this.sharing = sharing;
    }

    @GetMapping
    public List<BoardSummary> list(Authentication auth) {
        return sharing.listBoards(CurrentUser.id(auth));
    }

    /** Tags pessoais: só a conta logada vê. Devolve a lista final, normalizada. */
    @PutMapping("/{boardId}/tags")
    public List<String> updateTags(Authentication auth, @PathVariable UUID boardId,
            @Valid @RequestBody UpdateTagsRequest req) {
        return sharing.updateTags(boardId, CurrentUser.id(auth), req.tags());
    }

    @GetMapping("/{boardId}/members")
    public List<MemberResponse> members(Authentication auth, @PathVariable UUID boardId) {
        return sharing.listMembers(boardId, CurrentUser.id(auth));
    }

    @PostMapping("/{boardId}/members")
    @ResponseStatus(HttpStatus.CREATED)
    public MemberResponse addMember(Authentication auth, @PathVariable UUID boardId,
            @Valid @RequestBody AddMemberRequest req) {
        return sharing.addMember(boardId, CurrentUser.id(auth), req);
    }

    @DeleteMapping("/{boardId}/members/me")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void leave(Authentication auth, @PathVariable UUID boardId) {
        sharing.leave(boardId, CurrentUser.id(auth));
    }

    @PatchMapping("/{boardId}/members/{memberId}")
    public MemberResponse changeRole(Authentication auth, @PathVariable UUID boardId, @PathVariable UUID memberId,
            @Valid @RequestBody UpdateMemberRequest req) {
        return sharing.changeRole(boardId, memberId, CurrentUser.id(auth), req.role());
    }

    @DeleteMapping("/{boardId}/members/{memberId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void removeMember(Authentication auth, @PathVariable UUID boardId, @PathVariable UUID memberId) {
        sharing.removeMember(boardId, memberId, CurrentUser.id(auth));
    }
}
