import 'package:freezed_annotation/freezed_annotation.dart';

part 'board_page.freezed.dart';

@freezed
class BoardPage with _$BoardPage {
  const factory BoardPage({
    required String id,
    required String boardId,
    required String title,
    required int sortOrder,
    required int bgColor,
    String? coverImageRef,
    int? layoutRows,
    int? layoutCols,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _BoardPage;
}
