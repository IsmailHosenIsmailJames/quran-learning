// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'qaida_lesson_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QaidaLessonState {
  QaidaLesson? get lesson;
  bool get isLoading;
  String get scriptType;
  bool get showTransliteration;
  bool get showTajweedColors;
  String? get activePlayingItemId;
  bool get isPlaying;
  bool get isSequencePlaying;
  double get playbackSpeed;
  int get repeatCount;
  Map<String, QaidaAudioEntry> get manifest;
  QaidaLessonProgress? get progress;
  Map<String, int> get practiceCounts;
  bool get isFullyDownloaded;
  bool get isDownloading;
  double get downloadProgress;
  String get activeReciterId;
  bool get isLessonReciterOverride;
  String? get activeReciterName;
  String? get errorMessage;

  /// Create a copy of QaidaLessonState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QaidaLessonStateCopyWith<QaidaLessonState> get copyWith =>
      _$QaidaLessonStateCopyWithImpl<QaidaLessonState>(
          this as QaidaLessonState, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as QaidaLessonState;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QaidaLessonState &&
            (identical(other.lesson, _this.lesson) ||
                other.lesson == _this.lesson) &&
            (identical(other.isLoading, _this.isLoading) ||
                other.isLoading == _this.isLoading) &&
            (identical(other.scriptType, _this.scriptType) ||
                other.scriptType == _this.scriptType) &&
            (identical(other.showTransliteration, _this.showTransliteration) ||
                other.showTransliteration == _this.showTransliteration) &&
            (identical(other.showTajweedColors, _this.showTajweedColors) ||
                other.showTajweedColors == _this.showTajweedColors) &&
            (identical(other.activePlayingItemId, _this.activePlayingItemId) ||
                other.activePlayingItemId == _this.activePlayingItemId) &&
            (identical(other.isPlaying, _this.isPlaying) ||
                other.isPlaying == _this.isPlaying) &&
            (identical(other.isSequencePlaying, _this.isSequencePlaying) ||
                other.isSequencePlaying == _this.isSequencePlaying) &&
            (identical(other.playbackSpeed, _this.playbackSpeed) ||
                other.playbackSpeed == _this.playbackSpeed) &&
            (identical(other.repeatCount, _this.repeatCount) ||
                other.repeatCount == _this.repeatCount) &&
            const DeepCollectionEquality()
                .equals(other.manifest, _this.manifest) &&
            (identical(other.progress, _this.progress) ||
                other.progress == _this.progress) &&
            const DeepCollectionEquality()
                .equals(other.practiceCounts, _this.practiceCounts) &&
            (identical(other.isFullyDownloaded, _this.isFullyDownloaded) ||
                other.isFullyDownloaded == _this.isFullyDownloaded) &&
            (identical(other.isDownloading, _this.isDownloading) ||
                other.isDownloading == _this.isDownloading) &&
            (identical(other.downloadProgress, _this.downloadProgress) ||
                other.downloadProgress == _this.downloadProgress) &&
            (identical(other.activeReciterId, _this.activeReciterId) ||
                other.activeReciterId == _this.activeReciterId) &&
            (identical(other.isLessonReciterOverride,
                    _this.isLessonReciterOverride) ||
                other.isLessonReciterOverride ==
                    _this.isLessonReciterOverride) &&
            (identical(other.activeReciterName, _this.activeReciterName) ||
                other.activeReciterName == _this.activeReciterName) &&
            (identical(other.errorMessage, _this.errorMessage) ||
                other.errorMessage == _this.errorMessage));
  }

  @override
  int get hashCode {
    final _this = this as QaidaLessonState;
    return Object.hashAll([
      runtimeType,
      _this.lesson,
      _this.isLoading,
      _this.scriptType,
      _this.showTransliteration,
      _this.showTajweedColors,
      _this.activePlayingItemId,
      _this.isPlaying,
      _this.isSequencePlaying,
      _this.playbackSpeed,
      _this.repeatCount,
      const DeepCollectionEquality().hash(_this.manifest),
      _this.progress,
      const DeepCollectionEquality().hash(_this.practiceCounts),
      _this.isFullyDownloaded,
      _this.isDownloading,
      _this.downloadProgress,
      _this.activeReciterId,
      _this.isLessonReciterOverride,
      _this.activeReciterName,
      _this.errorMessage
    ]);
  }

  @override
  String toString() {
    final _this = this as QaidaLessonState;
    return 'QaidaLessonState(lesson: ${_this.lesson}, isLoading: ${_this.isLoading}, scriptType: ${_this.scriptType}, showTransliteration: ${_this.showTransliteration}, showTajweedColors: ${_this.showTajweedColors}, activePlayingItemId: ${_this.activePlayingItemId}, isPlaying: ${_this.isPlaying}, isSequencePlaying: ${_this.isSequencePlaying}, playbackSpeed: ${_this.playbackSpeed}, repeatCount: ${_this.repeatCount}, manifest: ${_this.manifest}, progress: ${_this.progress}, practiceCounts: ${_this.practiceCounts}, isFullyDownloaded: ${_this.isFullyDownloaded}, isDownloading: ${_this.isDownloading}, downloadProgress: ${_this.downloadProgress}, activeReciterId: ${_this.activeReciterId}, isLessonReciterOverride: ${_this.isLessonReciterOverride}, activeReciterName: ${_this.activeReciterName}, errorMessage: ${_this.errorMessage})';
  }
}

/// @nodoc
abstract mixin class $QaidaLessonStateCopyWith<$Res> {
  factory $QaidaLessonStateCopyWith(
          QaidaLessonState value, $Res Function(QaidaLessonState) _then) =
      _$QaidaLessonStateCopyWithImpl;
  @useResult
  $Res call(
      {QaidaLesson? lesson,
      bool isLoading,
      String scriptType,
      bool showTransliteration,
      bool showTajweedColors,
      String? activePlayingItemId,
      bool isPlaying,
      bool isSequencePlaying,
      double playbackSpeed,
      int repeatCount,
      Map<String, QaidaAudioEntry> manifest,
      QaidaLessonProgress? progress,
      Map<String, int> practiceCounts,
      bool isFullyDownloaded,
      bool isDownloading,
      double downloadProgress,
      String activeReciterId,
      bool isLessonReciterOverride,
      String? activeReciterName,
      String? errorMessage});

  $QaidaLessonCopyWith<$Res>? get lesson;
  $QaidaLessonProgressCopyWith<$Res>? get progress;
}

/// @nodoc
class _$QaidaLessonStateCopyWithImpl<$Res>
    implements $QaidaLessonStateCopyWith<$Res> {
  _$QaidaLessonStateCopyWithImpl(this._self, this._then);

  final QaidaLessonState _self;
  final $Res Function(QaidaLessonState) _then;

  /// Create a copy of QaidaLessonState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? lesson = freezed,
    Object? isLoading = null,
    Object? scriptType = null,
    Object? showTransliteration = null,
    Object? showTajweedColors = null,
    Object? activePlayingItemId = freezed,
    Object? isPlaying = null,
    Object? isSequencePlaying = null,
    Object? playbackSpeed = null,
    Object? repeatCount = null,
    Object? manifest = null,
    Object? progress = freezed,
    Object? practiceCounts = null,
    Object? isFullyDownloaded = null,
    Object? isDownloading = null,
    Object? downloadProgress = null,
    Object? activeReciterId = null,
    Object? isLessonReciterOverride = null,
    Object? activeReciterName = freezed,
    Object? errorMessage = freezed,
  }) {
    return _then(QaidaLessonState(
      lesson: freezed == lesson
          ? _self.lesson
          : lesson // ignore: cast_nullable_to_non_nullable
              as QaidaLesson?,
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      scriptType: null == scriptType
          ? _self.scriptType
          : scriptType // ignore: cast_nullable_to_non_nullable
              as String,
      showTransliteration: null == showTransliteration
          ? _self.showTransliteration
          : showTransliteration // ignore: cast_nullable_to_non_nullable
              as bool,
      showTajweedColors: null == showTajweedColors
          ? _self.showTajweedColors
          : showTajweedColors // ignore: cast_nullable_to_non_nullable
              as bool,
      activePlayingItemId: freezed == activePlayingItemId
          ? _self.activePlayingItemId
          : activePlayingItemId // ignore: cast_nullable_to_non_nullable
              as String?,
      isPlaying: null == isPlaying
          ? _self.isPlaying
          : isPlaying // ignore: cast_nullable_to_non_nullable
              as bool,
      isSequencePlaying: null == isSequencePlaying
          ? _self.isSequencePlaying
          : isSequencePlaying // ignore: cast_nullable_to_non_nullable
              as bool,
      playbackSpeed: null == playbackSpeed
          ? _self.playbackSpeed
          : playbackSpeed // ignore: cast_nullable_to_non_nullable
              as double,
      repeatCount: null == repeatCount
          ? _self.repeatCount
          : repeatCount // ignore: cast_nullable_to_non_nullable
              as int,
      manifest: null == manifest
          ? _self.manifest
          : manifest // ignore: cast_nullable_to_non_nullable
              as Map<String, QaidaAudioEntry>,
      progress: freezed == progress
          ? _self.progress
          : progress // ignore: cast_nullable_to_non_nullable
              as QaidaLessonProgress?,
      practiceCounts: null == practiceCounts
          ? _self.practiceCounts
          : practiceCounts // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
      isFullyDownloaded: null == isFullyDownloaded
          ? _self.isFullyDownloaded
          : isFullyDownloaded // ignore: cast_nullable_to_non_nullable
              as bool,
      isDownloading: null == isDownloading
          ? _self.isDownloading
          : isDownloading // ignore: cast_nullable_to_non_nullable
              as bool,
      downloadProgress: null == downloadProgress
          ? _self.downloadProgress
          : downloadProgress // ignore: cast_nullable_to_non_nullable
              as double,
      activeReciterId: null == activeReciterId
          ? _self.activeReciterId
          : activeReciterId // ignore: cast_nullable_to_non_nullable
              as String,
      isLessonReciterOverride: null == isLessonReciterOverride
          ? _self.isLessonReciterOverride
          : isLessonReciterOverride // ignore: cast_nullable_to_non_nullable
              as bool,
      activeReciterName: freezed == activeReciterName
          ? _self.activeReciterName
          : activeReciterName // ignore: cast_nullable_to_non_nullable
              as String?,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of QaidaLessonState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $QaidaLessonCopyWith<$Res>? get lesson {
    if (_self.lesson == null) {
      return null;
    }

    return $QaidaLessonCopyWith<$Res>(_self.lesson!, (value) {
      return _then(_self.copyWith(lesson: value));
    });
  }

  /// Create a copy of QaidaLessonState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $QaidaLessonProgressCopyWith<$Res>? get progress {
    if (_self.progress == null) {
      return null;
    }

    return $QaidaLessonProgressCopyWith<$Res>(_self.progress!, (value) {
      return _then(_self.copyWith(progress: value));
    });
  }
}

/// Adds pattern-matching-related methods to [QaidaLessonState].
extension QaidaLessonStatePatterns on QaidaLessonState {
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
    TResult Function(_QaidaLessonState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaLessonState() when $default != null:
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
    TResult Function(_QaidaLessonState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaLessonState():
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
    TResult? Function(_QaidaLessonState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaLessonState() when $default != null:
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
            QaidaLesson? lesson,
            bool isLoading,
            String scriptType,
            bool showTransliteration,
            bool showTajweedColors,
            String? activePlayingItemId,
            bool isPlaying,
            bool isSequencePlaying,
            double playbackSpeed,
            int repeatCount,
            Map<String, QaidaAudioEntry> manifest,
            QaidaLessonProgress? progress,
            Map<String, int> practiceCounts,
            bool isFullyDownloaded,
            bool isDownloading,
            double downloadProgress,
            String activeReciterId,
            bool isLessonReciterOverride,
            String? activeReciterName,
            String? errorMessage)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaLessonState() when $default != null:
        return $default(
            _that.lesson,
            _that.isLoading,
            _that.scriptType,
            _that.showTransliteration,
            _that.showTajweedColors,
            _that.activePlayingItemId,
            _that.isPlaying,
            _that.isSequencePlaying,
            _that.playbackSpeed,
            _that.repeatCount,
            _that.manifest,
            _that.progress,
            _that.practiceCounts,
            _that.isFullyDownloaded,
            _that.isDownloading,
            _that.downloadProgress,
            _that.activeReciterId,
            _that.isLessonReciterOverride,
            _that.activeReciterName,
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
            QaidaLesson? lesson,
            bool isLoading,
            String scriptType,
            bool showTransliteration,
            bool showTajweedColors,
            String? activePlayingItemId,
            bool isPlaying,
            bool isSequencePlaying,
            double playbackSpeed,
            int repeatCount,
            Map<String, QaidaAudioEntry> manifest,
            QaidaLessonProgress? progress,
            Map<String, int> practiceCounts,
            bool isFullyDownloaded,
            bool isDownloading,
            double downloadProgress,
            String activeReciterId,
            bool isLessonReciterOverride,
            String? activeReciterName,
            String? errorMessage)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaLessonState():
        return $default(
            _that.lesson,
            _that.isLoading,
            _that.scriptType,
            _that.showTransliteration,
            _that.showTajweedColors,
            _that.activePlayingItemId,
            _that.isPlaying,
            _that.isSequencePlaying,
            _that.playbackSpeed,
            _that.repeatCount,
            _that.manifest,
            _that.progress,
            _that.practiceCounts,
            _that.isFullyDownloaded,
            _that.isDownloading,
            _that.downloadProgress,
            _that.activeReciterId,
            _that.isLessonReciterOverride,
            _that.activeReciterName,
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
            QaidaLesson? lesson,
            bool isLoading,
            String scriptType,
            bool showTransliteration,
            bool showTajweedColors,
            String? activePlayingItemId,
            bool isPlaying,
            bool isSequencePlaying,
            double playbackSpeed,
            int repeatCount,
            Map<String, QaidaAudioEntry> manifest,
            QaidaLessonProgress? progress,
            Map<String, int> practiceCounts,
            bool isFullyDownloaded,
            bool isDownloading,
            double downloadProgress,
            String activeReciterId,
            bool isLessonReciterOverride,
            String? activeReciterName,
            String? errorMessage)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaLessonState() when $default != null:
        return $default(
            _that.lesson,
            _that.isLoading,
            _that.scriptType,
            _that.showTransliteration,
            _that.showTajweedColors,
            _that.activePlayingItemId,
            _that.isPlaying,
            _that.isSequencePlaying,
            _that.playbackSpeed,
            _that.repeatCount,
            _that.manifest,
            _that.progress,
            _that.practiceCounts,
            _that.isFullyDownloaded,
            _that.isDownloading,
            _that.downloadProgress,
            _that.activeReciterId,
            _that.isLessonReciterOverride,
            _that.activeReciterName,
            _that.errorMessage);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _QaidaLessonState implements QaidaLessonState {
  const _QaidaLessonState(
      {this.lesson,
      this.isLoading = true,
      this.scriptType = "indopak",
      this.showTransliteration = true,
      this.showTajweedColors = true,
      this.activePlayingItemId,
      this.isPlaying = false,
      this.isSequencePlaying = false,
      this.playbackSpeed = 1.0,
      this.repeatCount = 1,
      Map<String, QaidaAudioEntry> manifest = const {},
      this.progress,
      Map<String, int> practiceCounts = const {},
      this.isFullyDownloaded = false,
      this.isDownloading = false,
      this.downloadProgress = 0.0,
      this.activeReciterId = "default",
      this.isLessonReciterOverride = false,
      this.activeReciterName,
      this.errorMessage})
      : _manifest = manifest,
        _practiceCounts = practiceCounts;

  @override
  final QaidaLesson? lesson;
  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final String scriptType;
  @override
  @JsonKey()
  final bool showTransliteration;
  @override
  @JsonKey()
  final bool showTajweedColors;
  @override
  final String? activePlayingItemId;
  @override
  @JsonKey()
  final bool isPlaying;
  @override
  @JsonKey()
  final bool isSequencePlaying;
  @override
  @JsonKey()
  final double playbackSpeed;
  @override
  @JsonKey()
  final int repeatCount;
  final Map<String, QaidaAudioEntry> _manifest;
  @override
  @JsonKey()
  Map<String, QaidaAudioEntry> get manifest {
    if (_manifest is EqualUnmodifiableMapView) return _manifest;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_manifest);
  }

  @override
  final QaidaLessonProgress? progress;
  final Map<String, int> _practiceCounts;
  @override
  @JsonKey()
  Map<String, int> get practiceCounts {
    if (_practiceCounts is EqualUnmodifiableMapView) return _practiceCounts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_practiceCounts);
  }

  @override
  @JsonKey()
  final bool isFullyDownloaded;
  @override
  @JsonKey()
  final bool isDownloading;
  @override
  @JsonKey()
  final double downloadProgress;
  @override
  @JsonKey()
  final String activeReciterId;
  @override
  @JsonKey()
  final bool isLessonReciterOverride;
  @override
  final String? activeReciterName;
  @override
  final String? errorMessage;

  /// Create a copy of QaidaLessonState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$QaidaLessonStateCopyWith<_QaidaLessonState> get copyWith =>
      __$QaidaLessonStateCopyWithImpl<_QaidaLessonState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _QaidaLessonState &&
            (identical(other.lesson, lesson) || other.lesson == lesson) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.scriptType, scriptType) ||
                other.scriptType == scriptType) &&
            (identical(other.showTransliteration, showTransliteration) ||
                other.showTransliteration == showTransliteration) &&
            (identical(other.showTajweedColors, showTajweedColors) ||
                other.showTajweedColors == showTajweedColors) &&
            (identical(other.activePlayingItemId, activePlayingItemId) ||
                other.activePlayingItemId == activePlayingItemId) &&
            (identical(other.isPlaying, isPlaying) ||
                other.isPlaying == isPlaying) &&
            (identical(other.isSequencePlaying, isSequencePlaying) ||
                other.isSequencePlaying == isSequencePlaying) &&
            (identical(other.playbackSpeed, playbackSpeed) ||
                other.playbackSpeed == playbackSpeed) &&
            (identical(other.repeatCount, repeatCount) ||
                other.repeatCount == repeatCount) &&
            const DeepCollectionEquality().equals(other.manifest, _manifest) &&
            (identical(other.progress, progress) ||
                other.progress == progress) &&
            const DeepCollectionEquality()
                .equals(other.practiceCounts, _practiceCounts) &&
            (identical(other.isFullyDownloaded, isFullyDownloaded) ||
                other.isFullyDownloaded == isFullyDownloaded) &&
            (identical(other.isDownloading, isDownloading) ||
                other.isDownloading == isDownloading) &&
            (identical(other.downloadProgress, downloadProgress) ||
                other.downloadProgress == downloadProgress) &&
            (identical(other.activeReciterId, activeReciterId) ||
                other.activeReciterId == activeReciterId) &&
            (identical(
                    other.isLessonReciterOverride, isLessonReciterOverride) ||
                other.isLessonReciterOverride == isLessonReciterOverride) &&
            (identical(other.activeReciterName, activeReciterName) ||
                other.activeReciterName == activeReciterName) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode {
    return Object.hashAll([
      runtimeType,
      lesson,
      isLoading,
      scriptType,
      showTransliteration,
      showTajweedColors,
      activePlayingItemId,
      isPlaying,
      isSequencePlaying,
      playbackSpeed,
      repeatCount,
      const DeepCollectionEquality().hash(_manifest),
      progress,
      const DeepCollectionEquality().hash(_practiceCounts),
      isFullyDownloaded,
      isDownloading,
      downloadProgress,
      activeReciterId,
      isLessonReciterOverride,
      activeReciterName,
      errorMessage
    ]);
  }

  @override
  String toString() {
    return 'QaidaLessonState(lesson: $lesson, isLoading: $isLoading, scriptType: $scriptType, showTransliteration: $showTransliteration, showTajweedColors: $showTajweedColors, activePlayingItemId: $activePlayingItemId, isPlaying: $isPlaying, isSequencePlaying: $isSequencePlaying, playbackSpeed: $playbackSpeed, repeatCount: $repeatCount, manifest: $manifest, progress: $progress, practiceCounts: $practiceCounts, isFullyDownloaded: $isFullyDownloaded, isDownloading: $isDownloading, downloadProgress: $downloadProgress, activeReciterId: $activeReciterId, isLessonReciterOverride: $isLessonReciterOverride, activeReciterName: $activeReciterName, errorMessage: $errorMessage)';
  }
}

/// @nodoc
abstract mixin class _$QaidaLessonStateCopyWith<$Res>
    implements $QaidaLessonStateCopyWith<$Res> {
  factory _$QaidaLessonStateCopyWith(
          _QaidaLessonState value, $Res Function(_QaidaLessonState) _then) =
      __$QaidaLessonStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {QaidaLesson? lesson,
      bool isLoading,
      String scriptType,
      bool showTransliteration,
      bool showTajweedColors,
      String? activePlayingItemId,
      bool isPlaying,
      bool isSequencePlaying,
      double playbackSpeed,
      int repeatCount,
      Map<String, QaidaAudioEntry> manifest,
      QaidaLessonProgress? progress,
      Map<String, int> practiceCounts,
      bool isFullyDownloaded,
      bool isDownloading,
      double downloadProgress,
      String activeReciterId,
      bool isLessonReciterOverride,
      String? activeReciterName,
      String? errorMessage});

  @override
  $QaidaLessonCopyWith<$Res>? get lesson;
  @override
  $QaidaLessonProgressCopyWith<$Res>? get progress;
}

/// @nodoc
class __$QaidaLessonStateCopyWithImpl<$Res>
    implements _$QaidaLessonStateCopyWith<$Res> {
  __$QaidaLessonStateCopyWithImpl(this._self, this._then);

  final _QaidaLessonState _self;
  final $Res Function(_QaidaLessonState) _then;

  /// Create a copy of QaidaLessonState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? lesson = freezed,
    Object? isLoading = null,
    Object? scriptType = null,
    Object? showTransliteration = null,
    Object? showTajweedColors = null,
    Object? activePlayingItemId = freezed,
    Object? isPlaying = null,
    Object? isSequencePlaying = null,
    Object? playbackSpeed = null,
    Object? repeatCount = null,
    Object? manifest = null,
    Object? progress = freezed,
    Object? practiceCounts = null,
    Object? isFullyDownloaded = null,
    Object? isDownloading = null,
    Object? downloadProgress = null,
    Object? activeReciterId = null,
    Object? isLessonReciterOverride = null,
    Object? activeReciterName = freezed,
    Object? errorMessage = freezed,
  }) {
    return _then(_QaidaLessonState(
      lesson: freezed == lesson
          ? _self.lesson
          : lesson // ignore: cast_nullable_to_non_nullable
              as QaidaLesson?,
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      scriptType: null == scriptType
          ? _self.scriptType
          : scriptType // ignore: cast_nullable_to_non_nullable
              as String,
      showTransliteration: null == showTransliteration
          ? _self.showTransliteration
          : showTransliteration // ignore: cast_nullable_to_non_nullable
              as bool,
      showTajweedColors: null == showTajweedColors
          ? _self.showTajweedColors
          : showTajweedColors // ignore: cast_nullable_to_non_nullable
              as bool,
      activePlayingItemId: freezed == activePlayingItemId
          ? _self.activePlayingItemId
          : activePlayingItemId // ignore: cast_nullable_to_non_nullable
              as String?,
      isPlaying: null == isPlaying
          ? _self.isPlaying
          : isPlaying // ignore: cast_nullable_to_non_nullable
              as bool,
      isSequencePlaying: null == isSequencePlaying
          ? _self.isSequencePlaying
          : isSequencePlaying // ignore: cast_nullable_to_non_nullable
              as bool,
      playbackSpeed: null == playbackSpeed
          ? _self.playbackSpeed
          : playbackSpeed // ignore: cast_nullable_to_non_nullable
              as double,
      repeatCount: null == repeatCount
          ? _self.repeatCount
          : repeatCount // ignore: cast_nullable_to_non_nullable
              as int,
      manifest: null == manifest
          ? _self._manifest
          : manifest // ignore: cast_nullable_to_non_nullable
              as Map<String, QaidaAudioEntry>,
      progress: freezed == progress
          ? _self.progress
          : progress // ignore: cast_nullable_to_non_nullable
              as QaidaLessonProgress?,
      practiceCounts: null == practiceCounts
          ? _self._practiceCounts
          : practiceCounts // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
      isFullyDownloaded: null == isFullyDownloaded
          ? _self.isFullyDownloaded
          : isFullyDownloaded // ignore: cast_nullable_to_non_nullable
              as bool,
      isDownloading: null == isDownloading
          ? _self.isDownloading
          : isDownloading // ignore: cast_nullable_to_non_nullable
              as bool,
      downloadProgress: null == downloadProgress
          ? _self.downloadProgress
          : downloadProgress // ignore: cast_nullable_to_non_nullable
              as double,
      activeReciterId: null == activeReciterId
          ? _self.activeReciterId
          : activeReciterId // ignore: cast_nullable_to_non_nullable
              as String,
      isLessonReciterOverride: null == isLessonReciterOverride
          ? _self.isLessonReciterOverride
          : isLessonReciterOverride // ignore: cast_nullable_to_non_nullable
              as bool,
      activeReciterName: freezed == activeReciterName
          ? _self.activeReciterName
          : activeReciterName // ignore: cast_nullable_to_non_nullable
              as String?,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of QaidaLessonState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $QaidaLessonCopyWith<$Res>? get lesson {
    if (_self.lesson == null) {
      return null;
    }

    return $QaidaLessonCopyWith<$Res>(_self.lesson!, (value) {
      return _then(_self.copyWith(lesson: value));
    });
  }

  /// Create a copy of QaidaLessonState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $QaidaLessonProgressCopyWith<$Res>? get progress {
    if (_self.progress == null) {
      return null;
    }

    return $QaidaLessonProgressCopyWith<$Res>(_self.progress!, (value) {
      return _then(_self.copyWith(progress: value));
    });
  }
}

// dart format on
