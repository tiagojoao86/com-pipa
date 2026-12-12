import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';
import 'seeders/pictogram_seeds.dart';
import 'tables/boards_table.dart';
import 'tables/buttons_table.dart';
import 'tables/pages_table.dart';
import 'tables/pictograms_table.dart';
import 'tables/sidebar_buttons_table.dart';
import 'tables/sync_tables.dart';
import '../platform.dart';

part 'app_database.g.dart';

const _uuid = Uuid();

@DriftDatabase(
  tables: [
    Boards,
    Pages,
    Buttons,
    SidebarButtons,
    Pictograms,
    Outbox,
    SyncMeta,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
    onCreate: (Migrator m) async {
      await m.createAll();
      await _seedPictograms();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.createTable(pictograms);
        await _seedPictograms();
      }
      if (from < 3) {
        await m.addColumn(boards, boards.sidebarRows);
      }
      if (from < 4) {
        await m.addColumn(boards, boards.role);
        await m.createTable(outbox);
        await m.createTable(syncMeta);
        await _enqueueExistingContent();
      }
      if (from < 5) {
        await m.addColumn(boards, boards.useTu);
        await m.addColumn(boards, boards.conjugationLongPress);
        await m.addColumn(buttons, buttons.conjugateVerb);
      }
    },
  );

  Future<void> _seedPictograms() async {
    await batch((b) {
      b.insertAll(
        pictograms,
        kPictogramSeeds.map(
          (s) => PictogramsCompanion.insert(
            id: _uuid.v4(),
            slug: s.$1,
            label: s.$2,
            category: s.$3,
            assetPath: s.$4,
            synonyms: Value(s.$5),
          ),
        ),
      );
    });
  }

  /// Conteúdo criado antes do sync próprio entra na fila: no primeiro sync
  /// após o login, as pranchas do tablet passam a pertencer à conta.
  Future<void> _enqueueExistingContent() async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await customStatement('''
      insert or replace into outbox (entity, entity_id, op, board_id, seq, queued_at)
      select 'board', id, 'upsert', id, 0, $now from boards
      union all select 'page', id, 'upsert', board_id, 0, $now from pages
      union all select 'button', b.id, 'upsert', p.board_id, 0, $now
        from buttons b join pages p on p.id = b.page_id
      union all select 'sidebarButton', id, 'upsert', board_id, 0, $now from sidebar_buttons
    ''');
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(
      // No portal, um banco por conta (ver portalAccountId)
      name: portalAccountId == null ? 'pipa_db' : 'pipa_db_$portalAccountId',
      // Versão web: SQLite em WebAssembly, num worker (arquivos em app/web/)
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  }
}
