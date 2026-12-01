package br.com.pipa.backend.board;

import java.util.List;
import java.util.UUID;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import br.com.pipa.backend.board.dto.AddMemberRequest;
import br.com.pipa.backend.board.dto.BoardSummary;
import br.com.pipa.backend.board.dto.MemberResponse;
import br.com.pipa.backend.common.ApiException;
import br.com.pipa.backend.common.SyncLock;
import br.com.pipa.backend.user.Emails;
import br.com.pipa.backend.user.User;
import br.com.pipa.backend.user.UserRepository;

/**
 * Lista de pranchas e compartilhamento. Regras (docs/PORTAL_PLANO.md):
 * só o dono compartilha, muda permissões e remove pessoas; membros podem sair.
 * Prancha inexistente ou sem acesso responde 404, sem revelar que ela existe.
 */
@Service
public class BoardSharingService {

    private final BoardQueries queries;
    private final BoardMembers members;
    private final UserRepository users;
    private final SyncLock syncLock;

    public BoardSharingService(BoardQueries queries, BoardMembers members, UserRepository users,
            SyncLock syncLock) {
        this.queries = queries;
        this.members = members;
        this.users = users;
        this.syncLock = syncLock;
    }

    @Transactional(readOnly = true)
    public List<BoardSummary> listBoards(UUID userId) {
        return queries.listAccessible(userId);
    }

    @Transactional(readOnly = true)
    public List<MemberResponse> listMembers(UUID boardId, UUID userId) {
        requireOwner(boardId, userId);
        return members.listActive(boardId).stream().map(MemberResponse::from).toList();
    }

    @Transactional
    public MemberResponse addMember(UUID boardId, UUID userId, AddMemberRequest req) {
        requireOwner(boardId, userId);
        requireMemberRole(req.role());
        String email = Emails.normalize(req.email());
        if (queries.ownerEmail(boardId).map(email::equalsIgnoreCase).orElse(false)) {
            throw ApiException.badRequest("Você já é o dono desta prancha.");
        }
        syncLock.acquire();
        BoardMembers.Member existing = members.findByEmail(boardId, email).orElse(null);
        if (existing != null && !existing.isDeleted()) {
            throw ApiException.conflict("Esta prancha já está compartilhada com este e-mail.");
        }
        UUID memberUserId = users.findActiveByEmail(email).map(User::getId).orElse(null);
        BoardMembers.Member member = existing != null
                ? members.revive(existing.id(), boardId, memberUserId, req.role(), userId)
                : members.insert(boardId, email, memberUserId, req.role(), userId);
        return MemberResponse.from(member);
    }

    @Transactional
    public MemberResponse changeRole(UUID boardId, UUID memberId, UUID userId, BoardRole role) {
        requireOwner(boardId, userId);
        requireMemberRole(role);
        syncLock.acquire();
        BoardMembers.Member member = findMember(memberId, boardId);
        if (member.role() != role) {
            members.updateRole(member.id(), role);
        }
        return MemberResponse.from(members.findActive(member.id(), boardId).orElseThrow());
    }

    @Transactional
    public void removeMember(UUID boardId, UUID memberId, UUID userId) {
        requireOwner(boardId, userId);
        syncLock.acquire();
        members.softDelete(findMember(memberId, boardId).id());
    }

    /** A própria conta deixa de ter acesso a uma prancha compartilhada com ela. */
    @Transactional
    public void leave(UUID boardId, UUID userId) {
        BoardRole role = requireAccess(boardId, userId);
        if (role == BoardRole.OWNER) {
            throw ApiException.badRequest("O dono não pode sair da própria prancha.");
        }
        syncLock.acquire();
        members.findActiveByUser(boardId, userId).ifPresent(m -> members.softDelete(m.id()));
    }

    private BoardMembers.Member findMember(UUID memberId, UUID boardId) {
        return members.findActive(memberId, boardId)
                .orElseThrow(() -> ApiException.notFound("Pessoa não encontrada nesta prancha."));
    }

    private BoardRole requireAccess(UUID boardId, UUID userId) {
        return queries.roleOf(boardId, userId)
                .orElseThrow(() -> ApiException.notFound("Prancha não encontrada."));
    }

    private void requireOwner(UUID boardId, UUID userId) {
        if (requireAccess(boardId, userId) != BoardRole.OWNER) {
            throw ApiException.forbidden("Só o dono da prancha pode gerenciar o compartilhamento.");
        }
    }

    private static void requireMemberRole(BoardRole role) {
        if (role == BoardRole.OWNER) {
            throw ApiException.badRequest("Escolha entre editor e leitor.");
        }
    }
}
