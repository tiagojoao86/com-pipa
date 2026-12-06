import 'dart:ffi';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pipa/core/database/app_database.dart';
import 'package:pipa/features/board/data/datasources/board_local_datasource.dart';
import 'package:pipa/features/board/domain/entities/board.dart';
import 'package:pipa/features/board/domain/entities/board_button.dart';
import 'package:pipa/features/board/domain/entities/board_page.dart';
import 'package:sqlite3/open.dart';

void main() {
  setUpAll(() {
    if (Platform.isLinux) {
      open.overrideFor(
        OperatingSystem.linux,
        () => DynamicLibrary.open('libsqlite3.so.0'),
      );
    }
  });

  late AppDatabase db;
  late BoardLocalDatasource ds;
  var changes = 0;
  final now = DateTime(2026, 12, 1);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    changes = 0;
    ds = BoardLocalDatasource(db, onLocalChange: () => changes++);
  });

  tearDown(() => db.close());

  Future<List<(String, String, String)>> outbox() async {
    final rows = await db.select(db.outbox).get();
    return [for (final r in rows) (r.entity, r.entityId, r.op)];
  }

  Board board(String id) => Board(
    id: id,
    title: 'P',
    defaultLayoutRows: 4,
    defaultLayoutCols: 4,
    showActivityBar: true,
    showSidebar: true,
    createdAt: now,
    updatedAt: now,
  );

  BoardPage page(String id, String boardId) => BoardPage(
    id: id,
    boardId: boardId,
    title: 'Pg',
    sortOrder: 0,
    bgColor: 0xFFFFFFFF,
    createdAt: now,
    updatedAt: now,
  );

  BoardButton button(String id, String pageId) => BoardButton(
    id: id,
    pageId: pageId,
    subPageIndex: 0,
    row: 0,
    col: 0,
    textDisplay: 'oi',
    actionVocalize: true,
    createdAt: now,
    updatedAt: now,
  );

  test('cada escrita entra na fila e avisa o sync', () async {
    await ds.saveBoard(board('b1'));
    await ds.savePage(page('p1', 'b1'));
    await ds.saveButton(button('k1', 'p1'));

    expect(
      await outbox(),
      unorderedEquals([
        ('board', 'b1', 'upsert'),
        ('page', 'p1', 'upsert'),
        ('button', 'k1', 'upsert'),
      ]),
    );
    expect(changes, 3);
    final row = await (db.select(
      db.outbox,
    )..where((t) => t.entityId.equals('k1'))).getSingle();
    expect(
      row.boardId,
      'b1',
      reason: 'botão guarda a prancha (para exclusões)',
    );
  });

  test('várias edições do mesmo registro viram uma entrada', () async {
    await ds.saveBoard(board('b1'));
    await ds.saveBoard(board('b1').copyWith(title: 'Novo'));
    await ds.saveBoard(board('b1').copyWith(title: 'Outro'));
    expect(await outbox(), [('board', 'b1', 'upsert')]);
  });

  test(
    'excluir página troca o upsert por delete e descarta os botões dela',
    () async {
      await ds.saveBoard(board('b1'));
      await ds.savePage(page('p1', 'b1'));
      await ds.saveButton(button('k1', 'p1'));
      await ds.deletePage('p1');

      expect(
        await outbox(),
        unorderedEquals([('board', 'b1', 'upsert'), ('page', 'p1', 'delete')]),
      );
    },
  );

  test('excluir prancha deixa só o delete dela na fila', () async {
    await ds.saveBoard(board('b1'));
    await ds.savePage(page('p1', 'b1'));
    await ds.saveButton(button('k1', 'p1'));
    await ds.deleteBoard('b1');

    expect(await outbox(), [('board', 'b1', 'delete')]);
  });

  test('reordenar páginas enfileira cada página', () async {
    await ds.saveBoard(board('b1'));
    await ds.savePage(page('p1', 'b1'));
    await ds.savePage(page('p2', 'b1'));
    await db.delete(db.outbox).go();

    await ds.reorderPages('b1', ['p2', 'p1']);
    expect(
      await outbox(),
      unorderedEquals([('page', 'p1', 'upsert'), ('page', 'p2', 'upsert')]),
    );
  });

  test('papel vem do banco local (padrão dono)', () async {
    await ds.saveBoard(board('b1'));
    expect((await ds.getBoardById('b1'))!.role, BoardRole.owner);

    await (db.update(db.boards)..where((t) => t.id.equals('b1'))).write(
      const BoardsCompanion(role: Value('VIEWER')),
    );
    final b = (await ds.getBoardById('b1'))!;
    expect(b.role, BoardRole.viewer);
    expect(b.canEdit, isFalse);

    // Salvar a prancha (ex.: dado antigo em memória) não rebaixa nem promove o papel
    await ds.saveBoard(b.copyWith(title: 'X'));
    expect((await ds.getBoardById('b1'))!.role, BoardRole.viewer);
  });
}
