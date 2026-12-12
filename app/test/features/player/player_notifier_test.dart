import 'dart:ffi';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pipa/core/database/app_database.dart';
import 'package:pipa/core/services/tts_service.dart';
import 'package:pipa/features/board/data/datasources/board_local_datasource.dart';
import 'package:pipa/features/board/data/repositories/board_repository_impl.dart';
import 'package:pipa/features/board/domain/entities/board.dart';
import 'package:pipa/features/board/domain/entities/board_button.dart';
import 'package:pipa/features/board/domain/entities/board_page.dart';
import 'package:pipa/features/board/domain/repositories/board_repository.dart';
import 'package:pipa/features/player/providers/player_providers.dart';
import 'package:sqlite3/open.dart';

class _FakeTts extends TtsService {
  final spoken = <String>[];

  @override
  Future<void> speak(String text) async => spoken.add(text);
}

/// Arrastar e soltar no editor: mover para uma posição vazia, trocar com o
/// botão do destino (também entre sub-páginas) e excluir vários (Delete).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    if (Platform.isLinux) {
      open.overrideFor(
        OperatingSystem.linux,
        () => DynamicLibrary.open('libsqlite3.so.0'),
      );
    }
  });

  late AppDatabase db;
  late BoardRepository repo;
  late PlayerNotifier notifier;
  final now = DateTime(2026, 12, 6);

  BoardButton button(String id, int sub, int row, int col) => BoardButton(
    id: id,
    pageId: 'p1',
    subPageIndex: sub,
    row: row,
    col: col,
    textDisplay: id,
    actionVocalize: true,
    createdAt: now,
    updatedAt: now,
  );

  /// Texto do botão em cada posição: 'sub:linha:coluna' → texto.
  Future<Map<String, String>> layout() async => {
    for (final b in await repo.getButtonsForPage('p1'))
      '${b.subPageIndex}:${b.row}:${b.col}': b.textDisplay,
  };

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = BoardRepositoryImpl(BoardLocalDatasource(db));
    await repo.saveBoard(
      Board(
        id: 'b1',
        title: 'Teste',
        defaultLayoutRows: 3,
        defaultLayoutCols: 3,
        showActivityBar: true,
        showSidebar: false,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await repo.savePage(
      BoardPage(
        id: 'p1',
        boardId: 'b1',
        title: 'Página',
        sortOrder: 0,
        bgColor: 0xFFFFFFFF,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await repo.saveButton(button('sim', 0, 0, 0));
    await repo.saveButton(button('não', 0, 0, 1));
    await repo.saveButton(button('grande', 1, 0, 0));

    notifier = PlayerNotifier(repo, TtsService());
    while (notifier.state.isLoading || notifier.state.board == null) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  });

  tearDown(() async {
    notifier.dispose();
    await db.close();
  });

  BoardButton current(String id) =>
      notifier.state.currentPageButtons.firstWhere((b) => b.id == id);

  test('soltar numa posição vazia move o botão', () async {
    await notifier.moveButton(current('sim'), subPageIndex: 0, row: 2, col: 2);

    expect(await layout(), {'0:2:2': 'sim', '0:0:1': 'não', '1:0:0': 'grande'});
  });

  test('soltar em cima de outro botão troca os dois de lugar', () async {
    await notifier.moveButton(current('sim'), subPageIndex: 0, row: 0, col: 1);

    expect(await layout(), {'0:0:1': 'sim', '0:0:0': 'não', '1:0:0': 'grande'});
  });

  test('troca também entre sub-páginas', () async {
    await notifier.moveButton(current('não'), subPageIndex: 1, row: 0, col: 0);

    expect(await layout(), {'0:0:0': 'sim', '1:0:0': 'não', '0:0:1': 'grande'});
  });

  test('soltar no mesmo lugar não muda nada', () async {
    await db.delete(db.outbox).go();
    await notifier.moveButton(current('sim'), subPageIndex: 0, row: 0, col: 0);

    expect(await db.select(db.outbox).get(), isEmpty);
  });

  test('excluir vários de uma vez limpa a seleção', () async {
    notifier.toggleEditMode();
    notifier.toggleButtonSelection('sim');
    notifier.toggleButtonSelection('não');

    await notifier.deleteButtons(notifier.state.selectedButtonIds);

    expect(await layout(), {'1:0:0': 'grande'});
    expect(notifier.state.selectedButtonIds, isEmpty);
  });

  test('no portal só abre a prancha depois do primeiro sync', () async {
    final waiting = PlayerNotifier(repo, TtsService(), waitForSync: true);
    addTearDown(waiting.dispose);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(waiting.state.isLoading, isTrue);
    expect(waiting.state.board, isNull);

    await waiting.start();
    expect(waiting.state.isLoading, isFalse);
    expect(waiting.state.board?.id, 'b1');
  });

  test('conjugação: fala só o verbo e a frase fica "eu comi"', () async {
    final tts = _FakeTts();
    final player = PlayerNotifier(repo, tts);
    addTearDown(player.dispose);
    while (player.state.board == null) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    final comer = button('comer', 0, 1, 0).copyWith(conjugateVerb: true);
    await repo.saveButton(comer);
    expect(
      (await repo.getButtonsForPage(
        'p1',
      )).firstWhere((b) => b.id == 'comer').conjugateVerb,
      isTrue,
    );

    await player.onButtonTap(button('eu', 0, 2, 0));
    expect(player.lastPhraseWord, 'eu');
    await player.onConjugationSelected(comer, display: 'comi', spoken: 'comi');

    expect(tts.spoken, ['eu', 'comi']);
    expect(player.state.activityBarItems.map((b) => b.textDisplay), [
      'eu',
      'comi',
    ]);
  });

  test('opções de conjugação da prancha ficam salvas', () async {
    await notifier.updateBoardSettings(useTu: true, conjugationLongPress: true);
    final board = await repo.getBoardById('b1');
    expect(board?.useTu, isTrue);
    expect(board?.conjugationLongPress, isTrue);
  });
}
