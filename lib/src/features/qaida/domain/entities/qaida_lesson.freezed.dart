// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'qaida_lesson.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QaidaLesson {
  String get lessonId;
  String get trackId;
  int get order;
  String get titleEn;
  String get titleBn;
  String? get subtitleBn;
  String? get subtitleEn;
  String? get ruleSummaryBn;
  String? get ruleSummaryEn;
  String get lessonType;
  int get gridColumns;
  List<QaidaItem> get items;

  /// Create a copy of QaidaLesson
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QaidaLessonCopyWith<QaidaLesson> get copyWith =>
      _$QaidaLessonCopyWithImpl<QaidaLesson>(this as QaidaLesson, _$identity);

  /// Serializes this QaidaLesson to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as QaidaLesson;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QaidaLesson &&
            (identical(other.lessonId, _this.lessonId) ||
                other.lessonId == _this.lessonId) &&
            (identical(other.trackId, _this.trackId) ||
                other.trackId == _this.trackId) &&
            (identical(other.order, _this.order) ||
                other.order == _this.order) &&
            (identical(other.titleEn, _this.titleEn) ||
                other.titleEn == _this.titleEn) &&
            (identical(other.titleBn, _this.titleBn) ||
                other.titleBn == _this.titleBn) &&
            (identical(other.subtitleBn, _this.subtitleBn) ||
                other.subtitleBn == _this.subtitleBn) &&
            (identical(other.subtitleEn, _this.subtitleEn) ||
                other.subtitleEn == _this.subtitleEn) &&
            (identical(other.ruleSummaryBn, _this.ruleSummaryBn) ||
                other.ruleSummaryBn == _this.ruleSummaryBn) &&
            (identical(other.ruleSummaryEn, _this.ruleSummaryEn) ||
                other.ruleSummaryEn == _this.ruleSummaryEn) &&
            (identical(other.lessonType, _this.lessonType) ||
                other.lessonType == _this.lessonType) &&
            (identical(other.gridColumns, _this.gridColumns) ||
                other.gridColumns == _this.gridColumns) &&
            const DeepCollectionEquality().equals(other.items, _this.items));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as QaidaLesson;
    return Object.hash(
        runtimeType,
        _this.lessonId,
        _this.trackId,
        _this.order,
        _this.titleEn,
        _this.titleBn,
        _this.subtitleBn,
        _this.subtitleEn,
        _this.ruleSummaryBn,
        _this.ruleSummaryEn,
        _this.lessonType,
        _this.gridColumns,
        const DeepCollectionEquality().hash(_this.items));
  }

  @override
  String toString() {
    final _this = this as QaidaLesson;
    return 'QaidaLesson(lessonId: ${_this.lessonId}, trackId: ${_this.trackId}, order: ${_this.order}, titleEn: ${_this.titleEn}, titleBn: ${_this.titleBn}, subtitleBn: ${_this.subtitleBn}, subtitleEn: ${_this.subtitleEn}, ruleSummaryBn: ${_this.ruleSummaryBn}, ruleSummaryEn: ${_this.ruleSummaryEn}, lessonType: ${_this.lessonType}, gridColumns: ${_this.gridColumns}, items: ${_this.items})';
  }
}

/// @nodoc
abstract mixin class $QaidaLessonCopyWith<$Res> {
  factory $QaidaLessonCopyWith(
          QaidaLesson value, $Res Function(QaidaLesson) _then) =
      _$QaidaLessonCopyWithImpl;
  @useResult
  $Res call(
      {String lessonId,
      String trackId,
      int order,
      String titleEn,
      String titleBn,
      String? subtitleBn,
      String? subtitleEn,
      String? ruleSummaryBn,
      String? ruleSummaryEn,
      String lessonType,
      int gridColumns,
      List<QaidaItem> items});
}

/// @nodoc
class _$QaidaLessonCopyWithImpl<$Res> implements $QaidaLessonCopyWith<$Res> {
  _$QaidaLessonCopyWithImpl(this._self, this._then);

  final QaidaLesson _self;
  final $Res Function(QaidaLesson) _then;

  /// Create a copy of QaidaLesson
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? lessonId = null,
    Object? trackId = null,
    Object? order = null,
    Object? titleEn = null,
    Object? titleBn = null,
    Object? subtitleBn = freezed,
    Object? subtitleEn = freezed,
    Object? ruleSummaryBn = freezed,
    Object? ruleSummaryEn = freezed,
    Object? lessonType = null,
    Object? gridColumns = null,
    Object? items = null,
  }) {
    return _then(QaidaLesson(
      lessonId: null == lessonId
          ? _self.lessonId
          : lessonId // ignore: cast_nullable_to_non_nullable
              as String,
      trackId: null == trackId
          ? _self.trackId
          : trackId // ignore: cast_nullable_to_non_nullable
              as String,
      order: null == order
          ? _self.order
          : order // ignore: cast_nullable_to_non_nullable
              as int,
      titleEn: null == titleEn
          ? _self.titleEn
          : titleEn // ignore: cast_nullable_to_non_nullable
              as String,
      titleBn: null == titleBn
          ? _self.titleBn
          : titleBn // ignore: cast_nullable_to_non_nullable
              as String,
      subtitleBn: freezed == subtitleBn
          ? _self.subtitleBn
          : subtitleBn // ignore: cast_nullable_to_non_nullable
              as String?,
      subtitleEn: freezed == subtitleEn
          ? _self.subtitleEn
          : subtitleEn // ignore: cast_nullable_to_non_nullable
              as String?,
      ruleSummaryBn: freezed == ruleSummaryBn
          ? _self.ruleSummaryBn
          : ruleSummaryBn // ignore: cast_nullable_to_non_nullable
              as String?,
      ruleSummaryEn: freezed == ruleSummaryEn
          ? _self.ruleSummaryEn
          : ruleSummaryEn // ignore: cast_nullable_to_non_nullable
              as String?,
      lessonType: null == lessonType
          ? _self.lessonType
          : lessonType // ignore: cast_nullable_to_non_nullable
              as String,
      gridColumns: null == gridColumns
          ? _self.gridColumns
          : gridColumns // ignore: cast_nullable_to_non_nullable
              as int,
      items: null == items
          ? _self.items
          : items // ignore: cast_nullable_to_non_nullable
              as List<QaidaItem>,
    ));
  }
}

/// Adds pattern-matching-related methods to [QaidaLesson].
extension QaidaLessonPatterns on QaidaLesson {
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
    TResult Function(_QaidaLesson value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaLesson() when $default != null:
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
    TResult Function(_QaidaLesson value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaLesson():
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
    TResult? Function(_QaidaLesson value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaLesson() when $default != null:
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
            String trackId,
            int order,
            String titleEn,
            String titleBn,
            String? subtitleBn,
            String? subtitleEn,
            String? ruleSummaryBn,
            String? ruleSummaryEn,
            String lessonType,
            int gridColumns,
            List<QaidaItem> items)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaLesson() when $default != null:
        return $default(
            _that.lessonId,
            _that.trackId,
            _that.order,
            _that.titleEn,
            _that.titleBn,
            _that.subtitleBn,
            _that.subtitleEn,
            _that.ruleSummaryBn,
            _that.ruleSummaryEn,
            _that.lessonType,
            _that.gridColumns,
            _that.items);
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
            String trackId,
            int order,
            String titleEn,
            String titleBn,
            String? subtitleBn,
            String? subtitleEn,
            String? ruleSummaryBn,
            String? ruleSummaryEn,
            String lessonType,
            int gridColumns,
            List<QaidaItem> items)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaLesson():
        return $default(
            _that.lessonId,
            _that.trackId,
            _that.order,
            _that.titleEn,
            _that.titleBn,
            _that.subtitleBn,
            _that.subtitleEn,
            _that.ruleSummaryBn,
            _that.ruleSummaryEn,
            _that.lessonType,
            _that.gridColumns,
            _that.items);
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
            String trackId,
            int order,
            String titleEn,
            String titleBn,
            String? subtitleBn,
            String? subtitleEn,
            String? ruleSummaryBn,
            String? ruleSummaryEn,
            String lessonType,
            int gridColumns,
            List<QaidaItem> items)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaLesson() when $default != null:
        return $default(
            _that.lessonId,
            _that.trackId,
            _that.order,
            _that.titleEn,
            _that.titleBn,
            _that.subtitleBn,
            _that.subtitleEn,
            _that.ruleSummaryBn,
            _that.ruleSummaryEn,
            _that.lessonType,
            _that.gridColumns,
            _that.items);
      case _:
        return null;
    }
  }
}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _QaidaLesson implements QaidaLesson {
  const _QaidaLesson(
      {required this.lessonId,
      required this.trackId,
      required this.order,
      required this.titleEn,
      required this.titleBn,
      this.subtitleBn,
      this.subtitleEn,
      this.ruleSummaryBn,
      this.ruleSummaryEn,
      this.lessonType = "alphabet_grid",
      this.gridColumns = 4,
      List<QaidaItem> items = const []})
      : _items = items;
  factory _QaidaLesson.fromJson(Map<String, dynamic> json) =>
      _$QaidaLessonFromJson(json);

  @override
  final String lessonId;
  @override
  final String trackId;
  @override
  final int order;
  @override
  final String titleEn;
  @override
  final String titleBn;
  @override
  final String? subtitleBn;
  @override
  final String? subtitleEn;
  @override
  final String? ruleSummaryBn;
  @override
  final String? ruleSummaryEn;
  @override
  @JsonKey()
  final String lessonType;
  @override
  @JsonKey()
  final int gridColumns;
  final List<QaidaItem> _items;
  @override
  @JsonKey()
  List<QaidaItem> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  /// Create a copy of QaidaLesson
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$QaidaLessonCopyWith<_QaidaLesson> get copyWith =>
      __$QaidaLessonCopyWithImpl<_QaidaLesson>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$QaidaLessonToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _QaidaLesson &&
            (identical(other.lessonId, lessonId) ||
                other.lessonId == lessonId) &&
            (identical(other.trackId, trackId) || other.trackId == trackId) &&
            (identical(other.order, order) || other.order == order) &&
            (identical(other.titleEn, titleEn) || other.titleEn == titleEn) &&
            (identical(other.titleBn, titleBn) || other.titleBn == titleBn) &&
            (identical(other.subtitleBn, subtitleBn) ||
                other.subtitleBn == subtitleBn) &&
            (identical(other.subtitleEn, subtitleEn) ||
                other.subtitleEn == subtitleEn) &&
            (identical(other.ruleSummaryBn, ruleSummaryBn) ||
                other.ruleSummaryBn == ruleSummaryBn) &&
            (identical(other.ruleSummaryEn, ruleSummaryEn) ||
                other.ruleSummaryEn == ruleSummaryEn) &&
            (identical(other.lessonType, lessonType) ||
                other.lessonType == lessonType) &&
            (identical(other.gridColumns, gridColumns) ||
                other.gridColumns == gridColumns) &&
            const DeepCollectionEquality().equals(other.items, _items));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        lessonId,
        trackId,
        order,
        titleEn,
        titleBn,
        subtitleBn,
        subtitleEn,
        ruleSummaryBn,
        ruleSummaryEn,
        lessonType,
        gridColumns,
        const DeepCollectionEquality().hash(_items));
  }

  @override
  String toString() {
    return 'QaidaLesson(lessonId: $lessonId, trackId: $trackId, order: $order, titleEn: $titleEn, titleBn: $titleBn, subtitleBn: $subtitleBn, subtitleEn: $subtitleEn, ruleSummaryBn: $ruleSummaryBn, ruleSummaryEn: $ruleSummaryEn, lessonType: $lessonType, gridColumns: $gridColumns, items: $items)';
  }
}

/// @nodoc
abstract mixin class _$QaidaLessonCopyWith<$Res>
    implements $QaidaLessonCopyWith<$Res> {
  factory _$QaidaLessonCopyWith(
          _QaidaLesson value, $Res Function(_QaidaLesson) _then) =
      __$QaidaLessonCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String lessonId,
      String trackId,
      int order,
      String titleEn,
      String titleBn,
      String? subtitleBn,
      String? subtitleEn,
      String? ruleSummaryBn,
      String? ruleSummaryEn,
      String lessonType,
      int gridColumns,
      List<QaidaItem> items});
}

/// @nodoc
class __$QaidaLessonCopyWithImpl<$Res> implements _$QaidaLessonCopyWith<$Res> {
  __$QaidaLessonCopyWithImpl(this._self, this._then);

  final _QaidaLesson _self;
  final $Res Function(_QaidaLesson) _then;

  /// Create a copy of QaidaLesson
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? lessonId = null,
    Object? trackId = null,
    Object? order = null,
    Object? titleEn = null,
    Object? titleBn = null,
    Object? subtitleBn = freezed,
    Object? subtitleEn = freezed,
    Object? ruleSummaryBn = freezed,
    Object? ruleSummaryEn = freezed,
    Object? lessonType = null,
    Object? gridColumns = null,
    Object? items = null,
  }) {
    return _then(_QaidaLesson(
      lessonId: null == lessonId
          ? _self.lessonId
          : lessonId // ignore: cast_nullable_to_non_nullable
              as String,
      trackId: null == trackId
          ? _self.trackId
          : trackId // ignore: cast_nullable_to_non_nullable
              as String,
      order: null == order
          ? _self.order
          : order // ignore: cast_nullable_to_non_nullable
              as int,
      titleEn: null == titleEn
          ? _self.titleEn
          : titleEn // ignore: cast_nullable_to_non_nullable
              as String,
      titleBn: null == titleBn
          ? _self.titleBn
          : titleBn // ignore: cast_nullable_to_non_nullable
              as String,
      subtitleBn: freezed == subtitleBn
          ? _self.subtitleBn
          : subtitleBn // ignore: cast_nullable_to_non_nullable
              as String?,
      subtitleEn: freezed == subtitleEn
          ? _self.subtitleEn
          : subtitleEn // ignore: cast_nullable_to_non_nullable
              as String?,
      ruleSummaryBn: freezed == ruleSummaryBn
          ? _self.ruleSummaryBn
          : ruleSummaryBn // ignore: cast_nullable_to_non_nullable
              as String?,
      ruleSummaryEn: freezed == ruleSummaryEn
          ? _self.ruleSummaryEn
          : ruleSummaryEn // ignore: cast_nullable_to_non_nullable
              as String?,
      lessonType: null == lessonType
          ? _self.lessonType
          : lessonType // ignore: cast_nullable_to_non_nullable
              as String,
      gridColumns: null == gridColumns
          ? _self.gridColumns
          : gridColumns // ignore: cast_nullable_to_non_nullable
              as int,
      items: null == items
          ? _self._items
          : items // ignore: cast_nullable_to_non_nullable
              as List<QaidaItem>,
    ));
  }
}

// dart format on
