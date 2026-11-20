// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'qaida_admin_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QaidaAdminState {
  bool get isAdmin;
  bool get isStudioMode;
  bool get showMissingOnly;
  bool get isUploading;
  double get uploadProgress;
  String? get uploadingItemId;
  File? get selectedAudioFile;
  bool get isPreviewPlaying;
  bool get isRecording;
  int get recordingDuration;
  int get coverageTotal;
  int get coverageUploaded;
  Map<String, int> get lessonCoverageMap;
  Map<String, int> get lessonCustomItemCounts;
  String? get errorMessage;
  String? get successMessage;

  /// Create a copy of QaidaAdminState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QaidaAdminStateCopyWith<QaidaAdminState> get copyWith =>
      _$QaidaAdminStateCopyWithImpl<QaidaAdminState>(
          this as QaidaAdminState, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as QaidaAdminState;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QaidaAdminState &&
            (identical(other.isAdmin, _this.isAdmin) ||
                other.isAdmin == _this.isAdmin) &&
            (identical(other.isStudioMode, _this.isStudioMode) ||
                other.isStudioMode == _this.isStudioMode) &&
            (identical(other.showMissingOnly, _this.showMissingOnly) ||
                other.showMissingOnly == _this.showMissingOnly) &&
            (identical(other.isUploading, _this.isUploading) ||
                other.isUploading == _this.isUploading) &&
            (identical(other.uploadProgress, _this.uploadProgress) ||
                other.uploadProgress == _this.uploadProgress) &&
            (identical(other.uploadingItemId, _this.uploadingItemId) ||
                other.uploadingItemId == _this.uploadingItemId) &&
            (identical(other.selectedAudioFile, _this.selectedAudioFile) ||
                other.selectedAudioFile == _this.selectedAudioFile) &&
            (identical(other.isPreviewPlaying, _this.isPreviewPlaying) ||
                other.isPreviewPlaying == _this.isPreviewPlaying) &&
            (identical(other.isRecording, _this.isRecording) ||
                other.isRecording == _this.isRecording) &&
            (identical(other.recordingDuration, _this.recordingDuration) ||
                other.recordingDuration == _this.recordingDuration) &&
            (identical(other.coverageTotal, _this.coverageTotal) ||
                other.coverageTotal == _this.coverageTotal) &&
            (identical(other.coverageUploaded, _this.coverageUploaded) ||
                other.coverageUploaded == _this.coverageUploaded) &&
            const DeepCollectionEquality()
                .equals(other.lessonCoverageMap, _this.lessonCoverageMap) &&
            const DeepCollectionEquality().equals(
                other.lessonCustomItemCounts, _this.lessonCustomItemCounts) &&
            (identical(other.errorMessage, _this.errorMessage) ||
                other.errorMessage == _this.errorMessage) &&
            (identical(other.successMessage, _this.successMessage) ||
                other.successMessage == _this.successMessage));
  }

  @override
  int get hashCode {
    final _this = this as QaidaAdminState;
    return Object.hash(
        runtimeType,
        _this.isAdmin,
        _this.isStudioMode,
        _this.showMissingOnly,
        _this.isUploading,
        _this.uploadProgress,
        _this.uploadingItemId,
        _this.selectedAudioFile,
        _this.isPreviewPlaying,
        _this.isRecording,
        _this.recordingDuration,
        _this.coverageTotal,
        _this.coverageUploaded,
        const DeepCollectionEquality().hash(_this.lessonCoverageMap),
        const DeepCollectionEquality().hash(_this.lessonCustomItemCounts),
        _this.errorMessage,
        _this.successMessage);
  }

  @override
  String toString() {
    final _this = this as QaidaAdminState;
    return 'QaidaAdminState(isAdmin: ${_this.isAdmin}, isStudioMode: ${_this.isStudioMode}, showMissingOnly: ${_this.showMissingOnly}, isUploading: ${_this.isUploading}, uploadProgress: ${_this.uploadProgress}, uploadingItemId: ${_this.uploadingItemId}, selectedAudioFile: ${_this.selectedAudioFile}, isPreviewPlaying: ${_this.isPreviewPlaying}, isRecording: ${_this.isRecording}, recordingDuration: ${_this.recordingDuration}, coverageTotal: ${_this.coverageTotal}, coverageUploaded: ${_this.coverageUploaded}, lessonCoverageMap: ${_this.lessonCoverageMap}, lessonCustomItemCounts: ${_this.lessonCustomItemCounts}, errorMessage: ${_this.errorMessage}, successMessage: ${_this.successMessage})';
  }
}

/// @nodoc
abstract mixin class $QaidaAdminStateCopyWith<$Res> {
  factory $QaidaAdminStateCopyWith(
          QaidaAdminState value, $Res Function(QaidaAdminState) _then) =
      _$QaidaAdminStateCopyWithImpl;
  @useResult
  $Res call(
      {bool isAdmin,
      bool isStudioMode,
      bool showMissingOnly,
      bool isUploading,
      double uploadProgress,
      String? uploadingItemId,
      File? selectedAudioFile,
      bool isPreviewPlaying,
      bool isRecording,
      int recordingDuration,
      int coverageTotal,
      int coverageUploaded,
      Map<String, int> lessonCoverageMap,
      Map<String, int> lessonCustomItemCounts,
      String? errorMessage,
      String? successMessage});
}

/// @nodoc
class _$QaidaAdminStateCopyWithImpl<$Res>
    implements $QaidaAdminStateCopyWith<$Res> {
  _$QaidaAdminStateCopyWithImpl(this._self, this._then);

  final QaidaAdminState _self;
  final $Res Function(QaidaAdminState) _then;

  /// Create a copy of QaidaAdminState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isAdmin = null,
    Object? isStudioMode = null,
    Object? showMissingOnly = null,
    Object? isUploading = null,
    Object? uploadProgress = null,
    Object? uploadingItemId = freezed,
    Object? selectedAudioFile = freezed,
    Object? isPreviewPlaying = null,
    Object? isRecording = null,
    Object? recordingDuration = null,
    Object? coverageTotal = null,
    Object? coverageUploaded = null,
    Object? lessonCoverageMap = null,
    Object? lessonCustomItemCounts = null,
    Object? errorMessage = freezed,
    Object? successMessage = freezed,
  }) {
    return _then(QaidaAdminState(
      isAdmin: null == isAdmin
          ? _self.isAdmin
          : isAdmin // ignore: cast_nullable_to_non_nullable
              as bool,
      isStudioMode: null == isStudioMode
          ? _self.isStudioMode
          : isStudioMode // ignore: cast_nullable_to_non_nullable
              as bool,
      showMissingOnly: null == showMissingOnly
          ? _self.showMissingOnly
          : showMissingOnly // ignore: cast_nullable_to_non_nullable
              as bool,
      isUploading: null == isUploading
          ? _self.isUploading
          : isUploading // ignore: cast_nullable_to_non_nullable
              as bool,
      uploadProgress: null == uploadProgress
          ? _self.uploadProgress
          : uploadProgress // ignore: cast_nullable_to_non_nullable
              as double,
      uploadingItemId: freezed == uploadingItemId
          ? _self.uploadingItemId
          : uploadingItemId // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedAudioFile: freezed == selectedAudioFile
          ? _self.selectedAudioFile
          : selectedAudioFile // ignore: cast_nullable_to_non_nullable
              as File?,
      isPreviewPlaying: null == isPreviewPlaying
          ? _self.isPreviewPlaying
          : isPreviewPlaying // ignore: cast_nullable_to_non_nullable
              as bool,
      isRecording: null == isRecording
          ? _self.isRecording
          : isRecording // ignore: cast_nullable_to_non_nullable
              as bool,
      recordingDuration: null == recordingDuration
          ? _self.recordingDuration
          : recordingDuration // ignore: cast_nullable_to_non_nullable
              as int,
      coverageTotal: null == coverageTotal
          ? _self.coverageTotal
          : coverageTotal // ignore: cast_nullable_to_non_nullable
              as int,
      coverageUploaded: null == coverageUploaded
          ? _self.coverageUploaded
          : coverageUploaded // ignore: cast_nullable_to_non_nullable
              as int,
      lessonCoverageMap: null == lessonCoverageMap
          ? _self.lessonCoverageMap
          : lessonCoverageMap // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
      lessonCustomItemCounts: null == lessonCustomItemCounts
          ? _self.lessonCustomItemCounts
          : lessonCustomItemCounts // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      successMessage: freezed == successMessage
          ? _self.successMessage
          : successMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [QaidaAdminState].
extension QaidaAdminStatePatterns on QaidaAdminState {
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
    TResult Function(_QaidaAdminState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaAdminState() when $default != null:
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
    TResult Function(_QaidaAdminState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaAdminState():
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
    TResult? Function(_QaidaAdminState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaAdminState() when $default != null:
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
            bool isAdmin,
            bool isStudioMode,
            bool showMissingOnly,
            bool isUploading,
            double uploadProgress,
            String? uploadingItemId,
            File? selectedAudioFile,
            bool isPreviewPlaying,
            bool isRecording,
            int recordingDuration,
            int coverageTotal,
            int coverageUploaded,
            Map<String, int> lessonCoverageMap,
            Map<String, int> lessonCustomItemCounts,
            String? errorMessage,
            String? successMessage)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaAdminState() when $default != null:
        return $default(
            _that.isAdmin,
            _that.isStudioMode,
            _that.showMissingOnly,
            _that.isUploading,
            _that.uploadProgress,
            _that.uploadingItemId,
            _that.selectedAudioFile,
            _that.isPreviewPlaying,
            _that.isRecording,
            _that.recordingDuration,
            _that.coverageTotal,
            _that.coverageUploaded,
            _that.lessonCoverageMap,
            _that.lessonCustomItemCounts,
            _that.errorMessage,
            _that.successMessage);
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
            bool isAdmin,
            bool isStudioMode,
            bool showMissingOnly,
            bool isUploading,
            double uploadProgress,
            String? uploadingItemId,
            File? selectedAudioFile,
            bool isPreviewPlaying,
            bool isRecording,
            int recordingDuration,
            int coverageTotal,
            int coverageUploaded,
            Map<String, int> lessonCoverageMap,
            Map<String, int> lessonCustomItemCounts,
            String? errorMessage,
            String? successMessage)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaAdminState():
        return $default(
            _that.isAdmin,
            _that.isStudioMode,
            _that.showMissingOnly,
            _that.isUploading,
            _that.uploadProgress,
            _that.uploadingItemId,
            _that.selectedAudioFile,
            _that.isPreviewPlaying,
            _that.isRecording,
            _that.recordingDuration,
            _that.coverageTotal,
            _that.coverageUploaded,
            _that.lessonCoverageMap,
            _that.lessonCustomItemCounts,
            _that.errorMessage,
            _that.successMessage);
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
            bool isAdmin,
            bool isStudioMode,
            bool showMissingOnly,
            bool isUploading,
            double uploadProgress,
            String? uploadingItemId,
            File? selectedAudioFile,
            bool isPreviewPlaying,
            bool isRecording,
            int recordingDuration,
            int coverageTotal,
            int coverageUploaded,
            Map<String, int> lessonCoverageMap,
            Map<String, int> lessonCustomItemCounts,
            String? errorMessage,
            String? successMessage)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaAdminState() when $default != null:
        return $default(
            _that.isAdmin,
            _that.isStudioMode,
            _that.showMissingOnly,
            _that.isUploading,
            _that.uploadProgress,
            _that.uploadingItemId,
            _that.selectedAudioFile,
            _that.isPreviewPlaying,
            _that.isRecording,
            _that.recordingDuration,
            _that.coverageTotal,
            _that.coverageUploaded,
            _that.lessonCoverageMap,
            _that.lessonCustomItemCounts,
            _that.errorMessage,
            _that.successMessage);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _QaidaAdminState implements QaidaAdminState {
  const _QaidaAdminState(
      {this.isAdmin = false,
      this.isStudioMode = false,
      this.showMissingOnly = false,
      this.isUploading = false,
      this.uploadProgress = 0.0,
      this.uploadingItemId,
      this.selectedAudioFile,
      this.isPreviewPlaying = false,
      this.isRecording = false,
      this.recordingDuration = 0,
      this.coverageTotal = 0,
      this.coverageUploaded = 0,
      Map<String, int> lessonCoverageMap = const {},
      Map<String, int> lessonCustomItemCounts = const {},
      this.errorMessage,
      this.successMessage})
      : _lessonCoverageMap = lessonCoverageMap,
        _lessonCustomItemCounts = lessonCustomItemCounts;

  @override
  @JsonKey()
  final bool isAdmin;
  @override
  @JsonKey()
  final bool isStudioMode;
  @override
  @JsonKey()
  final bool showMissingOnly;
  @override
  @JsonKey()
  final bool isUploading;
  @override
  @JsonKey()
  final double uploadProgress;
  @override
  final String? uploadingItemId;
  @override
  final File? selectedAudioFile;
  @override
  @JsonKey()
  final bool isPreviewPlaying;
  @override
  @JsonKey()
  final bool isRecording;
  @override
  @JsonKey()
  final int recordingDuration;
  @override
  @JsonKey()
  final int coverageTotal;
  @override
  @JsonKey()
  final int coverageUploaded;
  final Map<String, int> _lessonCoverageMap;
  @override
  @JsonKey()
  Map<String, int> get lessonCoverageMap {
    if (_lessonCoverageMap is EqualUnmodifiableMapView)
      return _lessonCoverageMap;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_lessonCoverageMap);
  }

  final Map<String, int> _lessonCustomItemCounts;
  @override
  @JsonKey()
  Map<String, int> get lessonCustomItemCounts {
    if (_lessonCustomItemCounts is EqualUnmodifiableMapView)
      return _lessonCustomItemCounts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_lessonCustomItemCounts);
  }

  @override
  final String? errorMessage;
  @override
  final String? successMessage;

  /// Create a copy of QaidaAdminState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$QaidaAdminStateCopyWith<_QaidaAdminState> get copyWith =>
      __$QaidaAdminStateCopyWithImpl<_QaidaAdminState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _QaidaAdminState &&
            (identical(other.isAdmin, isAdmin) || other.isAdmin == isAdmin) &&
            (identical(other.isStudioMode, isStudioMode) ||
                other.isStudioMode == isStudioMode) &&
            (identical(other.showMissingOnly, showMissingOnly) ||
                other.showMissingOnly == showMissingOnly) &&
            (identical(other.isUploading, isUploading) ||
                other.isUploading == isUploading) &&
            (identical(other.uploadProgress, uploadProgress) ||
                other.uploadProgress == uploadProgress) &&
            (identical(other.uploadingItemId, uploadingItemId) ||
                other.uploadingItemId == uploadingItemId) &&
            (identical(other.selectedAudioFile, selectedAudioFile) ||
                other.selectedAudioFile == selectedAudioFile) &&
            (identical(other.isPreviewPlaying, isPreviewPlaying) ||
                other.isPreviewPlaying == isPreviewPlaying) &&
            (identical(other.isRecording, isRecording) ||
                other.isRecording == isRecording) &&
            (identical(other.recordingDuration, recordingDuration) ||
                other.recordingDuration == recordingDuration) &&
            (identical(other.coverageTotal, coverageTotal) ||
                other.coverageTotal == coverageTotal) &&
            (identical(other.coverageUploaded, coverageUploaded) ||
                other.coverageUploaded == coverageUploaded) &&
            const DeepCollectionEquality()
                .equals(other.lessonCoverageMap, _lessonCoverageMap) &&
            const DeepCollectionEquality().equals(
                other.lessonCustomItemCounts, _lessonCustomItemCounts) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.successMessage, successMessage) ||
                other.successMessage == successMessage));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        isAdmin,
        isStudioMode,
        showMissingOnly,
        isUploading,
        uploadProgress,
        uploadingItemId,
        selectedAudioFile,
        isPreviewPlaying,
        isRecording,
        recordingDuration,
        coverageTotal,
        coverageUploaded,
        const DeepCollectionEquality().hash(_lessonCoverageMap),
        const DeepCollectionEquality().hash(_lessonCustomItemCounts),
        errorMessage,
        successMessage);
  }

  @override
  String toString() {
    return 'QaidaAdminState(isAdmin: $isAdmin, isStudioMode: $isStudioMode, showMissingOnly: $showMissingOnly, isUploading: $isUploading, uploadProgress: $uploadProgress, uploadingItemId: $uploadingItemId, selectedAudioFile: $selectedAudioFile, isPreviewPlaying: $isPreviewPlaying, isRecording: $isRecording, recordingDuration: $recordingDuration, coverageTotal: $coverageTotal, coverageUploaded: $coverageUploaded, lessonCoverageMap: $lessonCoverageMap, lessonCustomItemCounts: $lessonCustomItemCounts, errorMessage: $errorMessage, successMessage: $successMessage)';
  }
}

/// @nodoc
abstract mixin class _$QaidaAdminStateCopyWith<$Res>
    implements $QaidaAdminStateCopyWith<$Res> {
  factory _$QaidaAdminStateCopyWith(
          _QaidaAdminState value, $Res Function(_QaidaAdminState) _then) =
      __$QaidaAdminStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {bool isAdmin,
      bool isStudioMode,
      bool showMissingOnly,
      bool isUploading,
      double uploadProgress,
      String? uploadingItemId,
      File? selectedAudioFile,
      bool isPreviewPlaying,
      bool isRecording,
      int recordingDuration,
      int coverageTotal,
      int coverageUploaded,
      Map<String, int> lessonCoverageMap,
      Map<String, int> lessonCustomItemCounts,
      String? errorMessage,
      String? successMessage});
}

/// @nodoc
class __$QaidaAdminStateCopyWithImpl<$Res>
    implements _$QaidaAdminStateCopyWith<$Res> {
  __$QaidaAdminStateCopyWithImpl(this._self, this._then);

  final _QaidaAdminState _self;
  final $Res Function(_QaidaAdminState) _then;

  /// Create a copy of QaidaAdminState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isAdmin = null,
    Object? isStudioMode = null,
    Object? showMissingOnly = null,
    Object? isUploading = null,
    Object? uploadProgress = null,
    Object? uploadingItemId = freezed,
    Object? selectedAudioFile = freezed,
    Object? isPreviewPlaying = null,
    Object? isRecording = null,
    Object? recordingDuration = null,
    Object? coverageTotal = null,
    Object? coverageUploaded = null,
    Object? lessonCoverageMap = null,
    Object? lessonCustomItemCounts = null,
    Object? errorMessage = freezed,
    Object? successMessage = freezed,
  }) {
    return _then(_QaidaAdminState(
      isAdmin: null == isAdmin
          ? _self.isAdmin
          : isAdmin // ignore: cast_nullable_to_non_nullable
              as bool,
      isStudioMode: null == isStudioMode
          ? _self.isStudioMode
          : isStudioMode // ignore: cast_nullable_to_non_nullable
              as bool,
      showMissingOnly: null == showMissingOnly
          ? _self.showMissingOnly
          : showMissingOnly // ignore: cast_nullable_to_non_nullable
              as bool,
      isUploading: null == isUploading
          ? _self.isUploading
          : isUploading // ignore: cast_nullable_to_non_nullable
              as bool,
      uploadProgress: null == uploadProgress
          ? _self.uploadProgress
          : uploadProgress // ignore: cast_nullable_to_non_nullable
              as double,
      uploadingItemId: freezed == uploadingItemId
          ? _self.uploadingItemId
          : uploadingItemId // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedAudioFile: freezed == selectedAudioFile
          ? _self.selectedAudioFile
          : selectedAudioFile // ignore: cast_nullable_to_non_nullable
              as File?,
      isPreviewPlaying: null == isPreviewPlaying
          ? _self.isPreviewPlaying
          : isPreviewPlaying // ignore: cast_nullable_to_non_nullable
              as bool,
      isRecording: null == isRecording
          ? _self.isRecording
          : isRecording // ignore: cast_nullable_to_non_nullable
              as bool,
      recordingDuration: null == recordingDuration
          ? _self.recordingDuration
          : recordingDuration // ignore: cast_nullable_to_non_nullable
              as int,
      coverageTotal: null == coverageTotal
          ? _self.coverageTotal
          : coverageTotal // ignore: cast_nullable_to_non_nullable
              as int,
      coverageUploaded: null == coverageUploaded
          ? _self.coverageUploaded
          : coverageUploaded // ignore: cast_nullable_to_non_nullable
              as int,
      lessonCoverageMap: null == lessonCoverageMap
          ? _self._lessonCoverageMap
          : lessonCoverageMap // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
      lessonCustomItemCounts: null == lessonCustomItemCounts
          ? _self._lessonCustomItemCounts
          : lessonCustomItemCounts // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      successMessage: freezed == successMessage
          ? _self.successMessage
          : successMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
