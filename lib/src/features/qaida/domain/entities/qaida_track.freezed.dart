// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'qaida_track.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QaidaTrack {
  String get trackId;
  String get titleBn;
  String get titleEn;
  String? get descriptionBn;
  String? get descriptionEn;
  int get totalLessons;
  List<String> get lessonFileNames;

  /// Create a copy of QaidaTrack
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QaidaTrackCopyWith<QaidaTrack> get copyWith =>
      _$QaidaTrackCopyWithImpl<QaidaTrack>(this as QaidaTrack, _$identity);

  /// Serializes this QaidaTrack to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as QaidaTrack;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QaidaTrack &&
            (identical(other.trackId, _this.trackId) ||
                other.trackId == _this.trackId) &&
            (identical(other.titleBn, _this.titleBn) ||
                other.titleBn == _this.titleBn) &&
            (identical(other.titleEn, _this.titleEn) ||
                other.titleEn == _this.titleEn) &&
            (identical(other.descriptionBn, _this.descriptionBn) ||
                other.descriptionBn == _this.descriptionBn) &&
            (identical(other.descriptionEn, _this.descriptionEn) ||
                other.descriptionEn == _this.descriptionEn) &&
            (identical(other.totalLessons, _this.totalLessons) ||
                other.totalLessons == _this.totalLessons) &&
            const DeepCollectionEquality()
                .equals(other.lessonFileNames, _this.lessonFileNames));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as QaidaTrack;
    return Object.hash(
        runtimeType,
        _this.trackId,
        _this.titleBn,
        _this.titleEn,
        _this.descriptionBn,
        _this.descriptionEn,
        _this.totalLessons,
        const DeepCollectionEquality().hash(_this.lessonFileNames));
  }

  @override
  String toString() {
    final _this = this as QaidaTrack;
    return 'QaidaTrack(trackId: ${_this.trackId}, titleBn: ${_this.titleBn}, titleEn: ${_this.titleEn}, descriptionBn: ${_this.descriptionBn}, descriptionEn: ${_this.descriptionEn}, totalLessons: ${_this.totalLessons}, lessonFileNames: ${_this.lessonFileNames})';
  }
}

/// @nodoc
abstract mixin class $QaidaTrackCopyWith<$Res> {
  factory $QaidaTrackCopyWith(
          QaidaTrack value, $Res Function(QaidaTrack) _then) =
      _$QaidaTrackCopyWithImpl;
  @useResult
  $Res call(
      {String trackId,
      String titleBn,
      String titleEn,
      String? descriptionBn,
      String? descriptionEn,
      int totalLessons,
      List<String> lessonFileNames});
}

/// @nodoc
class _$QaidaTrackCopyWithImpl<$Res> implements $QaidaTrackCopyWith<$Res> {
  _$QaidaTrackCopyWithImpl(this._self, this._then);

  final QaidaTrack _self;
  final $Res Function(QaidaTrack) _then;

  /// Create a copy of QaidaTrack
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? trackId = null,
    Object? titleBn = null,
    Object? titleEn = null,
    Object? descriptionBn = freezed,
    Object? descriptionEn = freezed,
    Object? totalLessons = null,
    Object? lessonFileNames = null,
  }) {
    return _then(QaidaTrack(
      trackId: null == trackId
          ? _self.trackId
          : trackId // ignore: cast_nullable_to_non_nullable
              as String,
      titleBn: null == titleBn
          ? _self.titleBn
          : titleBn // ignore: cast_nullable_to_non_nullable
              as String,
      titleEn: null == titleEn
          ? _self.titleEn
          : titleEn // ignore: cast_nullable_to_non_nullable
              as String,
      descriptionBn: freezed == descriptionBn
          ? _self.descriptionBn
          : descriptionBn // ignore: cast_nullable_to_non_nullable
              as String?,
      descriptionEn: freezed == descriptionEn
          ? _self.descriptionEn
          : descriptionEn // ignore: cast_nullable_to_non_nullable
              as String?,
      totalLessons: null == totalLessons
          ? _self.totalLessons
          : totalLessons // ignore: cast_nullable_to_non_nullable
              as int,
      lessonFileNames: null == lessonFileNames
          ? _self.lessonFileNames
          : lessonFileNames // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// Adds pattern-matching-related methods to [QaidaTrack].
extension QaidaTrackPatterns on QaidaTrack {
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
    TResult Function(_QaidaTrack value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaTrack() when $default != null:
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
    TResult Function(_QaidaTrack value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaTrack():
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
    TResult? Function(_QaidaTrack value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaTrack() when $default != null:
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
            String trackId,
            String titleBn,
            String titleEn,
            String? descriptionBn,
            String? descriptionEn,
            int totalLessons,
            List<String> lessonFileNames)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaTrack() when $default != null:
        return $default(
            _that.trackId,
            _that.titleBn,
            _that.titleEn,
            _that.descriptionBn,
            _that.descriptionEn,
            _that.totalLessons,
            _that.lessonFileNames);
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
            String trackId,
            String titleBn,
            String titleEn,
            String? descriptionBn,
            String? descriptionEn,
            int totalLessons,
            List<String> lessonFileNames)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaTrack():
        return $default(
            _that.trackId,
            _that.titleBn,
            _that.titleEn,
            _that.descriptionBn,
            _that.descriptionEn,
            _that.totalLessons,
            _that.lessonFileNames);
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
            String trackId,
            String titleBn,
            String titleEn,
            String? descriptionBn,
            String? descriptionEn,
            int totalLessons,
            List<String> lessonFileNames)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaTrack() when $default != null:
        return $default(
            _that.trackId,
            _that.titleBn,
            _that.titleEn,
            _that.descriptionBn,
            _that.descriptionEn,
            _that.totalLessons,
            _that.lessonFileNames);
      case _:
        return null;
    }
  }
}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _QaidaTrack implements QaidaTrack {
  const _QaidaTrack(
      {required this.trackId,
      required this.titleBn,
      required this.titleEn,
      this.descriptionBn,
      this.descriptionEn,
      this.totalLessons = 0,
      List<String> lessonFileNames = const []})
      : _lessonFileNames = lessonFileNames;
  factory _QaidaTrack.fromJson(Map<String, dynamic> json) =>
      _$QaidaTrackFromJson(json);

  @override
  final String trackId;
  @override
  final String titleBn;
  @override
  final String titleEn;
  @override
  final String? descriptionBn;
  @override
  final String? descriptionEn;
  @override
  @JsonKey()
  final int totalLessons;
  final List<String> _lessonFileNames;
  @override
  @JsonKey()
  List<String> get lessonFileNames {
    if (_lessonFileNames is EqualUnmodifiableListView) return _lessonFileNames;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_lessonFileNames);
  }

  /// Create a copy of QaidaTrack
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$QaidaTrackCopyWith<_QaidaTrack> get copyWith =>
      __$QaidaTrackCopyWithImpl<_QaidaTrack>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$QaidaTrackToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _QaidaTrack &&
            (identical(other.trackId, trackId) || other.trackId == trackId) &&
            (identical(other.titleBn, titleBn) || other.titleBn == titleBn) &&
            (identical(other.titleEn, titleEn) || other.titleEn == titleEn) &&
            (identical(other.descriptionBn, descriptionBn) ||
                other.descriptionBn == descriptionBn) &&
            (identical(other.descriptionEn, descriptionEn) ||
                other.descriptionEn == descriptionEn) &&
            (identical(other.totalLessons, totalLessons) ||
                other.totalLessons == totalLessons) &&
            const DeepCollectionEquality()
                .equals(other.lessonFileNames, _lessonFileNames));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        trackId,
        titleBn,
        titleEn,
        descriptionBn,
        descriptionEn,
        totalLessons,
        const DeepCollectionEquality().hash(_lessonFileNames));
  }

  @override
  String toString() {
    return 'QaidaTrack(trackId: $trackId, titleBn: $titleBn, titleEn: $titleEn, descriptionBn: $descriptionBn, descriptionEn: $descriptionEn, totalLessons: $totalLessons, lessonFileNames: $lessonFileNames)';
  }
}

/// @nodoc
abstract mixin class _$QaidaTrackCopyWith<$Res>
    implements $QaidaTrackCopyWith<$Res> {
  factory _$QaidaTrackCopyWith(
          _QaidaTrack value, $Res Function(_QaidaTrack) _then) =
      __$QaidaTrackCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String trackId,
      String titleBn,
      String titleEn,
      String? descriptionBn,
      String? descriptionEn,
      int totalLessons,
      List<String> lessonFileNames});
}

/// @nodoc
class __$QaidaTrackCopyWithImpl<$Res> implements _$QaidaTrackCopyWith<$Res> {
  __$QaidaTrackCopyWithImpl(this._self, this._then);

  final _QaidaTrack _self;
  final $Res Function(_QaidaTrack) _then;

  /// Create a copy of QaidaTrack
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? trackId = null,
    Object? titleBn = null,
    Object? titleEn = null,
    Object? descriptionBn = freezed,
    Object? descriptionEn = freezed,
    Object? totalLessons = null,
    Object? lessonFileNames = null,
  }) {
    return _then(_QaidaTrack(
      trackId: null == trackId
          ? _self.trackId
          : trackId // ignore: cast_nullable_to_non_nullable
              as String,
      titleBn: null == titleBn
          ? _self.titleBn
          : titleBn // ignore: cast_nullable_to_non_nullable
              as String,
      titleEn: null == titleEn
          ? _self.titleEn
          : titleEn // ignore: cast_nullable_to_non_nullable
              as String,
      descriptionBn: freezed == descriptionBn
          ? _self.descriptionBn
          : descriptionBn // ignore: cast_nullable_to_non_nullable
              as String?,
      descriptionEn: freezed == descriptionEn
          ? _self.descriptionEn
          : descriptionEn // ignore: cast_nullable_to_non_nullable
              as String?,
      totalLessons: null == totalLessons
          ? _self.totalLessons
          : totalLessons // ignore: cast_nullable_to_non_nullable
              as int,
      lessonFileNames: null == lessonFileNames
          ? _self._lessonFileNames
          : lessonFileNames // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

// dart format on
