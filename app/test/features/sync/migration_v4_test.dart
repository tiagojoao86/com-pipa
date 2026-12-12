import 'dart:ffi';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pipa/core/database/app_database.dart';
import 'package:sqlite3/open.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  setUpAll(() {
    if (Platform.isLinux) {
      open.overrideFor(
        OperatingSystem.linux,
        () => DynamicLibrary.open('libsqlite3.so.0'),
      );
    }
  });

  test('v3 → v4: conteúdo existente entra na fila e vira do dono', () async {
    final dir = Directory.systemTemp.createTempSync('pipa_mig_');
    final file = File('${dir.path}/db.sqlite');
    addTearDown(() => dir.deleteSync(recursive: true));

    // Cria um banco atual com conteúdo e o "rebaixa" para o formato v3
    final v4 = AppDatabase(NativeDatabase(file));
    await v4.customStatement('''
      insert into boards (id, title, created_at, updated_at) values ('b1', 'Antiga', 0, 0)''');
    await v4.customStatement('''
      insert into pages (id, board_id, title, sort_order, created_at, updated_at)
      values ('p1', 'b1', 'Pg', 0, 0, 0)''');
    await v4.customStatement('''
      insert into buttons (id, page_id, grid_row, grid_col, text_display, created_at, updated_at)
      values ('k1', 'p1', 0, 0, 'oi', 0, 0)''');
    await v4.customStatement('''
      insert into sidebar_buttons (id, board_id, sort_order, text_display, created_at, updated_at)
      values ('s1', 'b1', 0, 'início', 0, 0)''');
    await v4.close();

    final raw = sqlite3.open(file.path);
    raw.execute('drop table outbox');
    raw.execute('drop table sync_meta');
    raw.execute('alter table boards drop column role');
    raw.execute('alter table boards drop column use_tu');
    raw.execute('alter table boards drop column conjugation_long_press');
    raw.execute('alter table buttons drop column conjugate_verb');
    raw.execute('pragma user_version = 3');
    raw.dispose();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);

    final board = await db.select(db.boards).getSingle();
    expect(board.role, 'OWNER');
    // v5: conjugação desligada no que já existia
    expect(board.useTu, isFalse);
    expect((await db.select(db.buttons).getSingle()).conjugateVerb, isFalse);

    final outbox = await db.select(db.outbox).get();
    expect(
      {for (final r in outbox) (r.entity, r.entityId, r.op, r.boardId)},
      {
        ('board', 'b1', 'upsert', 'b1'),
        ('page', 'p1', 'upsert', 'b1'),
        ('button', 'k1', 'upsert', 'b1'),
        ('sidebarButton', 's1', 'upsert', 'b1'),
      },
    );
    expect(await db.select(db.pictograms).get(), isNotEmpty,
        reason: 'banco de imagens preservado');
  });
}
