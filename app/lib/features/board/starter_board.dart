import 'package:uuid/uuid.dart';

import 'domain/entities/board.dart';
import 'domain/entities/board_button.dart';
import 'domain/entities/board_page.dart';
import 'domain/entities/sidebar_button.dart';
import 'domain/repositories/board_repository.dart';

// Prancha inicial de quem usa o app sem conta.
//
// PROVISÓRIA: o vocabulário definitivo será definido com o especialista.
// Para trocar o conteúdo, basta editar as listas abaixo. Cada botão é
// (texto, linha, coluna, pictograma em assets/image-bank/ ou null).

const _kTitle = 'Minha prancha';

const List<(String, int, int, String?)> _kConversa = [
  ('eu quero', 0, 0, 'pedindo'),
  ('sim', 0, 1, 'sim'),
  ('não', 0, 2, 'nao'),
  ('ajuda', 0, 3, 'ajudando'),
  ('comer', 1, 0, 'comendo'),
  ('beber', 1, 1, 'bebendo'),
  ('dormir', 1, 2, 'dormindo'),
  ('brincar', 1, 3, 'brincando'),
  ('mais', 2, 0, 'mais'),
  ('agora', 2, 1, 'agora'),
  ('depois', 2, 2, 'depois'),
  ('casa', 2, 3, 'casa'),
  ('bom', 3, 0, 'bom'),
  ('ruim', 3, 1, 'ruim'),
  ('tchau', 3, 2, 'acenando'),
];

const List<(String, int, int, String?)> _kComida = [
  ('comida', 0, 0, 'comida'),
  ('água', 0, 1, 'agua'),
  ('pão', 0, 2, 'pao'),
  ('pipoca', 0, 3, 'pipoca'),
  ('gostoso', 1, 0, 'gostoso'),
  ('quente', 1, 1, 'quente'),
  ('frio', 1, 2, 'frio'),
  ('mais', 1, 3, 'mais'),
];

/// Cria a prancha inicial pelo repositório e devolve o id dela.
Future<String> createStarterBoard(BoardRepository repository) async {
  const uuid = Uuid();
  final now = DateTime.now();
  final boardId = uuid.v4();
  final conversaId = uuid.v4();
  final comidaId = uuid.v4();

  await repository.saveBoard(
    Board(
      id: boardId,
      title: _kTitle,
      defaultLayoutRows: 4,
      defaultLayoutCols: 4,
      showActivityBar: true,
      showSidebar: true,
      createdAt: now,
      updatedAt: now,
    ),
  );

  Future<void> page(
    String id,
    String title,
    int order,
    List<(String, int, int, String?)> buttons, {
    int bgColor = 0xFFFFFFFF,
  }) async {
    await repository.savePage(
      BoardPage(
        id: id,
        boardId: boardId,
        title: title,
        sortOrder: order,
        bgColor: bgColor,
        createdAt: now,
        updatedAt: now,
      ),
    );
    for (final (text, row, col, picto) in buttons) {
      await repository.saveButton(
        BoardButton(
          id: uuid.v4(),
          pageId: id,
          subPageIndex: 0,
          row: row,
          col: col,
          textDisplay: text,
          imageRef: picto == null ? null : 'assets/image-bank/$picto.png',
          actionVocalize: true,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
  }

  await page(conversaId, 'Conversa', 0, _kConversa);
  // Último botão da primeira página leva à página de comida
  await repository.saveButton(
    BoardButton(
      id: uuid.v4(),
      pageId: conversaId,
      subPageIndex: 0,
      row: 3,
      col: 3,
      textDisplay: 'comida',
      imageRef: 'assets/image-bank/comida.png',
      actionVocalize: false,
      actionNavigateToPageId: comidaId,
      createdAt: now,
      updatedAt: now,
    ),
  );
  await page(comidaId, 'Comida', 1, _kComida, bgColor: 0xFFFFF9C4);

  await repository.saveSidebarButton(
    SidebarButton(
      id: uuid.v4(),
      boardId: boardId,
      sortOrder: 0,
      textDisplay: 'início',
      actionVocalize: false,
      actionNavigateToPageId: conversaId,
      createdAt: now,
      updatedAt: now,
    ),
  );
  return boardId;
}
