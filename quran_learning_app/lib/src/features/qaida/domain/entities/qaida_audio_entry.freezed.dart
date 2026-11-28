// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'qaida_audio_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QaidaAudioEntry {
  String get storageKey;
  String get url;
  String get reciterId;
  bool get isFallback;
  int get version;
  int? get durationMs;
  String? get uploadedBy;
  int? get updatedAt;

  /// Create a copy of QaidaAudioEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QaidaAudioEntryCopyWith<QaidaAudioEntry> get copyWith =>
      _$QaidaAudioEntryCopyWithImpl<QaidaAudioEntry>(
          this as QaidaAudioEntry, _$identity);

  /// Serializes this QaidaAudioEntry to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as QaidaAudioEntry;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QaidaAudioEntry &&
            (identical(other.storageKey, _this.storageKey) ||
                other.storageKey == _this.storageKey) &&
            (identical(other.url, _this.url) || other.url == _this.url) &&
            (identical(other.reciterId, _this.reciterId) ||
                other.reciterId == _this.reciterId) &&
            (identical(other.isFallback, _this.isFallback) ||
                other.isFallback == _this.isFallback) &&
            (identical(other.version, _this.version) ||
                other.version == _this.version) &&
            (identical(other.durationMs, _this.durationMs) ||
                other.durationMs == _this.durationMs) &&
            (identical(other.uploadedBy, _this.uploadedBy) ||
                other.uploadedBy == _this.uploadedBy) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as QaidaAudioEntry;
    return Object.hash(
        runtimeType,
        _this.storageKey,
        _this.url,
        _this.reciterId,
        _this.isFallback,
        _this.version,
        _this.durationMs,
        _this.uploadedBy,
        _this.updatedAt);
  }

  @override
  String toString() {
    final _this = this as QaidaAudioEntry;
    return 'QaidaAudioEntry(storageKey: ${_this.storageKey}, url: ${_this.url}, reciterId: ${_this.reciterId}, isFallback: ${_this.isFallback}, version: ${_this.version}, durationMs: ${_this.durationMs}, uploadedBy: ${_this.uploadedBy}, updatedAt: ${_this.updatedAt})';
  }
}

/// @nodoc
abstract mixin class $QaidaAudioEntryCopyWith<$Res> {
  factory $QaidaAudioEntryCopyWith(
          QaidaAudioEntry value, $Res Function(QaidaAudioEntry) _then) =
      _$QaidaAudioEntryCopyWithImpl;
  @useResult
  $Res call(
      {String storageKey,
      String url,
      String reciterId,
      bool isFallback,
      int version,
      int? durationMs,
      String? uploadedBy,
      int? updatedAt});
}

/// @nodoc
class _$QaidaAudioEntryCopyWithImpl<$Res>
    implements $QaidaAudioEntryCopyWith<$Res> {
  _$QaidaAudioEntryCopyWithImpl(this._self, this._then);

  final QaidaAudioEntry _self;
  final $Res Function(QaidaAudioEntry) _then;

  /// Create a copy of QaidaAudioEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? storageKey = null,
    Object? url = null,
    Object? reciterId = null,
    Object? isFallback = null,
    Object? version = null,
    Object? durationMs = freezed,
    Object? uploadedBy = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(QaidaAudioEntry(
      storageKey: null == storageKey
          ? _self.storageKey
          : storageKey // ignore: cast_nullable_to_non_nullable
              as String,
      url: null == url
          ? _self.url
          : url // ignore: cast_nullable_to_non_nullable
              as String,
      reciterId: null == reciterId
          ? _self.reciterId
          : reciterId // ignore: cast_nullable_to_non_nullable
              as String,
      isFallback: null == isFallback
          ? _self.isFallback
          : isFallback // ignore: cast_nullable_to_non_nullable
              as bool,
      version: null == version
          ? _self.version
          : version // ignore: cast_nullable_to_non_nullable
              as int,
      durationMs: freezed == durationMs
          ? _self.durationMs
          : durationMs // ignore: cast_nullable_to_non_nullable
              as int?,
      uploadedBy: freezed == uploadedBy
          ? _self.uploadedBy
          : uploadedBy // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: freezed == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// Adds pattern-matching-related methods to [QaidaAudioEntry].
extension QaidaAudioEntryPatterns on QaidaAudioEntry {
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
    TResult Function(_QaidaAudioEntry value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaAudioEntry() when $default != null:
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
    TResult Function(_QaidaAudioEntry value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaAudioEntry():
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
    TResult? Function(_QaidaAudioEntry value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaAudioEntry() when $default != null:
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
            String storageKey,
            String url,
            String reciterId,
            bool isFallback,
            int version,
            int? durationMs,
            String? uploadedBy,
            int? updatedAt)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaAudioEntry() when $default != null:
        return $default(
            _that.storageKey,
            _that.url,
            _that.reciterId,
            _that.isFallback,
            _that.version,
            _that.durationMs,
            _that.uploadedBy,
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
            String storageKey,
            String url,
            String reciterId,
            bool isFallback,
            int version,
            int? durationMs,
            String? uploadedBy,
            int? updatedAt)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaAudioEntry():
        return $default(
            _that.storageKey,
            _that.url,
            _that.reciterId,
            _that.isFallback,
            _that.version,
            _that.durationMs,
            _that.uploadedBy,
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
            String storageKey,
            String url,
            String reciterId,
            bool isFallback,
            int version,
            int? durationMs,
            String? uploadedBy,
            int? updatedAt)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaAudioEntry() when $default != null:
        return $default(
            _that.storageKey,
            _that.url,
            _that.reciterId,
            _that.isFallback,
            _that.version,
            _that.durationMs,
            _that.uploadedBy,
            _that.updatedAt);
      case _:
        return null;
    }
  }
}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _QaidaAudioEntry implements QaidaAudioEntry {
  const _QaidaAudioEntry(
      {required this.storageKey,
      required this.url,
      this.reciterId = "default",
      this.isFallback = false,
      this.version = 1,
      this.durationMs,
      this.uploadedBy,
      this.updatedAt});
  factory _QaidaAudioEntry.fromJson(Map<String, dynamic> json) =>
      _$QaidaAudioEntryFromJson(json);

  @override
  final String storageKey;
  @override
  final String url;
  @override
  @JsonKey()
  final String reciterId;
  @override
  @JsonKey()
  final bool isFallback;
  @override
  @JsonKey()
  final int version;
  @override
  final int? durationMs;
  @override
  final String? uploadedBy;
  @override
  final int? updatedAt;

  /// Create a copy of QaidaAudioEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$QaidaAudioEntryCopyWith<_QaidaAudioEntry> get copyWith =>
      __$QaidaAudioEntryCopyWithImpl<_QaidaAudioEntry>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$QaidaAudioEntryToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _QaidaAudioEntry &&
            (identical(other.storageKey, storageKey) ||
                other.storageKey == storageKey) &&
            (identical(other.url, url) || other.url == url) &&
            (identical(other.reciterId, reciterId) ||
                other.reciterId == reciterId) &&
            (identical(other.isFallback, isFallback) ||
                other.isFallback == isFallback) &&
            (identical(other.version, version) || other.version == version) &&
            (identical(other.durationMs, durationMs) ||
                other.durationMs == durationMs) &&
            (identical(other.uploadedBy, uploadedBy) ||
                other.uploadedBy == uploadedBy) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, storageKey, url, reciterId, isFallback,
        version, durationMs, uploadedBy, updatedAt);
  }

  @override
  String toString() {
    return 'QaidaAudioEntry(storageKey: $storageKey, url: $url, reciterId: $reciterId, isFallback: $isFallback, version: $version, durationMs: $durationMs, uploadedBy: $uploadedBy, updatedAt: $updatedAt)';
  }
}

/// @nodoc
abstract mixin class _$QaidaAudioEntryCopyWith<$Res>
    implements $QaidaAudioEntryCopyWith<$Res> {
  factory _$QaidaAudioEntryCopyWith(
          _QaidaAudioEntry value, $Res Function(_QaidaAudioEntry) _then) =
      __$QaidaAudioEntryCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String storageKey,
      String url,
      String reciterId,
      bool isFallback,
      int version,
      int? durationMs,
      String? uploadedBy,
      int? updatedAt});
}

/// @nodoc
class __$QaidaAudioEntryCopyWithImpl<$Res>
    implements _$QaidaAudioEntryCopyWith<$Res> {
  __$QaidaAudioEntryCopyWithImpl(this._self, this._then);

  final _QaidaAudioEntry _self;
  final $Res Function(_QaidaAudioEntry) _then;

  /// Create a copy of QaidaAudioEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? storageKey = null,
    Object? url = null,
    Object? reciterId = null,
    Object? isFallback = null,
    Object? version = null,
    Object? durationMs = freezed,
    Object? uploadedBy = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(_QaidaAudioEntry(
      storageKey: null == storageKey
          ? _self.storageKey
          : storageKey // ignore: cast_nullable_to_non_nullable
              as String,
      url: null == url
          ? _self.url
          : url // ignore: cast_nullable_to_non_nullable
              as String,
      reciterId: null == reciterId
          ? _self.reciterId
          : reciterId // ignore: cast_nullable_to_non_nullable
              as String,
      isFallback: null == isFallback
          ? _self.isFallback
          : isFallback // ignore: cast_nullable_to_non_nullable
              as bool,
      version: null == version
          ? _self.version
          : version // ignore: cast_nullable_to_non_nullable
              as int,
      durationMs: freezed == durationMs
          ? _self.durationMs
          : durationMs // ignore: cast_nullable_to_non_nullable
              as int?,
      uploadedBy: freezed == uploadedBy
          ? _self.uploadedBy
          : uploadedBy // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: freezed == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

// dart format on
