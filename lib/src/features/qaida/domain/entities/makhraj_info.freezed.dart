// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'makhraj_info.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MakhrajInfo {
  String get zoneKey;
  String get titleBn;
  String? get titleEn;
  String get guideBn;
  String? get guideEn;

  /// Create a copy of MakhrajInfo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $MakhrajInfoCopyWith<MakhrajInfo> get copyWith =>
      _$MakhrajInfoCopyWithImpl<MakhrajInfo>(this as MakhrajInfo, _$identity);

  /// Serializes this MakhrajInfo to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as MakhrajInfo;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is MakhrajInfo &&
            (identical(other.zoneKey, _this.zoneKey) ||
                other.zoneKey == _this.zoneKey) &&
            (identical(other.titleBn, _this.titleBn) ||
                other.titleBn == _this.titleBn) &&
            (identical(other.titleEn, _this.titleEn) ||
                other.titleEn == _this.titleEn) &&
            (identical(other.guideBn, _this.guideBn) ||
                other.guideBn == _this.guideBn) &&
            (identical(other.guideEn, _this.guideEn) ||
                other.guideEn == _this.guideEn));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as MakhrajInfo;
    return Object.hash(runtimeType, _this.zoneKey, _this.titleBn, _this.titleEn,
        _this.guideBn, _this.guideEn);
  }

  @override
  String toString() {
    final _this = this as MakhrajInfo;
    return 'MakhrajInfo(zoneKey: ${_this.zoneKey}, titleBn: ${_this.titleBn}, titleEn: ${_this.titleEn}, guideBn: ${_this.guideBn}, guideEn: ${_this.guideEn})';
  }
}

/// @nodoc
abstract mixin class $MakhrajInfoCopyWith<$Res> {
  factory $MakhrajInfoCopyWith(
          MakhrajInfo value, $Res Function(MakhrajInfo) _then) =
      _$MakhrajInfoCopyWithImpl;
  @useResult
  $Res call(
      {String zoneKey,
      String titleBn,
      String? titleEn,
      String guideBn,
      String? guideEn});
}

/// @nodoc
class _$MakhrajInfoCopyWithImpl<$Res> implements $MakhrajInfoCopyWith<$Res> {
  _$MakhrajInfoCopyWithImpl(this._self, this._then);

  final MakhrajInfo _self;
  final $Res Function(MakhrajInfo) _then;

  /// Create a copy of MakhrajInfo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? zoneKey = null,
    Object? titleBn = null,
    Object? titleEn = freezed,
    Object? guideBn = null,
    Object? guideEn = freezed,
  }) {
    return _then(MakhrajInfo(
      zoneKey: null == zoneKey
          ? _self.zoneKey
          : zoneKey // ignore: cast_nullable_to_non_nullable
              as String,
      titleBn: null == titleBn
          ? _self.titleBn
          : titleBn // ignore: cast_nullable_to_non_nullable
              as String,
      titleEn: freezed == titleEn
          ? _self.titleEn
          : titleEn // ignore: cast_nullable_to_non_nullable
              as String?,
      guideBn: null == guideBn
          ? _self.guideBn
          : guideBn // ignore: cast_nullable_to_non_nullable
              as String,
      guideEn: freezed == guideEn
          ? _self.guideEn
          : guideEn // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [MakhrajInfo].
extension MakhrajInfoPatterns on MakhrajInfo {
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
    TResult Function(_MakhrajInfo value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _MakhrajInfo() when $default != null:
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
    TResult Function(_MakhrajInfo value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MakhrajInfo():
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
    TResult? Function(_MakhrajInfo value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MakhrajInfo() when $default != null:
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
    TResult Function(String zoneKey, String titleBn, String? titleEn,
            String guideBn, String? guideEn)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _MakhrajInfo() when $default != null:
        return $default(_that.zoneKey, _that.titleBn, _that.titleEn,
            _that.guideBn, _that.guideEn);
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
    TResult Function(String zoneKey, String titleBn, String? titleEn,
            String guideBn, String? guideEn)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MakhrajInfo():
        return $default(_that.zoneKey, _that.titleBn, _that.titleEn,
            _that.guideBn, _that.guideEn);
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
    TResult? Function(String zoneKey, String titleBn, String? titleEn,
            String guideBn, String? guideEn)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MakhrajInfo() when $default != null:
        return $default(_that.zoneKey, _that.titleBn, _that.titleEn,
            _that.guideBn, _that.guideEn);
      case _:
        return null;
    }
  }
}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _MakhrajInfo implements MakhrajInfo {
  const _MakhrajInfo(
      {required this.zoneKey,
      required this.titleBn,
      this.titleEn,
      required this.guideBn,
      this.guideEn});
  factory _MakhrajInfo.fromJson(Map<String, dynamic> json) =>
      _$MakhrajInfoFromJson(json);

  @override
  final String zoneKey;
  @override
  final String titleBn;
  @override
  final String? titleEn;
  @override
  final String guideBn;
  @override
  final String? guideEn;

  /// Create a copy of MakhrajInfo
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$MakhrajInfoCopyWith<_MakhrajInfo> get copyWith =>
      __$MakhrajInfoCopyWithImpl<_MakhrajInfo>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$MakhrajInfoToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _MakhrajInfo &&
            (identical(other.zoneKey, zoneKey) || other.zoneKey == zoneKey) &&
            (identical(other.titleBn, titleBn) || other.titleBn == titleBn) &&
            (identical(other.titleEn, titleEn) || other.titleEn == titleEn) &&
            (identical(other.guideBn, guideBn) || other.guideBn == guideBn) &&
            (identical(other.guideEn, guideEn) || other.guideEn == guideEn));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType, zoneKey, titleBn, titleEn, guideBn, guideEn);
  }

  @override
  String toString() {
    return 'MakhrajInfo(zoneKey: $zoneKey, titleBn: $titleBn, titleEn: $titleEn, guideBn: $guideBn, guideEn: $guideEn)';
  }
}

/// @nodoc
abstract mixin class _$MakhrajInfoCopyWith<$Res>
    implements $MakhrajInfoCopyWith<$Res> {
  factory _$MakhrajInfoCopyWith(
          _MakhrajInfo value, $Res Function(_MakhrajInfo) _then) =
      __$MakhrajInfoCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String zoneKey,
      String titleBn,
      String? titleEn,
      String guideBn,
      String? guideEn});
}

/// @nodoc
class __$MakhrajInfoCopyWithImpl<$Res> implements _$MakhrajInfoCopyWith<$Res> {
  __$MakhrajInfoCopyWithImpl(this._self, this._then);

  final _MakhrajInfo _self;
  final $Res Function(_MakhrajInfo) _then;

  /// Create a copy of MakhrajInfo
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? zoneKey = null,
    Object? titleBn = null,
    Object? titleEn = freezed,
    Object? guideBn = null,
    Object? guideEn = freezed,
  }) {
    return _then(_MakhrajInfo(
      zoneKey: null == zoneKey
          ? _self.zoneKey
          : zoneKey // ignore: cast_nullable_to_non_nullable
              as String,
      titleBn: null == titleBn
          ? _self.titleBn
          : titleBn // ignore: cast_nullable_to_non_nullable
              as String,
      titleEn: freezed == titleEn
          ? _self.titleEn
          : titleEn // ignore: cast_nullable_to_non_nullable
              as String?,
      guideBn: null == guideBn
          ? _self.guideBn
          : guideBn // ignore: cast_nullable_to_non_nullable
              as String,
      guideEn: freezed == guideEn
          ? _self.guideEn
          : guideEn // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
