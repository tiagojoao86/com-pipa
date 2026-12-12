import 'package:freezed_annotation/freezed_annotation.dart';

part 'board_button.freezed.dart';

@freezed
class BoardButton with _$BoardButton {
  const factory BoardButton({
    required String id,
    required String pageId,
    required int subPageIndex,
    required int row,
    required int col,
    required String textDisplay,
    String? textTts,
    String? imageRef,
    int? bgColor,
    int? borderColor,
    required bool actionVocalize,
    String? actionNavigateToPageId,
    @Default(false) bool conjugateVerb,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _BoardButton;
}
