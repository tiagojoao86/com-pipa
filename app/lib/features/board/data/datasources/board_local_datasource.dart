import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';
import '../../domain/entities/board.dart';
import '../../domain/entities/board_button.dart';
import '../../domain/entities/board_page.dart';
import '../../domain/entities/sidebar_button.dart';

/// Acesso local às pranchas. Toda escrita também registra a alteração no
/// [Outbox] (mesma transação), para o sync enviá-la ao servidor depois.
class BoardLocalDatasource {
  final AppDatabase _db;

  /// Chamado após cada alteração local (o sync agenda um envio).
  final void Function()? onLocalChange;

  BoardLocalDatasource(this._db, {this.onLocalChange});

  Future<void> _write(Future<void> Function() action) async {
    await _db.transaction(action);
    onLocalChange?.call();
  }

  Future<void> _enqueue(
    String entity,
    String id,
    String op,
    String boardId,
  ) async {
    final maxSeq = _db.outbox.seq.max();
    final row = await (_db.selectOnly(
      _db.outbox,
    )..addColumns([maxSeq])).getSingle();
    await _db
        .into(_db.outbox)
        .insertOnConflictUpdate(
          OutboxCompanion.insert(
            entity: entity,
            entityId: id,
            op: op,
            boardId: boardId,
            seq: (row.read(maxSeq) ?? 0) + 1,
            queuedAt: DateTime.now(),
          ),
        );
  }

  Future<String?> _boardOfPage(String pageId) async {
    final row = await (_db.select(
      _db.pages,
    )..where((t) => t.id.equals(pageId))).getSingleOrNull();
    return row?.boardId;
  }

  // BOARDS

  Future<List<Board>> getAllBoards() async {
    final rows = await _db.select(_db.boards).get();
    return rows.map(_toBoard).toList();
  }

  Future<Board?> getBoardById(String id) async {
    final row = await (_db.select(
      _db.boards,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row != null ? _toBoard(row) : null;
  }

  Future<void> saveBoard(Board board) => _write(() async {
    await _db
        .into(_db.boards)
        .insertOnConflictUpdate(
          BoardsCompanion(
            id: Value(board.id),
            title: Value(board.title),
            defaultLayoutRows: Value(board.defaultLayoutRows),
            defaultLayoutCols: Value(board.defaultLayoutCols),
            showActivityBar: Value(board.showActivityBar),
            showSidebar: Value(board.showSidebar),
            sidebarRows: Value(board.sidebarRows),
            useTu: Value(board.useTu),
            conjugationLongPress: Value(board.conjugationLongPress),
            createdAt: Value(board.createdAt),
            updatedAt: Value(board.updatedAt),
            // role não é gravado aqui: só o servidor define (padrão OWNER)
          ),
        );
    await _enqueue('board', board.id, 'upsert', board.id);
  });

  /// Exclui a prancha (só o dono pode; o servidor exclui o conteúdo junto).
  Future<void> deleteBoard(String id) => _write(() async {
    await (_db.delete(_db.boards)..where((t) => t.id.equals(id))).go();
    await (_db.delete(_db.outbox)..where((t) => t.boardId.equals(id))).go();
    await _enqueue('board', id, 'delete', id);
  });

  // PAGES

  Future<List<BoardPage>> getPagesForBoard(String boardId) async {
    final rows =
        await (_db.select(_db.pages)
              ..where((t) => t.boardId.equals(boardId))
              ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
            .get();
    return rows.map(_toPage).toList();
  }

  Future<BoardPage?> getPageById(String id) async {
    final row = await (_db.select(
      _db.pages,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row != null ? _toPage(row) : null;
  }

  Future<void> savePage(BoardPage page) => _write(() async {
    await _db
        .into(_db.pages)
        .insertOnConflictUpdate(
          PagesCompanion(
            id: Value(page.id),
            boardId: Value(page.boardId),
            title: Value(page.title),
            sortOrder: Value(page.sortOrder),
            bgColor: Value(page.bgColor),
            coverImageRef: Value(page.coverImageRef),
            layoutRows: Value(page.layoutRows),
            layoutCols: Value(page.layoutCols),
            createdAt: Value(page.createdAt),
            updatedAt: Value(page.updatedAt),
          ),
        );
    await _enqueue('page', page.id, 'upsert', page.boardId);
  });

  /// Exclui a página e os botões dela (no servidor também).
  Future<void> deletePage(String id) => _write(() async {
    final boardId = await _boardOfPage(id);
    if (boardId == null) return;
    final buttonIds =
        await (_db.selectOnly(_db.buttons)
              ..addColumns([_db.buttons.id])
              ..where(_db.buttons.pageId.equals(id)))
            .map((r) => r.read(_db.buttons.id)!)
            .get();
    await (_db.delete(_db.pages)..where((t) => t.id.equals(id))).go();
    await (_db.delete(
          _db.outbox,
        )..where((t) => t.entity.equals('button') & t.entityId.isIn(buttonIds)))
        .go();
    await _enqueue('page', id, 'delete', boardId);

    // Quem levava à página excluída deixa de navegar (sem isso o toque não
    // faria nada). Os botões da própria página já saíram junto com ela.
    final now = DateTime.now();
    final linkedButtons = await (_db.select(
      _db.buttons,
    )..where((t) => t.actionNavigateToPageId.equals(id))).get();
    for (final b in linkedButtons) {
      await (_db.update(_db.buttons)..where((t) => t.id.equals(b.id))).write(
        ButtonsCompanion(
          actionNavigateToPageId: const Value(null),
          updatedAt: Value(now),
        ),
      );
      await _enqueue('button', b.id, 'upsert', boardId);
    }
    final linkedSidebar = await (_db.select(
      _db.sidebarButtons,
    )..where((t) => t.actionNavigateToPageId.equals(id))).get();
    for (final b in linkedSidebar) {
      await (_db.update(
        _db.sidebarButtons,
      )..where((t) => t.id.equals(b.id))).write(
        SidebarButtonsCompanion(
          actionNavigateToPageId: const Value(null),
          updatedAt: Value(now),
        ),
      );
      await _enqueue('sidebarButton', b.id, 'upsert', boardId);
    }
  });

  Future<void> reorderPages(String boardId, List<String> orderedPageIds) =>
      _write(() async {
        final now = DateTime.now();
        for (int i = 0; i < orderedPageIds.length; i++) {
          await (_db.update(
            _db.pages,
          )..where((t) => t.id.equals(orderedPageIds[i]))).write(
            PagesCompanion(sortOrder: Value(i), updatedAt: Value(now)),
          );
          await _enqueue('page', orderedPageIds[i], 'upsert', boardId);
        }
      });

  // BUTTONS

  Future<List<BoardButton>> getButtonsForPage(String pageId) async {
    final rows =
        await (_db.select(_db.buttons)
              ..where((t) => t.pageId.equals(pageId))
              ..orderBy([
                (t) => OrderingTerm.asc(t.subPageIndex),
                (t) => OrderingTerm.asc(t.gridRow),
                (t) => OrderingTerm.asc(t.gridCol),
              ]))
            .get();
    return rows.map(_toButton).toList();
  }

  Future<void> saveButton(BoardButton button) => _write(() async {
    await _db
        .into(_db.buttons)
        .insertOnConflictUpdate(
          ButtonsCompanion(
            id: Value(button.id),
            pageId: Value(button.pageId),
            subPageIndex: Value(button.subPageIndex),
            gridRow: Value(button.row),
            gridCol: Value(button.col),
            textDisplay: Value(button.textDisplay),
            textTts: Value(button.textTts),
            imageRef: Value(button.imageRef),
            bgColor: Value(button.bgColor),
            borderColor: Value(button.borderColor),
            actionVocalize: Value(button.actionVocalize),
            actionNavigateToPageId: Value(button.actionNavigateToPageId),
            conjugateVerb: Value(button.conjugateVerb),
            createdAt: Value(button.createdAt),
            updatedAt: Value(button.updatedAt),
          ),
        );
    final boardId = await _boardOfPage(button.pageId);
    if (boardId != null) await _enqueue('button', button.id, 'upsert', boardId);
  });

  Future<void> deleteButton(String id) => _write(() async {
    final row = await (_db.select(
      _db.buttons,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    final boardId = await _boardOfPage(row.pageId);
    await (_db.delete(_db.buttons)..where((t) => t.id.equals(id))).go();
    if (boardId != null) await _enqueue('button', id, 'delete', boardId);
  });

  // SIDEBAR BUTTONS

  Future<List<SidebarButton>> getSidebarButtonsForBoard(String boardId) async {
    final rows =
        await (_db.select(_db.sidebarButtons)
              ..where((t) => t.boardId.equals(boardId))
              ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
            .get();
    return rows.map(_toSidebarButton).toList();
  }

  Future<void> saveSidebarButton(SidebarButton button) => _write(() async {
    await _db
        .into(_db.sidebarButtons)
        .insertOnConflictUpdate(
          SidebarButtonsCompanion(
            id: Value(button.id),
            boardId: Value(button.boardId),
            sortOrder: Value(button.sortOrder),
            textDisplay: Value(button.textDisplay),
            textTts: Value(button.textTts),
            imageRef: Value(button.imageRef),
            bgColor: Value(button.bgColor),
            borderColor: Value(button.borderColor),
            actionVocalize: Value(button.actionVocalize),
            actionNavigateToPageId: Value(button.actionNavigateToPageId),
            createdAt: Value(button.createdAt),
            updatedAt: Value(button.updatedAt),
          ),
        );
    await _enqueue('sidebarButton', button.id, 'upsert', button.boardId);
  });

  Future<void> deleteSidebarButton(String id) => _write(() async {
    final row = await (_db.select(
      _db.sidebarButtons,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    await (_db.delete(_db.sidebarButtons)..where((t) => t.id.equals(id))).go();
    await _enqueue('sidebarButton', id, 'delete', row.boardId);
  });

  Future<void> reorderSidebarButtons(String boardId, List<String> orderedIds) =>
      _write(() async {
        final now = DateTime.now();
        for (int i = 0; i < orderedIds.length; i++) {
          await (_db.update(
            _db.sidebarButtons,
          )..where((t) => t.id.equals(orderedIds[i]))).write(
            SidebarButtonsCompanion(sortOrder: Value(i), updatedAt: Value(now)),
          );
          await _enqueue('sidebarButton', orderedIds[i], 'upsert', boardId);
        }
      });

  // MAPPERS

  Board _toBoard(BoardRow r) => Board(
    id: r.id,
    title: r.title,
    defaultLayoutRows: r.defaultLayoutRows,
    defaultLayoutCols: r.defaultLayoutCols,
    showActivityBar: r.showActivityBar,
    showSidebar: r.showSidebar,
    sidebarRows: r.sidebarRows,
    useTu: r.useTu,
    conjugationLongPress: r.conjugationLongPress,
    role: BoardRole.parse(r.role),
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
  );

  BoardPage _toPage(PageRow r) => BoardPage(
    id: r.id,
    boardId: r.boardId,
    title: r.title,
    sortOrder: r.sortOrder,
    bgColor: r.bgColor,
    coverImageRef: r.coverImageRef,
    layoutRows: r.layoutRows,
    layoutCols: r.layoutCols,
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
  );

  BoardButton _toButton(ButtonRow r) => BoardButton(
    id: r.id,
    pageId: r.pageId,
    subPageIndex: r.subPageIndex,
    row: r.gridRow,
    col: r.gridCol,
    textDisplay: r.textDisplay,
    textTts: r.textTts,
    imageRef: r.imageRef,
    bgColor: r.bgColor,
    borderColor: r.borderColor,
    actionVocalize: r.actionVocalize,
    actionNavigateToPageId: r.actionNavigateToPageId,
    conjugateVerb: r.conjugateVerb,
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
  );

  SidebarButton _toSidebarButton(SidebarButtonRow r) => SidebarButton(
    id: r.id,
    boardId: r.boardId,
    sortOrder: r.sortOrder,
    textDisplay: r.textDisplay,
    textTts: r.textTts,
    imageRef: r.imageRef,
    bgColor: r.bgColor,
    borderColor: r.borderColor,
    actionVocalize: r.actionVocalize,
    actionNavigateToPageId: r.actionNavigateToPageId,
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
  );
}
