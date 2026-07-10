import 'package:freezed_annotation/freezed_annotation.dart';

part 'sidebar_button.freezed.dart';

@freezed
class SidebarButton with _$SidebarButton {
  const factory SidebarButton({
    required String id,
    required String boardId,
    required int sortOrder,
    required String textDisplay,
    String? textTts,
    String? imageRef,
    int? bgColor,
    int? borderColor,
    required bool actionVocalize,
    String? actionNavigateToPageId,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _SidebarButton;
}
