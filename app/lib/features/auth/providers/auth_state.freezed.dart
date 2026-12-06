// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$AuthState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() loading,
    required TResult Function() unauthenticated,
    required TResult Function() guest,
    required TResult Function(String email) needsNickname,
    required TResult Function(String email, String nickname) authenticated,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? loading,
    TResult? Function()? unauthenticated,
    TResult? Function()? guest,
    TResult? Function(String email)? needsNickname,
    TResult? Function(String email, String nickname)? authenticated,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? loading,
    TResult Function()? unauthenticated,
    TResult Function()? guest,
    TResult Function(String email)? needsNickname,
    TResult Function(String email, String nickname)? authenticated,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(AuthLoading value) loading,
    required TResult Function(AuthUnauthenticated value) unauthenticated,
    required TResult Function(AuthGuest value) guest,
    required TResult Function(AuthNeedsNickname value) needsNickname,
    required TResult Function(AuthAuthenticated value) authenticated,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(AuthLoading value)? loading,
    TResult? Function(AuthUnauthenticated value)? unauthenticated,
    TResult? Function(AuthGuest value)? guest,
    TResult? Function(AuthNeedsNickname value)? needsNickname,
    TResult? Function(AuthAuthenticated value)? authenticated,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(AuthLoading value)? loading,
    TResult Function(AuthUnauthenticated value)? unauthenticated,
    TResult Function(AuthGuest value)? guest,
    TResult Function(AuthNeedsNickname value)? needsNickname,
    TResult Function(AuthAuthenticated value)? authenticated,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AuthStateCopyWith<$Res> {
  factory $AuthStateCopyWith(AuthState value, $Res Function(AuthState) then) =
      _$AuthStateCopyWithImpl<$Res, AuthState>;
}

/// @nodoc
class _$AuthStateCopyWithImpl<$Res, $Val extends AuthState>
    implements $AuthStateCopyWith<$Res> {
  _$AuthStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$AuthLoadingImplCopyWith<$Res> {
  factory _$$AuthLoadingImplCopyWith(
    _$AuthLoadingImpl value,
    $Res Function(_$AuthLoadingImpl) then,
  ) = __$$AuthLoadingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$AuthLoadingImplCopyWithImpl<$Res>
    extends _$AuthStateCopyWithImpl<$Res, _$AuthLoadingImpl>
    implements _$$AuthLoadingImplCopyWith<$Res> {
  __$$AuthLoadingImplCopyWithImpl(
    _$AuthLoadingImpl _value,
    $Res Function(_$AuthLoadingImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$AuthLoadingImpl implements AuthLoading {
  const _$AuthLoadingImpl();

  @override
  String toString() {
    return 'AuthState.loading()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$AuthLoadingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() loading,
    required TResult Function() unauthenticated,
    required TResult Function() guest,
    required TResult Function(String email) needsNickname,
    required TResult Function(String email, String nickname) authenticated,
  }) {
    return loading();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? loading,
    TResult? Function()? unauthenticated,
    TResult? Function()? guest,
    TResult? Function(String email)? needsNickname,
    TResult? Function(String email, String nickname)? authenticated,
  }) {
    return loading?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? loading,
    TResult Function()? unauthenticated,
    TResult Function()? guest,
    TResult Function(String email)? needsNickname,
    TResult Function(String email, String nickname)? authenticated,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(AuthLoading value) loading,
    required TResult Function(AuthUnauthenticated value) unauthenticated,
    required TResult Function(AuthGuest value) guest,
    required TResult Function(AuthNeedsNickname value) needsNickname,
    required TResult Function(AuthAuthenticated value) authenticated,
  }) {
    return loading(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(AuthLoading value)? loading,
    TResult? Function(AuthUnauthenticated value)? unauthenticated,
    TResult? Function(AuthGuest value)? guest,
    TResult? Function(AuthNeedsNickname value)? needsNickname,
    TResult? Function(AuthAuthenticated value)? authenticated,
  }) {
    return loading?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(AuthLoading value)? loading,
    TResult Function(AuthUnauthenticated value)? unauthenticated,
    TResult Function(AuthGuest value)? guest,
    TResult Function(AuthNeedsNickname value)? needsNickname,
    TResult Function(AuthAuthenticated value)? authenticated,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(this);
    }
    return orElse();
  }
}

abstract class AuthLoading implements AuthState {
  const factory AuthLoading() = _$AuthLoadingImpl;
}

/// @nodoc
abstract class _$$AuthUnauthenticatedImplCopyWith<$Res> {
  factory _$$AuthUnauthenticatedImplCopyWith(
    _$AuthUnauthenticatedImpl value,
    $Res Function(_$AuthUnauthenticatedImpl) then,
  ) = __$$AuthUnauthenticatedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$AuthUnauthenticatedImplCopyWithImpl<$Res>
    extends _$AuthStateCopyWithImpl<$Res, _$AuthUnauthenticatedImpl>
    implements _$$AuthUnauthenticatedImplCopyWith<$Res> {
  __$$AuthUnauthenticatedImplCopyWithImpl(
    _$AuthUnauthenticatedImpl _value,
    $Res Function(_$AuthUnauthenticatedImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$AuthUnauthenticatedImpl implements AuthUnauthenticated {
  const _$AuthUnauthenticatedImpl();

  @override
  String toString() {
    return 'AuthState.unauthenticated()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthUnauthenticatedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() loading,
    required TResult Function() unauthenticated,
    required TResult Function() guest,
    required TResult Function(String email) needsNickname,
    required TResult Function(String email, String nickname) authenticated,
  }) {
    return unauthenticated();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? loading,
    TResult? Function()? unauthenticated,
    TResult? Function()? guest,
    TResult? Function(String email)? needsNickname,
    TResult? Function(String email, String nickname)? authenticated,
  }) {
    return unauthenticated?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? loading,
    TResult Function()? unauthenticated,
    TResult Function()? guest,
    TResult Function(String email)? needsNickname,
    TResult Function(String email, String nickname)? authenticated,
    required TResult orElse(),
  }) {
    if (unauthenticated != null) {
      return unauthenticated();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(AuthLoading value) loading,
    required TResult Function(AuthUnauthenticated value) unauthenticated,
    required TResult Function(AuthGuest value) guest,
    required TResult Function(AuthNeedsNickname value) needsNickname,
    required TResult Function(AuthAuthenticated value) authenticated,
  }) {
    return unauthenticated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(AuthLoading value)? loading,
    TResult? Function(AuthUnauthenticated value)? unauthenticated,
    TResult? Function(AuthGuest value)? guest,
    TResult? Function(AuthNeedsNickname value)? needsNickname,
    TResult? Function(AuthAuthenticated value)? authenticated,
  }) {
    return unauthenticated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(AuthLoading value)? loading,
    TResult Function(AuthUnauthenticated value)? unauthenticated,
    TResult Function(AuthGuest value)? guest,
    TResult Function(AuthNeedsNickname value)? needsNickname,
    TResult Function(AuthAuthenticated value)? authenticated,
    required TResult orElse(),
  }) {
    if (unauthenticated != null) {
      return unauthenticated(this);
    }
    return orElse();
  }
}

abstract class AuthUnauthenticated implements AuthState {
  const factory AuthUnauthenticated() = _$AuthUnauthenticatedImpl;
}

/// @nodoc
abstract class _$$AuthGuestImplCopyWith<$Res> {
  factory _$$AuthGuestImplCopyWith(
    _$AuthGuestImpl value,
    $Res Function(_$AuthGuestImpl) then,
  ) = __$$AuthGuestImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$AuthGuestImplCopyWithImpl<$Res>
    extends _$AuthStateCopyWithImpl<$Res, _$AuthGuestImpl>
    implements _$$AuthGuestImplCopyWith<$Res> {
  __$$AuthGuestImplCopyWithImpl(
    _$AuthGuestImpl _value,
    $Res Function(_$AuthGuestImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$AuthGuestImpl implements AuthGuest {
  const _$AuthGuestImpl();

  @override
  String toString() {
    return 'AuthState.guest()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$AuthGuestImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() loading,
    required TResult Function() unauthenticated,
    required TResult Function() guest,
    required TResult Function(String email) needsNickname,
    required TResult Function(String email, String nickname) authenticated,
  }) {
    return guest();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? loading,
    TResult? Function()? unauthenticated,
    TResult? Function()? guest,
    TResult? Function(String email)? needsNickname,
    TResult? Function(String email, String nickname)? authenticated,
  }) {
    return guest?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? loading,
    TResult Function()? unauthenticated,
    TResult Function()? guest,
    TResult Function(String email)? needsNickname,
    TResult Function(String email, String nickname)? authenticated,
    required TResult orElse(),
  }) {
    if (guest != null) {
      return guest();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(AuthLoading value) loading,
    required TResult Function(AuthUnauthenticated value) unauthenticated,
    required TResult Function(AuthGuest value) guest,
    required TResult Function(AuthNeedsNickname value) needsNickname,
    required TResult Function(AuthAuthenticated value) authenticated,
  }) {
    return guest(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(AuthLoading value)? loading,
    TResult? Function(AuthUnauthenticated value)? unauthenticated,
    TResult? Function(AuthGuest value)? guest,
    TResult? Function(AuthNeedsNickname value)? needsNickname,
    TResult? Function(AuthAuthenticated value)? authenticated,
  }) {
    return guest?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(AuthLoading value)? loading,
    TResult Function(AuthUnauthenticated value)? unauthenticated,
    TResult Function(AuthGuest value)? guest,
    TResult Function(AuthNeedsNickname value)? needsNickname,
    TResult Function(AuthAuthenticated value)? authenticated,
    required TResult orElse(),
  }) {
    if (guest != null) {
      return guest(this);
    }
    return orElse();
  }
}

abstract class AuthGuest implements AuthState {
  const factory AuthGuest() = _$AuthGuestImpl;
}

/// @nodoc
abstract class _$$AuthNeedsNicknameImplCopyWith<$Res> {
  factory _$$AuthNeedsNicknameImplCopyWith(
    _$AuthNeedsNicknameImpl value,
    $Res Function(_$AuthNeedsNicknameImpl) then,
  ) = __$$AuthNeedsNicknameImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String email});
}

/// @nodoc
class __$$AuthNeedsNicknameImplCopyWithImpl<$Res>
    extends _$AuthStateCopyWithImpl<$Res, _$AuthNeedsNicknameImpl>
    implements _$$AuthNeedsNicknameImplCopyWith<$Res> {
  __$$AuthNeedsNicknameImplCopyWithImpl(
    _$AuthNeedsNicknameImpl _value,
    $Res Function(_$AuthNeedsNicknameImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? email = null}) {
    return _then(
      _$AuthNeedsNicknameImpl(
        null == email
            ? _value.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

class _$AuthNeedsNicknameImpl implements AuthNeedsNickname {
  const _$AuthNeedsNicknameImpl(this.email);

  @override
  final String email;

  @override
  String toString() {
    return 'AuthState.needsNickname(email: $email)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthNeedsNicknameImpl &&
            (identical(other.email, email) || other.email == email));
  }

  @override
  int get hashCode => Object.hash(runtimeType, email);

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthNeedsNicknameImplCopyWith<_$AuthNeedsNicknameImpl> get copyWith =>
      __$$AuthNeedsNicknameImplCopyWithImpl<_$AuthNeedsNicknameImpl>(
        this,
        _$identity,
      );

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() loading,
    required TResult Function() unauthenticated,
    required TResult Function() guest,
    required TResult Function(String email) needsNickname,
    required TResult Function(String email, String nickname) authenticated,
  }) {
    return needsNickname(email);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? loading,
    TResult? Function()? unauthenticated,
    TResult? Function()? guest,
    TResult? Function(String email)? needsNickname,
    TResult? Function(String email, String nickname)? authenticated,
  }) {
    return needsNickname?.call(email);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? loading,
    TResult Function()? unauthenticated,
    TResult Function()? guest,
    TResult Function(String email)? needsNickname,
    TResult Function(String email, String nickname)? authenticated,
    required TResult orElse(),
  }) {
    if (needsNickname != null) {
      return needsNickname(email);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(AuthLoading value) loading,
    required TResult Function(AuthUnauthenticated value) unauthenticated,
    required TResult Function(AuthGuest value) guest,
    required TResult Function(AuthNeedsNickname value) needsNickname,
    required TResult Function(AuthAuthenticated value) authenticated,
  }) {
    return needsNickname(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(AuthLoading value)? loading,
    TResult? Function(AuthUnauthenticated value)? unauthenticated,
    TResult? Function(AuthGuest value)? guest,
    TResult? Function(AuthNeedsNickname value)? needsNickname,
    TResult? Function(AuthAuthenticated value)? authenticated,
  }) {
    return needsNickname?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(AuthLoading value)? loading,
    TResult Function(AuthUnauthenticated value)? unauthenticated,
    TResult Function(AuthGuest value)? guest,
    TResult Function(AuthNeedsNickname value)? needsNickname,
    TResult Function(AuthAuthenticated value)? authenticated,
    required TResult orElse(),
  }) {
    if (needsNickname != null) {
      return needsNickname(this);
    }
    return orElse();
  }
}

abstract class AuthNeedsNickname implements AuthState {
  const factory AuthNeedsNickname(final String email) = _$AuthNeedsNicknameImpl;

  String get email;

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AuthNeedsNicknameImplCopyWith<_$AuthNeedsNicknameImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$AuthAuthenticatedImplCopyWith<$Res> {
  factory _$$AuthAuthenticatedImplCopyWith(
    _$AuthAuthenticatedImpl value,
    $Res Function(_$AuthAuthenticatedImpl) then,
  ) = __$$AuthAuthenticatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String email, String nickname});
}

/// @nodoc
class __$$AuthAuthenticatedImplCopyWithImpl<$Res>
    extends _$AuthStateCopyWithImpl<$Res, _$AuthAuthenticatedImpl>
    implements _$$AuthAuthenticatedImplCopyWith<$Res> {
  __$$AuthAuthenticatedImplCopyWithImpl(
    _$AuthAuthenticatedImpl _value,
    $Res Function(_$AuthAuthenticatedImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? email = null, Object? nickname = null}) {
    return _then(
      _$AuthAuthenticatedImpl(
        email: null == email
            ? _value.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String,
        nickname: null == nickname
            ? _value.nickname
            : nickname // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

class _$AuthAuthenticatedImpl implements AuthAuthenticated {
  const _$AuthAuthenticatedImpl({required this.email, required this.nickname});

  @override
  final String email;
  @override
  final String nickname;

  @override
  String toString() {
    return 'AuthState.authenticated(email: $email, nickname: $nickname)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthAuthenticatedImpl &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.nickname, nickname) ||
                other.nickname == nickname));
  }

  @override
  int get hashCode => Object.hash(runtimeType, email, nickname);

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthAuthenticatedImplCopyWith<_$AuthAuthenticatedImpl> get copyWith =>
      __$$AuthAuthenticatedImplCopyWithImpl<_$AuthAuthenticatedImpl>(
        this,
        _$identity,
      );

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() loading,
    required TResult Function() unauthenticated,
    required TResult Function() guest,
    required TResult Function(String email) needsNickname,
    required TResult Function(String email, String nickname) authenticated,
  }) {
    return authenticated(email, nickname);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? loading,
    TResult? Function()? unauthenticated,
    TResult? Function()? guest,
    TResult? Function(String email)? needsNickname,
    TResult? Function(String email, String nickname)? authenticated,
  }) {
    return authenticated?.call(email, nickname);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? loading,
    TResult Function()? unauthenticated,
    TResult Function()? guest,
    TResult Function(String email)? needsNickname,
    TResult Function(String email, String nickname)? authenticated,
    required TResult orElse(),
  }) {
    if (authenticated != null) {
      return authenticated(email, nickname);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(AuthLoading value) loading,
    required TResult Function(AuthUnauthenticated value) unauthenticated,
    required TResult Function(AuthGuest value) guest,
    required TResult Function(AuthNeedsNickname value) needsNickname,
    required TResult Function(AuthAuthenticated value) authenticated,
  }) {
    return authenticated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(AuthLoading value)? loading,
    TResult? Function(AuthUnauthenticated value)? unauthenticated,
    TResult? Function(AuthGuest value)? guest,
    TResult? Function(AuthNeedsNickname value)? needsNickname,
    TResult? Function(AuthAuthenticated value)? authenticated,
  }) {
    return authenticated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(AuthLoading value)? loading,
    TResult Function(AuthUnauthenticated value)? unauthenticated,
    TResult Function(AuthGuest value)? guest,
    TResult Function(AuthNeedsNickname value)? needsNickname,
    TResult Function(AuthAuthenticated value)? authenticated,
    required TResult orElse(),
  }) {
    if (authenticated != null) {
      return authenticated(this);
    }
    return orElse();
  }
}

abstract class AuthAuthenticated implements AuthState {
  const factory AuthAuthenticated({
    required final String email,
    required final String nickname,
  }) = _$AuthAuthenticatedImpl;

  String get email;
  String get nickname;

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AuthAuthenticatedImplCopyWith<_$AuthAuthenticatedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
