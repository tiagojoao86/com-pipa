import 'package:freezed_annotation/freezed_annotation.dart';

part 'board.freezed.dart';

/// Papel da conta logada na prancha (definido pelo servidor).
enum BoardRole {
  owner,
  editor,
  viewer;

  static BoardRole parse(String? value) => switch (value) {
    'EDITOR' => BoardRole.editor,
    'VIEWER' => BoardRole.viewer,
    _ => BoardRole.owner,
  };

  String get apiName => name.toUpperCase();

  String get label => switch (this) {
    BoardRole.owner => 'Dono',
    BoardRole.editor => 'Editor',
    BoardRole.viewer => 'Leitor',
  };
}

@freezed
class Board with _$Board {
  const Board._();

  const factory Board({
    required String id,
    required String title,
    required int defaultLayoutRows,
    required int defaultLayoutCols,
    required bool showActivityBar,
    required bool showSidebar,
    @Default(4) int sidebarRows,
    @Default(false) bool useTu,
    @Default(false) bool conjugationLongPress,
    @Default(BoardRole.owner) BoardRole role,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Board;

  bool get canEdit => role != BoardRole.viewer;
  bool get isOwner => role == BoardRole.owner;
}
