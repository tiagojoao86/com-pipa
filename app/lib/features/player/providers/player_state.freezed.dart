// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'player_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$PlayerState {
  Board? get board => throw _privateConstructorUsedError;
  List<Board> get allBoards => throw _privateConstructorUsedError;
  List<BoardPage> get pages => throw _privateConstructorUsedError;
  String? get currentPageId => throw _privateConstructorUsedError;
  int get currentSubPageIndex => throw _privateConstructorUsedError;
  List<BoardButton> get currentPageButtons =>
      throw _privateConstructorUsedError;
  List<SidebarButton> get sidebarButtons => throw _privateConstructorUsedError;
  List<BoardButton> get activityBarItems => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isEditMode => throw _privateConstructorUsedError;
  List<String> get selectedButtonIds => throw _privateConstructorUsedError;

  /// Create a copy of PlayerState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PlayerStateCopyWith<PlayerState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PlayerStateCopyWith<$Res> {
  factory $PlayerStateCopyWith(
    PlayerState value,
    $Res Function(PlayerState) then,
  ) = _$PlayerStateCopyWithImpl<$Res, PlayerState>;
  @useResult
  $Res call({
    Board? board,
    List<Board> allBoards,
    List<BoardPage> pages,
    String? currentPageId,
    int currentSubPageIndex,
    List<BoardButton> currentPageButtons,
    List<SidebarButton> sidebarButtons,
    List<BoardButton> activityBarItems,
    bool isLoading,
    bool isEditMode,
    List<String> selectedButtonIds,
  });

  $BoardCopyWith<$Res>? get board;
}

/// @nodoc
class _$PlayerStateCopyWithImpl<$Res, $Val extends PlayerState>
    implements $PlayerStateCopyWith<$Res> {
  _$PlayerStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PlayerState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? board = freezed,
    Object? allBoards = null,
    Object? pages = null,
    Object? currentPageId = freezed,
    Object? currentSubPageIndex = null,
    Object? currentPageButtons = null,
    Object? sidebarButtons = null,
    Object? activityBarItems = null,
    Object? isLoading = null,
    Object? isEditMode = null,
    Object? selectedButtonIds = null,
  }) {
    return _then(
      _value.copyWith(
            board: freezed == board
                ? _value.board
                : board // ignore: cast_nullable_to_non_nullable
                      as Board?,
            allBoards: null == allBoards
                ? _value.allBoards
                : allBoards // ignore: cast_nullable_to_non_nullable
                      as List<Board>,
            pages: null == pages
                ? _value.pages
                : pages // ignore: cast_nullable_to_non_nullable
                      as List<BoardPage>,
            currentPageId: freezed == currentPageId
                ? _value.currentPageId
                : currentPageId // ignore: cast_nullable_to_non_nullable
                      as String?,
            currentSubPageIndex: null == currentSubPageIndex
                ? _value.currentSubPageIndex
                : currentSubPageIndex // ignore: cast_nullable_to_non_nullable
                      as int,
            currentPageButtons: null == currentPageButtons
                ? _value.currentPageButtons
                : currentPageButtons // ignore: cast_nullable_to_non_nullable
                      as List<BoardButton>,
            sidebarButtons: null == sidebarButtons
                ? _value.sidebarButtons
                : sidebarButtons // ignore: cast_nullable_to_non_nullable
                      as List<SidebarButton>,
            activityBarItems: null == activityBarItems
                ? _value.activityBarItems
                : activityBarItems // ignore: cast_nullable_to_non_nullable
                      as List<BoardButton>,
            isLoading: null == isLoading
                ? _value.isLoading
                : isLoading // ignore: cast_nullable_to_non_nullable
                      as bool,
            isEditMode: null == isEditMode
                ? _value.isEditMode
                : isEditMode // ignore: cast_nullable_to_non_nullable
                      as bool,
            selectedButtonIds: null == selectedButtonIds
                ? _value.selectedButtonIds
                : selectedButtonIds // ignore: cast_nullable_to_non_nullable
                      as List<String>,
          )
          as $Val,
    );
  }

  /// Create a copy of PlayerState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BoardCopyWith<$Res>? get board {
    if (_value.board == null) {
      return null;
    }

    return $BoardCopyWith<$Res>(_value.board!, (value) {
      return _then(_value.copyWith(board: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$PlayerStateImplCopyWith<$Res>
    implements $PlayerStateCopyWith<$Res> {
  factory _$$PlayerStateImplCopyWith(
    _$PlayerStateImpl value,
    $Res Function(_$PlayerStateImpl) then,
  ) = __$$PlayerStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    Board? board,
    List<Board> allBoards,
    List<BoardPage> pages,
    String? currentPageId,
    int currentSubPageIndex,
    List<BoardButton> currentPageButtons,
    List<SidebarButton> sidebarButtons,
    List<BoardButton> activityBarItems,
    bool isLoading,
    bool isEditMode,
    List<String> selectedButtonIds,
  });

  @override
  $BoardCopyWith<$Res>? get board;
}

/// @nodoc
class __$$PlayerStateImplCopyWithImpl<$Res>
    extends _$PlayerStateCopyWithImpl<$Res, _$PlayerStateImpl>
    implements _$$PlayerStateImplCopyWith<$Res> {
  __$$PlayerStateImplCopyWithImpl(
    _$PlayerStateImpl _value,
    $Res Function(_$PlayerStateImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of PlayerState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? board = freezed,
    Object? allBoards = null,
    Object? pages = null,
    Object? currentPageId = freezed,
    Object? currentSubPageIndex = null,
    Object? currentPageButtons = null,
    Object? sidebarButtons = null,
    Object? activityBarItems = null,
    Object? isLoading = null,
    Object? isEditMode = null,
    Object? selectedButtonIds = null,
  }) {
    return _then(
      _$PlayerStateImpl(
        board: freezed == board
            ? _value.board
            : board // ignore: cast_nullable_to_non_nullable
                  as Board?,
        allBoards: null == allBoards
            ? _value._allBoards
            : allBoards // ignore: cast_nullable_to_non_nullable
                  as List<Board>,
        pages: null == pages
            ? _value._pages
            : pages // ignore: cast_nullable_to_non_nullable
                  as List<BoardPage>,
        currentPageId: freezed == currentPageId
            ? _value.currentPageId
            : currentPageId // ignore: cast_nullable_to_non_nullable
                  as String?,
        currentSubPageIndex: null == currentSubPageIndex
            ? _value.currentSubPageIndex
            : currentSubPageIndex // ignore: cast_nullable_to_non_nullable
                  as int,
        currentPageButtons: null == currentPageButtons
            ? _value._currentPageButtons
            : currentPageButtons // ignore: cast_nullable_to_non_nullable
                  as List<BoardButton>,
        sidebarButtons: null == sidebarButtons
            ? _value._sidebarButtons
            : sidebarButtons // ignore: cast_nullable_to_non_nullable
                  as List<SidebarButton>,
        activityBarItems: null == activityBarItems
            ? _value._activityBarItems
            : activityBarItems // ignore: cast_nullable_to_non_nullable
                  as List<BoardButton>,
        isLoading: null == isLoading
            ? _value.isLoading
            : isLoading // ignore: cast_nullable_to_non_nullable
                  as bool,
        isEditMode: null == isEditMode
            ? _value.isEditMode
            : isEditMode // ignore: cast_nullable_to_non_nullable
                  as bool,
        selectedButtonIds: null == selectedButtonIds
            ? _value._selectedButtonIds
            : selectedButtonIds // ignore: cast_nullable_to_non_nullable
                  as List<String>,
      ),
    );
  }
}

/// @nodoc

class _$PlayerStateImpl implements _PlayerState {
  const _$PlayerStateImpl({
    this.board,
    final List<Board> allBoards = const <Board>[],
    final List<BoardPage> pages = const <BoardPage>[],
    this.currentPageId,
    this.currentSubPageIndex = 0,
    final List<BoardButton> currentPageButtons = const <BoardButton>[],
    final List<SidebarButton> sidebarButtons = const <SidebarButton>[],
    final List<BoardButton> activityBarItems = const <BoardButton>[],
    this.isLoading = false,
    this.isEditMode = false,
    final List<String> selectedButtonIds = const <String>[],
  }) : _allBoards = allBoards,
       _pages = pages,
       _currentPageButtons = currentPageButtons,
       _sidebarButtons = sidebarButtons,
       _activityBarItems = activityBarItems,
       _selectedButtonIds = selectedButtonIds;

  @override
  final Board? board;
  final List<Board> _allBoards;
  @override
  @JsonKey()
  List<Board> get allBoards {
    if (_allBoards is EqualUnmodifiableListView) return _allBoards;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_allBoards);
  }

  final List<BoardPage> _pages;
  @override
  @JsonKey()
  List<BoardPage> get pages {
    if (_pages is EqualUnmodifiableListView) return _pages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_pages);
  }

  @override
  final String? currentPageId;
  @override
  @JsonKey()
  final int currentSubPageIndex;
  final List<BoardButton> _currentPageButtons;
  @override
  @JsonKey()
  List<BoardButton> get currentPageButtons {
    if (_currentPageButtons is EqualUnmodifiableListView)
      return _currentPageButtons;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_currentPageButtons);
  }

  final List<SidebarButton> _sidebarButtons;
  @override
  @JsonKey()
  List<SidebarButton> get sidebarButtons {
    if (_sidebarButtons is EqualUnmodifiableListView) return _sidebarButtons;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_sidebarButtons);
  }

  final List<BoardButton> _activityBarItems;
  @override
  @JsonKey()
  List<BoardButton> get activityBarItems {
    if (_activityBarItems is EqualUnmodifiableListView)
      return _activityBarItems;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_activityBarItems);
  }

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isEditMode;
  final List<String> _selectedButtonIds;
  @override
  @JsonKey()
  List<String> get selectedButtonIds {
    if (_selectedButtonIds is EqualUnmodifiableListView)
      return _selectedButtonIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_selectedButtonIds);
  }

  @override
  String toString() {
    return 'PlayerState(board: $board, allBoards: $allBoards, pages: $pages, currentPageId: $currentPageId, currentSubPageIndex: $currentSubPageIndex, currentPageButtons: $currentPageButtons, sidebarButtons: $sidebarButtons, activityBarItems: $activityBarItems, isLoading: $isLoading, isEditMode: $isEditMode, selectedButtonIds: $selectedButtonIds)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PlayerStateImpl &&
            (identical(other.board, board) || other.board == board) &&
            const DeepCollectionEquality().equals(
              other._allBoards,
              _allBoards,
            ) &&
            const DeepCollectionEquality().equals(other._pages, _pages) &&
            (identical(other.currentPageId, currentPageId) ||
                other.currentPageId == currentPageId) &&
            (identical(other.currentSubPageIndex, currentSubPageIndex) ||
                other.currentSubPageIndex == currentSubPageIndex) &&
            const DeepCollectionEquality().equals(
              other._currentPageButtons,
              _currentPageButtons,
            ) &&
            const DeepCollectionEquality().equals(
              other._sidebarButtons,
              _sidebarButtons,
            ) &&
            const DeepCollectionEquality().equals(
              other._activityBarItems,
              _activityBarItems,
            ) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isEditMode, isEditMode) ||
                other.isEditMode == isEditMode) &&
            const DeepCollectionEquality().equals(
              other._selectedButtonIds,
              _selectedButtonIds,
            ));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    board,
    const DeepCollectionEquality().hash(_allBoards),
    const DeepCollectionEquality().hash(_pages),
    currentPageId,
    currentSubPageIndex,
    const DeepCollectionEquality().hash(_currentPageButtons),
    const DeepCollectionEquality().hash(_sidebarButtons),
    const DeepCollectionEquality().hash(_activityBarItems),
    isLoading,
    isEditMode,
    const DeepCollectionEquality().hash(_selectedButtonIds),
  );

  /// Create a copy of PlayerState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PlayerStateImplCopyWith<_$PlayerStateImpl> get copyWith =>
      __$$PlayerStateImplCopyWithImpl<_$PlayerStateImpl>(this, _$identity);
}

abstract class _PlayerState implements PlayerState {
  const factory _PlayerState({
    final Board? board,
    final List<Board> allBoards,
    final List<BoardPage> pages,
    final String? currentPageId,
    final int currentSubPageIndex,
    final List<BoardButton> currentPageButtons,
    final List<SidebarButton> sidebarButtons,
    final List<BoardButton> activityBarItems,
    final bool isLoading,
    final bool isEditMode,
    final List<String> selectedButtonIds,
  }) = _$PlayerStateImpl;

  @override
  Board? get board;
  @override
  List<Board> get allBoards;
  @override
  List<BoardPage> get pages;
  @override
  String? get currentPageId;
  @override
  int get currentSubPageIndex;
  @override
  List<BoardButton> get currentPageButtons;
  @override
  List<SidebarButton> get sidebarButtons;
  @override
  List<BoardButton> get activityBarItems;
  @override
  bool get isLoading;
  @override
  bool get isEditMode;
  @override
  List<String> get selectedButtonIds;

  /// Create a copy of PlayerState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PlayerStateImplCopyWith<_$PlayerStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
