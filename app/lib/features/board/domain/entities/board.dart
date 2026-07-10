import 'package:freezed_annotation/freezed_annotation.dart';

part 'board.freezed.dart';

@freezed
class Board with _$Board {
  const factory Board({
    required String id,
    required String title,
    required int defaultLayoutRows,
    required int defaultLayoutCols,
    required bool showActivityBar,
    required bool showSidebar,
    @Default(4) int sidebarRows,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Board;
}
