// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'qaida_home_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QaidaHomeState {
  bool get isLoading;
  List<QaidaTrack> get tracks;
  String get selectedTrackId;
  List<QaidaLesson> get lessons;
  Map<String, QaidaLessonProgress> get progressMap;
  String? get lastLessonId;
  int get overallCompletedItems;
  int get overallTotalItems;
  double get overallMasteryPercent;
  String? get errorMessage;

  /// Create a copy of QaidaHomeState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QaidaHomeStateCopyWith<QaidaHomeState> get copyWith =>
      _$QaidaHomeStateCopyWithImpl<QaidaHomeState>(
          this as QaidaHomeState, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as QaidaHomeState;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QaidaHomeState &&
            (identical(other.isLoading, _this.isLoading) ||
                other.isLoading == _this.isLoading) &&
            const DeepCollectionEquality().equals(other.tracks, _this.tracks) &&
            (identical(other.selectedTrackId, _this.selectedTrackId) ||
                other.selectedTrackId == _this.selectedTrackId) &&
            const DeepCollectionEquality()
                .equals(other.lessons, _this.lessons) &&
            const DeepCollectionEquality()
                .equals(other.progressMap, _this.progressMap) &&
            (identical(other.lastLessonId, _this.lastLessonId) ||
                other.lastLessonId == _this.lastLessonId) &&
            (identical(
                    other.overallCompletedItems, _this.overallCompletedItems) ||
                other.overallCompletedItems == _this.overallCompletedItems) &&
            (identical(other.overallTotalItems, _this.overallTotalItems) ||
                other.overallTotalItems == _this.overallTotalItems) &&
            (identical(
                    other.overallMasteryPercent, _this.overallMasteryPercent) ||
                other.overallMasteryPercent == _this.overallMasteryPercent) &&
            (identical(other.errorMessage, _this.errorMessage) ||
                other.errorMessage == _this.errorMessage));
  }

  @override
  int get hashCode {
    final _this = this as QaidaHomeState;
    return Object.hash(
        runtimeType,
        _this.isLoading,
        const DeepCollectionEquality().hash(_this.tracks),
        _this.selectedTrackId,
        const DeepCollectionEquality().hash(_this.lessons),
        const DeepCollectionEquality().hash(_this.progressMap),
        _this.lastLessonId,
        _this.overallCompletedItems,
        _this.overallTotalItems,
        _this.overallMasteryPercent,
        _this.errorMessage);
  }

  @override
  String toString() {
    final _this = this as QaidaHomeState;
    return 'QaidaHomeState(isLoading: ${_this.isLoading}, tracks: ${_this.tracks}, selectedTrackId: ${_this.selectedTrackId}, lessons: ${_this.lessons}, progressMap: ${_this.progressMap}, lastLessonId: ${_this.lastLessonId}, overallCompletedItems: ${_this.overallCompletedItems}, overallTotalItems: ${_this.overallTotalItems}, overallMasteryPercent: ${_this.overallMasteryPercent}, errorMessage: ${_this.errorMessage})';
  }
}

/// @nodoc
abstract mixin class $QaidaHomeStateCopyWith<$Res> {
  factory $QaidaHomeStateCopyWith(
          QaidaHomeState value, $Res Function(QaidaHomeState) _then) =
      _$QaidaHomeStateCopyWithImpl;
  @useResult
  $Res call(
      {bool isLoading,
      List<QaidaTrack> tracks,
      String selectedTrackId,
      List<QaidaLesson> lessons,
      Map<String, QaidaLessonProgress> progressMap,
      String? lastLessonId,
      int overallCompletedItems,
      int overallTotalItems,
      double overallMasteryPercent,
      String? errorMessage});
}

/// @nodoc
class _$QaidaHomeStateCopyWithImpl<$Res>
    implements $QaidaHomeStateCopyWith<$Res> {
  _$QaidaHomeStateCopyWithImpl(this._self, this._then);

  final QaidaHomeState _self;
  final $Res Function(QaidaHomeState) _then;

  /// Create a copy of QaidaHomeState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? tracks = null,
    Object? selectedTrackId = null,
    Object? lessons = null,
    Object? progressMap = null,
    Object? lastLessonId = freezed,
    Object? overallCompletedItems = null,
    Object? overallTotalItems = null,
    Object? overallMasteryPercent = null,
    Object? errorMessage = freezed,
  }) {
    return _then(QaidaHomeState(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      tracks: null == tracks
          ? _self.tracks
          : tracks // ignore: cast_nullable_to_non_nullable
              as List<QaidaTrack>,
      selectedTrackId: null == selectedTrackId
          ? _self.selectedTrackId
          : selectedTrackId // ignore: cast_nullable_to_non_nullable
              as String,
      lessons: null == lessons
          ? _self.lessons
          : lessons // ignore: cast_nullable_to_non_nullable
              as List<QaidaLesson>,
      progressMap: null == progressMap
          ? _self.progressMap
          : progressMap // ignore: cast_nullable_to_non_nullable
              as Map<String, QaidaLessonProgress>,
      lastLessonId: freezed == lastLessonId
          ? _self.lastLessonId
          : lastLessonId // ignore: cast_nullable_to_non_nullable
              as String?,
      overallCompletedItems: null == overallCompletedItems
          ? _self.overallCompletedItems
          : overallCompletedItems // ignore: cast_nullable_to_non_nullable
              as int,
      overallTotalItems: null == overallTotalItems
          ? _self.overallTotalItems
          : overallTotalItems // ignore: cast_nullable_to_non_nullable
              as int,
      overallMasteryPercent: null == overallMasteryPercent
          ? _self.overallMasteryPercent
          : overallMasteryPercent // ignore: cast_nullable_to_non_nullable
              as double,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [QaidaHomeState].
extension QaidaHomeStatePatterns on QaidaHomeState {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_QaidaHomeState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaHomeState() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_QaidaHomeState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaHomeState():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_QaidaHomeState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaHomeState() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            bool isLoading,
            List<QaidaTrack> tracks,
            String selectedTrackId,
            List<QaidaLesson> lessons,
            Map<String, QaidaLessonProgress> progressMap,
            String? lastLessonId,
            int overallCompletedItems,
            int overallTotalItems,
            double overallMasteryPercent,
            String? errorMessage)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaHomeState() when $default != null:
        return $default(
            _that.isLoading,
            _that.tracks,
            _that.selectedTrackId,
            _that.lessons,
            _that.progressMap,
            _that.lastLessonId,
            _that.overallCompletedItems,
            _that.overallTotalItems,
            _that.overallMasteryPercent,
            _that.errorMessage);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            bool isLoading,
            List<QaidaTrack> tracks,
            String selectedTrackId,
            List<QaidaLesson> lessons,
            Map<String, QaidaLessonProgress> progressMap,
            String? lastLessonId,
            int overallCompletedItems,
            int overallTotalItems,
            double overallMasteryPercent,
            String? errorMessage)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaHomeState():
        return $default(
            _that.isLoading,
            _that.tracks,
            _that.selectedTrackId,
            _that.lessons,
            _that.progressMap,
            _that.lastLessonId,
            _that.overallCompletedItems,
            _that.overallTotalItems,
            _that.overallMasteryPercent,
            _that.errorMessage);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            bool isLoading,
            List<QaidaTrack> tracks,
            String selectedTrackId,
            List<QaidaLesson> lessons,
            Map<String, QaidaLessonProgress> progressMap,
            String? lastLessonId,
            int overallCompletedItems,
            int overallTotalItems,
            double overallMasteryPercent,
            String? errorMessage)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaHomeState() when $default != null:
        return $default(
            _that.isLoading,
            _that.tracks,
            _that.selectedTrackId,
            _that.lessons,
            _that.progressMap,
            _that.lastLessonId,
            _that.overallCompletedItems,
            _that.overallTotalItems,
            _that.overallMasteryPercent,
            _that.errorMessage);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _QaidaHomeState implements QaidaHomeState {
  const _QaidaHomeState(
      {this.isLoading = true,
      List<QaidaTrack> tracks = const [],
      this.selectedTrackId = "noorani",
      List<QaidaLesson> lessons = const [],
      Map<String, QaidaLessonProgress> progressMap = const {},
      this.lastLessonId,
      this.overallCompletedItems = 0,
      this.overallTotalItems = 0,
      this.overallMasteryPercent = 0.0,
      this.errorMessage})
      : _tracks = tracks,
        _lessons = lessons,
        _progressMap = progressMap;

  @override
  @JsonKey()
  final bool isLoading;
  final List<QaidaTrack> _tracks;
  @override
  @JsonKey()
  List<QaidaTrack> get tracks {
    if (_tracks is EqualUnmodifiableListView) return _tracks;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tracks);
  }

  @override
  @JsonKey()
  final String selectedTrackId;
  final List<QaidaLesson> _lessons;
  @override
  @JsonKey()
  List<QaidaLesson> get lessons {
    if (_lessons is EqualUnmodifiableListView) return _lessons;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_lessons);
  }

  final Map<String, QaidaLessonProgress> _progressMap;
  @override
  @JsonKey()
  Map<String, QaidaLessonProgress> get progressMap {
    if (_progressMap is EqualUnmodifiableMapView) return _progressMap;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_progressMap);
  }

  @override
  final String? lastLessonId;
  @override
  @JsonKey()
  final int overallCompletedItems;
  @override
  @JsonKey()
  final int overallTotalItems;
  @override
  @JsonKey()
  final double overallMasteryPercent;
  @override
  final String? errorMessage;

  /// Create a copy of QaidaHomeState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$QaidaHomeStateCopyWith<_QaidaHomeState> get copyWith =>
      __$QaidaHomeStateCopyWithImpl<_QaidaHomeState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _QaidaHomeState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            const DeepCollectionEquality().equals(other.tracks, _tracks) &&
            (identical(other.selectedTrackId, selectedTrackId) ||
                other.selectedTrackId == selectedTrackId) &&
            const DeepCollectionEquality().equals(other.lessons, _lessons) &&
            const DeepCollectionEquality()
                .equals(other.progressMap, _progressMap) &&
            (identical(other.lastLessonId, lastLessonId) ||
                other.lastLessonId == lastLessonId) &&
            (identical(other.overallCompletedItems, overallCompletedItems) ||
                other.overallCompletedItems == overallCompletedItems) &&
            (identical(other.overallTotalItems, overallTotalItems) ||
                other.overallTotalItems == overallTotalItems) &&
            (identical(other.overallMasteryPercent, overallMasteryPercent) ||
                other.overallMasteryPercent == overallMasteryPercent) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        isLoading,
        const DeepCollectionEquality().hash(_tracks),
        selectedTrackId,
        const DeepCollectionEquality().hash(_lessons),
        const DeepCollectionEquality().hash(_progressMap),
        lastLessonId,
        overallCompletedItems,
        overallTotalItems,
        overallMasteryPercent,
        errorMessage);
  }

  @override
  String toString() {
    return 'QaidaHomeState(isLoading: $isLoading, tracks: $tracks, selectedTrackId: $selectedTrackId, lessons: $lessons, progressMap: $progressMap, lastLessonId: $lastLessonId, overallCompletedItems: $overallCompletedItems, overallTotalItems: $overallTotalItems, overallMasteryPercent: $overallMasteryPercent, errorMessage: $errorMessage)';
  }
}

/// @nodoc
abstract mixin class _$QaidaHomeStateCopyWith<$Res>
    implements $QaidaHomeStateCopyWith<$Res> {
  factory _$QaidaHomeStateCopyWith(
          _QaidaHomeState value, $Res Function(_QaidaHomeState) _then) =
      __$QaidaHomeStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      List<QaidaTrack> tracks,
      String selectedTrackId,
      List<QaidaLesson> lessons,
      Map<String, QaidaLessonProgress> progressMap,
      String? lastLessonId,
      int overallCompletedItems,
      int overallTotalItems,
      double overallMasteryPercent,
      String? errorMessage});
}

/// @nodoc
class __$QaidaHomeStateCopyWithImpl<$Res>
    implements _$QaidaHomeStateCopyWith<$Res> {
  __$QaidaHomeStateCopyWithImpl(this._self, this._then);

  final _QaidaHomeState _self;
  final $Res Function(_QaidaHomeState) _then;

  /// Create a copy of QaidaHomeState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isLoading = null,
    Object? tracks = null,
    Object? selectedTrackId = null,
    Object? lessons = null,
    Object? progressMap = null,
    Object? lastLessonId = freezed,
    Object? overallCompletedItems = null,
    Object? overallTotalItems = null,
    Object? overallMasteryPercent = null,
    Object? errorMessage = freezed,
  }) {
    return _then(_QaidaHomeState(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      tracks: null == tracks
          ? _self._tracks
          : tracks // ignore: cast_nullable_to_non_nullable
              as List<QaidaTrack>,
      selectedTrackId: null == selectedTrackId
          ? _self.selectedTrackId
          : selectedTrackId // ignore: cast_nullable_to_non_nullable
              as String,
      lessons: null == lessons
          ? _self._lessons
          : lessons // ignore: cast_nullable_to_non_nullable
              as List<QaidaLesson>,
      progressMap: null == progressMap
          ? _self._progressMap
          : progressMap // ignore: cast_nullable_to_non_nullable
              as Map<String, QaidaLessonProgress>,
      lastLessonId: freezed == lastLessonId
          ? _self.lastLessonId
          : lastLessonId // ignore: cast_nullable_to_non_nullable
              as String?,
      overallCompletedItems: null == overallCompletedItems
          ? _self.overallCompletedItems
          : overallCompletedItems // ignore: cast_nullable_to_non_nullable
              as int,
      overallTotalItems: null == overallTotalItems
          ? _self.overallTotalItems
          : overallTotalItems // ignore: cast_nullable_to_non_nullable
              as int,
      overallMasteryPercent: null == overallMasteryPercent
          ? _self.overallMasteryPercent
          : overallMasteryPercent // ignore: cast_nullable_to_non_nullable
              as double,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
