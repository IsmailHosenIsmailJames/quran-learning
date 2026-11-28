// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'qaida_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QaidaItemForms {
  String? get isolated;
  String? get initial;
  String? get medial;
  @JsonKey(name: "final")
  String? get finalForm;

  /// Create a copy of QaidaItemForms
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QaidaItemFormsCopyWith<QaidaItemForms> get copyWith =>
      _$QaidaItemFormsCopyWithImpl<QaidaItemForms>(
          this as QaidaItemForms, _$identity);

  /// Serializes this QaidaItemForms to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as QaidaItemForms;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QaidaItemForms &&
            (identical(other.isolated, _this.isolated) ||
                other.isolated == _this.isolated) &&
            (identical(other.initial, _this.initial) ||
                other.initial == _this.initial) &&
            (identical(other.medial, _this.medial) ||
                other.medial == _this.medial) &&
            (identical(other.finalForm, _this.finalForm) ||
                other.finalForm == _this.finalForm));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as QaidaItemForms;
    return Object.hash(runtimeType, _this.isolated, _this.initial, _this.medial,
        _this.finalForm);
  }

  @override
  String toString() {
    final _this = this as QaidaItemForms;
    return 'QaidaItemForms(isolated: ${_this.isolated}, initial: ${_this.initial}, medial: ${_this.medial}, finalForm: ${_this.finalForm})';
  }
}

/// @nodoc
abstract mixin class $QaidaItemFormsCopyWith<$Res> {
  factory $QaidaItemFormsCopyWith(
          QaidaItemForms value, $Res Function(QaidaItemForms) _then) =
      _$QaidaItemFormsCopyWithImpl;
  @useResult
  $Res call(
      {String? isolated,
      String? initial,
      String? medial,
      @JsonKey(name: "final") String? finalForm});
}

/// @nodoc
class _$QaidaItemFormsCopyWithImpl<$Res>
    implements $QaidaItemFormsCopyWith<$Res> {
  _$QaidaItemFormsCopyWithImpl(this._self, this._then);

  final QaidaItemForms _self;
  final $Res Function(QaidaItemForms) _then;

  /// Create a copy of QaidaItemForms
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isolated = freezed,
    Object? initial = freezed,
    Object? medial = freezed,
    Object? finalForm = freezed,
  }) {
    return _then(QaidaItemForms(
      isolated: freezed == isolated
          ? _self.isolated
          : isolated // ignore: cast_nullable_to_non_nullable
              as String?,
      initial: freezed == initial
          ? _self.initial
          : initial // ignore: cast_nullable_to_non_nullable
              as String?,
      medial: freezed == medial
          ? _self.medial
          : medial // ignore: cast_nullable_to_non_nullable
              as String?,
      finalForm: freezed == finalForm
          ? _self.finalForm
          : finalForm // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [QaidaItemForms].
extension QaidaItemFormsPatterns on QaidaItemForms {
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
    TResult Function(_QaidaItemForms value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaItemForms() when $default != null:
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
    TResult Function(_QaidaItemForms value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaItemForms():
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
    TResult? Function(_QaidaItemForms value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaItemForms() when $default != null:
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
    TResult Function(String? isolated, String? initial, String? medial,
            @JsonKey(name: "final") String? finalForm)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaItemForms() when $default != null:
        return $default(
            _that.isolated, _that.initial, _that.medial, _that.finalForm);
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
    TResult Function(String? isolated, String? initial, String? medial,
            @JsonKey(name: "final") String? finalForm)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaItemForms():
        return $default(
            _that.isolated, _that.initial, _that.medial, _that.finalForm);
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
    TResult? Function(String? isolated, String? initial, String? medial,
            @JsonKey(name: "final") String? finalForm)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaItemForms() when $default != null:
        return $default(
            _that.isolated, _that.initial, _that.medial, _that.finalForm);
      case _:
        return null;
    }
  }
}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _QaidaItemForms implements QaidaItemForms {
  const _QaidaItemForms(
      {this.isolated,
      this.initial,
      this.medial,
      @JsonKey(name: "final") this.finalForm});
  factory _QaidaItemForms.fromJson(Map<String, dynamic> json) =>
      _$QaidaItemFormsFromJson(json);

  @override
  final String? isolated;
  @override
  final String? initial;
  @override
  final String? medial;
  @override
  @JsonKey(name: "final")
  final String? finalForm;

  /// Create a copy of QaidaItemForms
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$QaidaItemFormsCopyWith<_QaidaItemForms> get copyWith =>
      __$QaidaItemFormsCopyWithImpl<_QaidaItemForms>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$QaidaItemFormsToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _QaidaItemForms &&
            (identical(other.isolated, isolated) ||
                other.isolated == isolated) &&
            (identical(other.initial, initial) || other.initial == initial) &&
            (identical(other.medial, medial) || other.medial == medial) &&
            (identical(other.finalForm, finalForm) ||
                other.finalForm == finalForm));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, isolated, initial, medial, finalForm);
  }

  @override
  String toString() {
    return 'QaidaItemForms(isolated: $isolated, initial: $initial, medial: $medial, finalForm: $finalForm)';
  }
}

/// @nodoc
abstract mixin class _$QaidaItemFormsCopyWith<$Res>
    implements $QaidaItemFormsCopyWith<$Res> {
  factory _$QaidaItemFormsCopyWith(
          _QaidaItemForms value, $Res Function(_QaidaItemForms) _then) =
      __$QaidaItemFormsCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String? isolated,
      String? initial,
      String? medial,
      @JsonKey(name: "final") String? finalForm});
}

/// @nodoc
class __$QaidaItemFormsCopyWithImpl<$Res>
    implements _$QaidaItemFormsCopyWith<$Res> {
  __$QaidaItemFormsCopyWithImpl(this._self, this._then);

  final _QaidaItemForms _self;
  final $Res Function(_QaidaItemForms) _then;

  /// Create a copy of QaidaItemForms
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isolated = freezed,
    Object? initial = freezed,
    Object? medial = freezed,
    Object? finalForm = freezed,
  }) {
    return _then(_QaidaItemForms(
      isolated: freezed == isolated
          ? _self.isolated
          : isolated // ignore: cast_nullable_to_non_nullable
              as String?,
      initial: freezed == initial
          ? _self.initial
          : initial // ignore: cast_nullable_to_non_nullable
              as String?,
      medial: freezed == medial
          ? _self.medial
          : medial // ignore: cast_nullable_to_non_nullable
              as String?,
      finalForm: freezed == finalForm
          ? _self.finalForm
          : finalForm // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$QaidaItem {
  String get itemId;
  String get arabicIndopak;
  String get arabicUthmani;
  String get transliterationEn;
  String get transliterationBn;
  String get tajweedTag;
  MakhrajInfo? get makhraj;
  QaidaItemForms? get forms;
  List<String>? get breakdownComponents;
  String? get vowelCategory;
  String? get hintBn;
  String? get hintEn;
  int get displayOrder;
  bool get isCustom;

  /// Create a copy of QaidaItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QaidaItemCopyWith<QaidaItem> get copyWith =>
      _$QaidaItemCopyWithImpl<QaidaItem>(this as QaidaItem, _$identity);

  /// Serializes this QaidaItem to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as QaidaItem;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QaidaItem &&
            (identical(other.itemId, _this.itemId) ||
                other.itemId == _this.itemId) &&
            (identical(other.arabicIndopak, _this.arabicIndopak) ||
                other.arabicIndopak == _this.arabicIndopak) &&
            (identical(other.arabicUthmani, _this.arabicUthmani) ||
                other.arabicUthmani == _this.arabicUthmani) &&
            (identical(other.transliterationEn, _this.transliterationEn) ||
                other.transliterationEn == _this.transliterationEn) &&
            (identical(other.transliterationBn, _this.transliterationBn) ||
                other.transliterationBn == _this.transliterationBn) &&
            (identical(other.tajweedTag, _this.tajweedTag) ||
                other.tajweedTag == _this.tajweedTag) &&
            (identical(other.makhraj, _this.makhraj) ||
                other.makhraj == _this.makhraj) &&
            (identical(other.forms, _this.forms) ||
                other.forms == _this.forms) &&
            const DeepCollectionEquality()
                .equals(other.breakdownComponents, _this.breakdownComponents) &&
            (identical(other.vowelCategory, _this.vowelCategory) ||
                other.vowelCategory == _this.vowelCategory) &&
            (identical(other.hintBn, _this.hintBn) ||
                other.hintBn == _this.hintBn) &&
            (identical(other.hintEn, _this.hintEn) ||
                other.hintEn == _this.hintEn) &&
            (identical(other.displayOrder, _this.displayOrder) ||
                other.displayOrder == _this.displayOrder) &&
            (identical(other.isCustom, _this.isCustom) ||
                other.isCustom == _this.isCustom));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as QaidaItem;
    return Object.hash(
        runtimeType,
        _this.itemId,
        _this.arabicIndopak,
        _this.arabicUthmani,
        _this.transliterationEn,
        _this.transliterationBn,
        _this.tajweedTag,
        _this.makhraj,
        _this.forms,
        const DeepCollectionEquality().hash(_this.breakdownComponents),
        _this.vowelCategory,
        _this.hintBn,
        _this.hintEn,
        _this.displayOrder,
        _this.isCustom);
  }

  @override
  String toString() {
    final _this = this as QaidaItem;
    return 'QaidaItem(itemId: ${_this.itemId}, arabicIndopak: ${_this.arabicIndopak}, arabicUthmani: ${_this.arabicUthmani}, transliterationEn: ${_this.transliterationEn}, transliterationBn: ${_this.transliterationBn}, tajweedTag: ${_this.tajweedTag}, makhraj: ${_this.makhraj}, forms: ${_this.forms}, breakdownComponents: ${_this.breakdownComponents}, vowelCategory: ${_this.vowelCategory}, hintBn: ${_this.hintBn}, hintEn: ${_this.hintEn}, displayOrder: ${_this.displayOrder}, isCustom: ${_this.isCustom})';
  }
}

/// @nodoc
abstract mixin class $QaidaItemCopyWith<$Res> {
  factory $QaidaItemCopyWith(QaidaItem value, $Res Function(QaidaItem) _then) =
      _$QaidaItemCopyWithImpl;
  @useResult
  $Res call(
      {String itemId,
      String arabicIndopak,
      String arabicUthmani,
      String transliterationEn,
      String transliterationBn,
      String tajweedTag,
      MakhrajInfo? makhraj,
      QaidaItemForms? forms,
      List<String>? breakdownComponents,
      String? vowelCategory,
      String? hintBn,
      String? hintEn,
      int displayOrder,
      bool isCustom});

  $MakhrajInfoCopyWith<$Res>? get makhraj;
  $QaidaItemFormsCopyWith<$Res>? get forms;
}

/// @nodoc
class _$QaidaItemCopyWithImpl<$Res> implements $QaidaItemCopyWith<$Res> {
  _$QaidaItemCopyWithImpl(this._self, this._then);

  final QaidaItem _self;
  final $Res Function(QaidaItem) _then;

  /// Create a copy of QaidaItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? itemId = null,
    Object? arabicIndopak = null,
    Object? arabicUthmani = null,
    Object? transliterationEn = null,
    Object? transliterationBn = null,
    Object? tajweedTag = null,
    Object? makhraj = freezed,
    Object? forms = freezed,
    Object? breakdownComponents = freezed,
    Object? vowelCategory = freezed,
    Object? hintBn = freezed,
    Object? hintEn = freezed,
    Object? displayOrder = null,
    Object? isCustom = null,
  }) {
    return _then(QaidaItem(
      itemId: null == itemId
          ? _self.itemId
          : itemId // ignore: cast_nullable_to_non_nullable
              as String,
      arabicIndopak: null == arabicIndopak
          ? _self.arabicIndopak
          : arabicIndopak // ignore: cast_nullable_to_non_nullable
              as String,
      arabicUthmani: null == arabicUthmani
          ? _self.arabicUthmani
          : arabicUthmani // ignore: cast_nullable_to_non_nullable
              as String,
      transliterationEn: null == transliterationEn
          ? _self.transliterationEn
          : transliterationEn // ignore: cast_nullable_to_non_nullable
              as String,
      transliterationBn: null == transliterationBn
          ? _self.transliterationBn
          : transliterationBn // ignore: cast_nullable_to_non_nullable
              as String,
      tajweedTag: null == tajweedTag
          ? _self.tajweedTag
          : tajweedTag // ignore: cast_nullable_to_non_nullable
              as String,
      makhraj: freezed == makhraj
          ? _self.makhraj
          : makhraj // ignore: cast_nullable_to_non_nullable
              as MakhrajInfo?,
      forms: freezed == forms
          ? _self.forms
          : forms // ignore: cast_nullable_to_non_nullable
              as QaidaItemForms?,
      breakdownComponents: freezed == breakdownComponents
          ? _self.breakdownComponents
          : breakdownComponents // ignore: cast_nullable_to_non_nullable
              as List<String>?,
      vowelCategory: freezed == vowelCategory
          ? _self.vowelCategory
          : vowelCategory // ignore: cast_nullable_to_non_nullable
              as String?,
      hintBn: freezed == hintBn
          ? _self.hintBn
          : hintBn // ignore: cast_nullable_to_non_nullable
              as String?,
      hintEn: freezed == hintEn
          ? _self.hintEn
          : hintEn // ignore: cast_nullable_to_non_nullable
              as String?,
      displayOrder: null == displayOrder
          ? _self.displayOrder
          : displayOrder // ignore: cast_nullable_to_non_nullable
              as int,
      isCustom: null == isCustom
          ? _self.isCustom
          : isCustom // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }

  /// Create a copy of QaidaItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $MakhrajInfoCopyWith<$Res>? get makhraj {
    if (_self.makhraj == null) {
      return null;
    }

    return $MakhrajInfoCopyWith<$Res>(_self.makhraj!, (value) {
      return _then(_self.copyWith(makhraj: value));
    });
  }

  /// Create a copy of QaidaItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $QaidaItemFormsCopyWith<$Res>? get forms {
    if (_self.forms == null) {
      return null;
    }

    return $QaidaItemFormsCopyWith<$Res>(_self.forms!, (value) {
      return _then(_self.copyWith(forms: value));
    });
  }
}

/// Adds pattern-matching-related methods to [QaidaItem].
extension QaidaItemPatterns on QaidaItem {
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
    TResult Function(_QaidaItem value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaItem() when $default != null:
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
    TResult Function(_QaidaItem value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaItem():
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
    TResult? Function(_QaidaItem value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaItem() when $default != null:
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
            String itemId,
            String arabicIndopak,
            String arabicUthmani,
            String transliterationEn,
            String transliterationBn,
            String tajweedTag,
            MakhrajInfo? makhraj,
            QaidaItemForms? forms,
            List<String>? breakdownComponents,
            String? vowelCategory,
            String? hintBn,
            String? hintEn,
            int displayOrder,
            bool isCustom)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaItem() when $default != null:
        return $default(
            _that.itemId,
            _that.arabicIndopak,
            _that.arabicUthmani,
            _that.transliterationEn,
            _that.transliterationBn,
            _that.tajweedTag,
            _that.makhraj,
            _that.forms,
            _that.breakdownComponents,
            _that.vowelCategory,
            _that.hintBn,
            _that.hintEn,
            _that.displayOrder,
            _that.isCustom);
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
            String itemId,
            String arabicIndopak,
            String arabicUthmani,
            String transliterationEn,
            String transliterationBn,
            String tajweedTag,
            MakhrajInfo? makhraj,
            QaidaItemForms? forms,
            List<String>? breakdownComponents,
            String? vowelCategory,
            String? hintBn,
            String? hintEn,
            int displayOrder,
            bool isCustom)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaItem():
        return $default(
            _that.itemId,
            _that.arabicIndopak,
            _that.arabicUthmani,
            _that.transliterationEn,
            _that.transliterationBn,
            _that.tajweedTag,
            _that.makhraj,
            _that.forms,
            _that.breakdownComponents,
            _that.vowelCategory,
            _that.hintBn,
            _that.hintEn,
            _that.displayOrder,
            _that.isCustom);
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
            String itemId,
            String arabicIndopak,
            String arabicUthmani,
            String transliterationEn,
            String transliterationBn,
            String tajweedTag,
            MakhrajInfo? makhraj,
            QaidaItemForms? forms,
            List<String>? breakdownComponents,
            String? vowelCategory,
            String? hintBn,
            String? hintEn,
            int displayOrder,
            bool isCustom)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaItem() when $default != null:
        return $default(
            _that.itemId,
            _that.arabicIndopak,
            _that.arabicUthmani,
            _that.transliterationEn,
            _that.transliterationBn,
            _that.tajweedTag,
            _that.makhraj,
            _that.forms,
            _that.breakdownComponents,
            _that.vowelCategory,
            _that.hintBn,
            _that.hintEn,
            _that.displayOrder,
            _that.isCustom);
      case _:
        return null;
    }
  }
}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _QaidaItem implements QaidaItem {
  const _QaidaItem(
      {required this.itemId,
      required this.arabicIndopak,
      required this.arabicUthmani,
      required this.transliterationEn,
      required this.transliterationBn,
      this.tajweedTag = "none",
      this.makhraj,
      this.forms,
      List<String>? breakdownComponents,
      this.vowelCategory,
      this.hintBn,
      this.hintEn,
      required this.displayOrder,
      this.isCustom = false})
      : _breakdownComponents = breakdownComponents;
  factory _QaidaItem.fromJson(Map<String, dynamic> json) =>
      _$QaidaItemFromJson(json);

  @override
  final String itemId;
  @override
  final String arabicIndopak;
  @override
  final String arabicUthmani;
  @override
  final String transliterationEn;
  @override
  final String transliterationBn;
  @override
  @JsonKey()
  final String tajweedTag;
  @override
  final MakhrajInfo? makhraj;
  @override
  final QaidaItemForms? forms;
  final List<String>? _breakdownComponents;
  @override
  List<String>? get breakdownComponents {
    final value = _breakdownComponents;
    if (value == null) return null;
    if (_breakdownComponents is EqualUnmodifiableListView)
      return _breakdownComponents;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final String? vowelCategory;
  @override
  final String? hintBn;
  @override
  final String? hintEn;
  @override
  final int displayOrder;
  @override
  @JsonKey()
  final bool isCustom;

  /// Create a copy of QaidaItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$QaidaItemCopyWith<_QaidaItem> get copyWith =>
      __$QaidaItemCopyWithImpl<_QaidaItem>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$QaidaItemToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _QaidaItem &&
            (identical(other.itemId, itemId) || other.itemId == itemId) &&
            (identical(other.arabicIndopak, arabicIndopak) ||
                other.arabicIndopak == arabicIndopak) &&
            (identical(other.arabicUthmani, arabicUthmani) ||
                other.arabicUthmani == arabicUthmani) &&
            (identical(other.transliterationEn, transliterationEn) ||
                other.transliterationEn == transliterationEn) &&
            (identical(other.transliterationBn, transliterationBn) ||
                other.transliterationBn == transliterationBn) &&
            (identical(other.tajweedTag, tajweedTag) ||
                other.tajweedTag == tajweedTag) &&
            (identical(other.makhraj, makhraj) || other.makhraj == makhraj) &&
            (identical(other.forms, forms) || other.forms == forms) &&
            const DeepCollectionEquality()
                .equals(other.breakdownComponents, _breakdownComponents) &&
            (identical(other.vowelCategory, vowelCategory) ||
                other.vowelCategory == vowelCategory) &&
            (identical(other.hintBn, hintBn) || other.hintBn == hintBn) &&
            (identical(other.hintEn, hintEn) || other.hintEn == hintEn) &&
            (identical(other.displayOrder, displayOrder) ||
                other.displayOrder == displayOrder) &&
            (identical(other.isCustom, isCustom) ||
                other.isCustom == isCustom));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        itemId,
        arabicIndopak,
        arabicUthmani,
        transliterationEn,
        transliterationBn,
        tajweedTag,
        makhraj,
        forms,
        const DeepCollectionEquality().hash(_breakdownComponents),
        vowelCategory,
        hintBn,
        hintEn,
        displayOrder,
        isCustom);
  }

  @override
  String toString() {
    return 'QaidaItem(itemId: $itemId, arabicIndopak: $arabicIndopak, arabicUthmani: $arabicUthmani, transliterationEn: $transliterationEn, transliterationBn: $transliterationBn, tajweedTag: $tajweedTag, makhraj: $makhraj, forms: $forms, breakdownComponents: $breakdownComponents, vowelCategory: $vowelCategory, hintBn: $hintBn, hintEn: $hintEn, displayOrder: $displayOrder, isCustom: $isCustom)';
  }
}

/// @nodoc
abstract mixin class _$QaidaItemCopyWith<$Res>
    implements $QaidaItemCopyWith<$Res> {
  factory _$QaidaItemCopyWith(
          _QaidaItem value, $Res Function(_QaidaItem) _then) =
      __$QaidaItemCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String itemId,
      String arabicIndopak,
      String arabicUthmani,
      String transliterationEn,
      String transliterationBn,
      String tajweedTag,
      MakhrajInfo? makhraj,
      QaidaItemForms? forms,
      List<String>? breakdownComponents,
      String? vowelCategory,
      String? hintBn,
      String? hintEn,
      int displayOrder,
      bool isCustom});

  @override
  $MakhrajInfoCopyWith<$Res>? get makhraj;
  @override
  $QaidaItemFormsCopyWith<$Res>? get forms;
}

/// @nodoc
class __$QaidaItemCopyWithImpl<$Res> implements _$QaidaItemCopyWith<$Res> {
  __$QaidaItemCopyWithImpl(this._self, this._then);

  final _QaidaItem _self;
  final $Res Function(_QaidaItem) _then;

  /// Create a copy of QaidaItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? itemId = null,
    Object? arabicIndopak = null,
    Object? arabicUthmani = null,
    Object? transliterationEn = null,
    Object? transliterationBn = null,
    Object? tajweedTag = null,
    Object? makhraj = freezed,
    Object? forms = freezed,
    Object? breakdownComponents = freezed,
    Object? vowelCategory = freezed,
    Object? hintBn = freezed,
    Object? hintEn = freezed,
    Object? displayOrder = null,
    Object? isCustom = null,
  }) {
    return _then(_QaidaItem(
      itemId: null == itemId
          ? _self.itemId
          : itemId // ignore: cast_nullable_to_non_nullable
              as String,
      arabicIndopak: null == arabicIndopak
          ? _self.arabicIndopak
          : arabicIndopak // ignore: cast_nullable_to_non_nullable
              as String,
      arabicUthmani: null == arabicUthmani
          ? _self.arabicUthmani
          : arabicUthmani // ignore: cast_nullable_to_non_nullable
              as String,
      transliterationEn: null == transliterationEn
          ? _self.transliterationEn
          : transliterationEn // ignore: cast_nullable_to_non_nullable
              as String,
      transliterationBn: null == transliterationBn
          ? _self.transliterationBn
          : transliterationBn // ignore: cast_nullable_to_non_nullable
              as String,
      tajweedTag: null == tajweedTag
          ? _self.tajweedTag
          : tajweedTag // ignore: cast_nullable_to_non_nullable
              as String,
      makhraj: freezed == makhraj
          ? _self.makhraj
          : makhraj // ignore: cast_nullable_to_non_nullable
              as MakhrajInfo?,
      forms: freezed == forms
          ? _self.forms
          : forms // ignore: cast_nullable_to_non_nullable
              as QaidaItemForms?,
      breakdownComponents: freezed == breakdownComponents
          ? _self._breakdownComponents
          : breakdownComponents // ignore: cast_nullable_to_non_nullable
              as List<String>?,
      vowelCategory: freezed == vowelCategory
          ? _self.vowelCategory
          : vowelCategory // ignore: cast_nullable_to_non_nullable
              as String?,
      hintBn: freezed == hintBn
          ? _self.hintBn
          : hintBn // ignore: cast_nullable_to_non_nullable
              as String?,
      hintEn: freezed == hintEn
          ? _self.hintEn
          : hintEn // ignore: cast_nullable_to_non_nullable
              as String?,
      displayOrder: null == displayOrder
          ? _self.displayOrder
          : displayOrder // ignore: cast_nullable_to_non_nullable
              as int,
      isCustom: null == isCustom
          ? _self.isCustom
          : isCustom // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }

  /// Create a copy of QaidaItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $MakhrajInfoCopyWith<$Res>? get makhraj {
    if (_self.makhraj == null) {
      return null;
    }

    return $MakhrajInfoCopyWith<$Res>(_self.makhraj!, (value) {
      return _then(_self.copyWith(makhraj: value));
    });
  }

  /// Create a copy of QaidaItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $QaidaItemFormsCopyWith<$Res>? get forms {
    if (_self.forms == null) {
      return null;
    }

    return $QaidaItemFormsCopyWith<$Res>(_self.forms!, (value) {
      return _then(_self.copyWith(forms: value));
    });
  }
}

// dart format on
