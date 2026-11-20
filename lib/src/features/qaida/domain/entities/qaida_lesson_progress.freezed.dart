// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'qaida_lesson_progress.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QaidaLessonProgress {
  String get lessonId;
  List<String> get completedItemIds;
  int get quizBestScore;
  int get stars;
  List<String> get weakItemIds;
  int get updatedAt;

  /// Create a copy of QaidaLessonProgress
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QaidaLessonProgressCopyWith<QaidaLessonProgress> get copyWith =>
      _$QaidaLessonProgressCopyWithImpl<QaidaLessonProgress>(
          this as QaidaLessonProgress, _$identity);

  /// Serializes this QaidaLessonProgress to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as QaidaLessonProgress;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QaidaLessonProgress &&
            (identical(other.lessonId, _this.lessonId) ||
                other.lessonId == _this.lessonId) &&
            const DeepCollectionEquality()
                .equals(other.completedItemIds, _this.completedItemIds) &&
            (identical(other.quizBestScore, _this.quizBestScore) ||
                other.quizBestScore == _this.quizBestScore) &&
            (identical(other.stars, _this.stars) ||
                other.stars == _this.stars) &&
            const DeepCollectionEquality()
                .equals(other.weakItemIds, _this.weakItemIds) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as QaidaLessonProgress;
    return Object.hash(
        runtimeType,
        _this.lessonId,
        const DeepCollectionEquality().hash(_this.completedItemIds),
        _this.quizBestScore,
        _this.stars,
        const DeepCollectionEquality().hash(_this.weakItemIds),
        _this.updatedAt);
  }

  @override
  String toString() {
    final _this = this as QaidaLessonProgress;
    return 'QaidaLessonProgress(lessonId: ${_this.lessonId}, completedItemIds: ${_this.completedItemIds}, quizBestScore: ${_this.quizBestScore}, stars: ${_this.stars}, weakItemIds: ${_this.weakItemIds}, updatedAt: ${_this.updatedAt})';
  }
}

/// @nodoc
abstract mixin class $QaidaLessonProgressCopyWith<$Res> {
  factory $QaidaLessonProgressCopyWith(
          QaidaLessonProgress value, $Res Function(QaidaLessonProgress) _then) =
      _$QaidaLessonProgressCopyWithImpl;
  @useResult
  $Res call(
      {String lessonId,
      List<String> completedItemIds,
      int quizBestScore,
      int stars,
      List<String> weakItemIds,
      int updatedAt});
}

/// @nodoc
class _$QaidaLessonProgressCopyWithImpl<$Res>
    implements $QaidaLessonProgressCopyWith<$Res> {
  _$QaidaLessonProgressCopyWithImpl(this._self, this._then);

  final QaidaLessonProgress _self;
  final $Res Function(QaidaLessonProgress) _then;

  /// Create a copy of QaidaLessonProgress
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? lessonId = null,
    Object? completedItemIds = null,
    Object? quizBestScore = null,
    Object? stars = null,
    Object? weakItemIds = null,
    Object? updatedAt = null,
  }) {
    return _then(QaidaLessonProgress(
      lessonId: null == lessonId
          ? _self.lessonId
          : lessonId // ignore: cast_nullable_to_non_nullable
              as String,
      completedItemIds: null == completedItemIds
          ? _self.completedItemIds
          : completedItemIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      quizBestScore: null == quizBestScore
          ? _self.quizBestScore
          : quizBestScore // ignore: cast_nullable_to_non_nullable
              as int,
      stars: null == stars
          ? _self.stars
          : stars // ignore: cast_nullable_to_non_nullable
              as int,
      weakItemIds: null == weakItemIds
          ? _self.weakItemIds
          : weakItemIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      updatedAt: null == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [QaidaLessonProgress].
extension QaidaLessonProgressPatterns on QaidaLessonProgress {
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
    TResult Function(_QaidaLessonProgress value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaLessonProgress() when $default != null:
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
    TResult Function(_QaidaLessonProgress value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaLessonProgress():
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
    TResult? Function(_QaidaLessonProgress value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaLessonProgress() when $default != null:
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
            String lessonId,
            List<String> completedItemIds,
            int quizBestScore,
            int stars,
            List<String> weakItemIds,
            int updatedAt)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaLessonProgress() when $default != null:
        return $default(
            _that.lessonId,
            _that.completedItemIds,
            _that.quizBestScore,
            _that.stars,
            _that.weakItemIds,
            _that.updatedAt);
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
            String lessonId,
            List<String> completedItemIds,
            int quizBestScore,
            int stars,
            List<String> weakItemIds,
            int updatedAt)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaLessonProgress():
        return $default(
            _that.lessonId,
            _that.completedItemIds,
            _that.quizBestScore,
            _that.stars,
            _that.weakItemIds,
            _that.updatedAt);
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
            String lessonId,
            List<String> completedItemIds,
            int quizBestScore,
            int stars,
            List<String> weakItemIds,
            int updatedAt)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaLessonProgress() when $default != null:
        return $default(
            _that.lessonId,
            _that.completedItemIds,
            _that.quizBestScore,
            _that.stars,
            _that.weakItemIds,
            _that.updatedAt);
      case _:
        return null;
    }
  }
}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _QaidaLessonProgress implements QaidaLessonProgress {
  const _QaidaLessonProgress(
      {required this.lessonId,
      List<String> completedItemIds = const [],
      this.quizBestScore = 0,
      this.stars = 0,
      List<String> weakItemIds = const [],
      required this.updatedAt})
      : _completedItemIds = completedItemIds,
        _weakItemIds = weakItemIds;
  factory _QaidaLessonProgress.fromJson(Map<String, dynamic> json) =>
      _$QaidaLessonProgressFromJson(json);

  @override
  final String lessonId;
  final List<String> _completedItemIds;
  @override
  @JsonKey()
  List<String> get completedItemIds {
    if (_completedItemIds is EqualUnmodifiableListView)
      return _completedItemIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_completedItemIds);
  }

  @override
  @JsonKey()
  final int quizBestScore;
  @override
  @JsonKey()
  final int stars;
  final List<String> _weakItemIds;
  @override
  @JsonKey()
  List<String> get weakItemIds {
    if (_weakItemIds is EqualUnmodifiableListView) return _weakItemIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_weakItemIds);
  }

  @override
  final int updatedAt;

  /// Create a copy of QaidaLessonProgress
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$QaidaLessonProgressCopyWith<_QaidaLessonProgress> get copyWith =>
      __$QaidaLessonProgressCopyWithImpl<_QaidaLessonProgress>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$QaidaLessonProgressToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _QaidaLessonProgress &&
            (identical(other.lessonId, lessonId) ||
                other.lessonId == lessonId) &&
            const DeepCollectionEquality()
                .equals(other.completedItemIds, _completedItemIds) &&
            (identical(other.quizBestScore, quizBestScore) ||
                other.quizBestScore == quizBestScore) &&
            (identical(other.stars, stars) || other.stars == stars) &&
            const DeepCollectionEquality()
                .equals(other.weakItemIds, _weakItemIds) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        lessonId,
        const DeepCollectionEquality().hash(_completedItemIds),
        quizBestScore,
        stars,
        const DeepCollectionEquality().hash(_weakItemIds),
        updatedAt);
  }

  @override
  String toString() {
    return 'QaidaLessonProgress(lessonId: $lessonId, completedItemIds: $completedItemIds, quizBestScore: $quizBestScore, stars: $stars, weakItemIds: $weakItemIds, updatedAt: $updatedAt)';
  }
}

/// @nodoc
abstract mixin class _$QaidaLessonProgressCopyWith<$Res>
    implements $QaidaLessonProgressCopyWith<$Res> {
  factory _$QaidaLessonProgressCopyWith(_QaidaLessonProgress value,
          $Res Function(_QaidaLessonProgress) _then) =
      __$QaidaLessonProgressCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String lessonId,
      List<String> completedItemIds,
      int quizBestScore,
      int stars,
      List<String> weakItemIds,
      int updatedAt});
}

/// @nodoc
class __$QaidaLessonProgressCopyWithImpl<$Res>
    implements _$QaidaLessonProgressCopyWith<$Res> {
  __$QaidaLessonProgressCopyWithImpl(this._self, this._then);

  final _QaidaLessonProgress _self;
  final $Res Function(_QaidaLessonProgress) _then;

  /// Create a copy of QaidaLessonProgress
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? lessonId = null,
    Object? completedItemIds = null,
    Object? quizBestScore = null,
    Object? stars = null,
    Object? weakItemIds = null,
    Object? updatedAt = null,
  }) {
    return _then(_QaidaLessonProgress(
      lessonId: null == lessonId
          ? _self.lessonId
          : lessonId // ignore: cast_nullable_to_non_nullable
              as String,
      completedItemIds: null == completedItemIds
          ? _self._completedItemIds
          : completedItemIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      quizBestScore: null == quizBestScore
          ? _self.quizBestScore
          : quizBestScore // ignore: cast_nullable_to_non_nullable
              as int,
      stars: null == stars
          ? _self.stars
          : stars // ignore: cast_nullable_to_non_nullable
              as int,
      weakItemIds: null == weakItemIds
          ? _self._weakItemIds
          : weakItemIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      updatedAt: null == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

// dart format on
