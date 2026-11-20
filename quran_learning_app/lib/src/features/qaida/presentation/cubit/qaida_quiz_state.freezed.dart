// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'qaida_quiz_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QaidaQuizState {
  QaidaLesson? get lesson;
  QaidaQuizType get quizType;
  int get currentIndex;
  List<QaidaQuizQuestion> get questions;
  int get score;
  List<String> get weakItemIds;
  bool get isAnswered;
  String? get selectedItemId;
  bool get isCompleted;
  int get stars;
  bool get isPlayingAudio;

  /// Create a copy of QaidaQuizState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QaidaQuizStateCopyWith<QaidaQuizState> get copyWith =>
      _$QaidaQuizStateCopyWithImpl<QaidaQuizState>(
          this as QaidaQuizState, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as QaidaQuizState;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QaidaQuizState &&
            (identical(other.lesson, _this.lesson) ||
                other.lesson == _this.lesson) &&
            (identical(other.quizType, _this.quizType) ||
                other.quizType == _this.quizType) &&
            (identical(other.currentIndex, _this.currentIndex) ||
                other.currentIndex == _this.currentIndex) &&
            const DeepCollectionEquality()
                .equals(other.questions, _this.questions) &&
            (identical(other.score, _this.score) ||
                other.score == _this.score) &&
            const DeepCollectionEquality()
                .equals(other.weakItemIds, _this.weakItemIds) &&
            (identical(other.isAnswered, _this.isAnswered) ||
                other.isAnswered == _this.isAnswered) &&
            (identical(other.selectedItemId, _this.selectedItemId) ||
                other.selectedItemId == _this.selectedItemId) &&
            (identical(other.isCompleted, _this.isCompleted) ||
                other.isCompleted == _this.isCompleted) &&
            (identical(other.stars, _this.stars) ||
                other.stars == _this.stars) &&
            (identical(other.isPlayingAudio, _this.isPlayingAudio) ||
                other.isPlayingAudio == _this.isPlayingAudio));
  }

  @override
  int get hashCode {
    final _this = this as QaidaQuizState;
    return Object.hash(
        runtimeType,
        _this.lesson,
        _this.quizType,
        _this.currentIndex,
        const DeepCollectionEquality().hash(_this.questions),
        _this.score,
        const DeepCollectionEquality().hash(_this.weakItemIds),
        _this.isAnswered,
        _this.selectedItemId,
        _this.isCompleted,
        _this.stars,
        _this.isPlayingAudio);
  }

  @override
  String toString() {
    final _this = this as QaidaQuizState;
    return 'QaidaQuizState(lesson: ${_this.lesson}, quizType: ${_this.quizType}, currentIndex: ${_this.currentIndex}, questions: ${_this.questions}, score: ${_this.score}, weakItemIds: ${_this.weakItemIds}, isAnswered: ${_this.isAnswered}, selectedItemId: ${_this.selectedItemId}, isCompleted: ${_this.isCompleted}, stars: ${_this.stars}, isPlayingAudio: ${_this.isPlayingAudio})';
  }
}

/// @nodoc
abstract mixin class $QaidaQuizStateCopyWith<$Res> {
  factory $QaidaQuizStateCopyWith(
          QaidaQuizState value, $Res Function(QaidaQuizState) _then) =
      _$QaidaQuizStateCopyWithImpl;
  @useResult
  $Res call(
      {QaidaLesson? lesson,
      QaidaQuizType quizType,
      int currentIndex,
      List<QaidaQuizQuestion> questions,
      int score,
      List<String> weakItemIds,
      bool isAnswered,
      String? selectedItemId,
      bool isCompleted,
      int stars,
      bool isPlayingAudio});

  $QaidaLessonCopyWith<$Res>? get lesson;
}

/// @nodoc
class _$QaidaQuizStateCopyWithImpl<$Res>
    implements $QaidaQuizStateCopyWith<$Res> {
  _$QaidaQuizStateCopyWithImpl(this._self, this._then);

  final QaidaQuizState _self;
  final $Res Function(QaidaQuizState) _then;

  /// Create a copy of QaidaQuizState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? lesson = freezed,
    Object? quizType = null,
    Object? currentIndex = null,
    Object? questions = null,
    Object? score = null,
    Object? weakItemIds = null,
    Object? isAnswered = null,
    Object? selectedItemId = freezed,
    Object? isCompleted = null,
    Object? stars = null,
    Object? isPlayingAudio = null,
  }) {
    return _then(QaidaQuizState(
      lesson: freezed == lesson
          ? _self.lesson
          : lesson // ignore: cast_nullable_to_non_nullable
              as QaidaLesson?,
      quizType: null == quizType
          ? _self.quizType
          : quizType // ignore: cast_nullable_to_non_nullable
              as QaidaQuizType,
      currentIndex: null == currentIndex
          ? _self.currentIndex
          : currentIndex // ignore: cast_nullable_to_non_nullable
              as int,
      questions: null == questions
          ? _self.questions
          : questions // ignore: cast_nullable_to_non_nullable
              as List<QaidaQuizQuestion>,
      score: null == score
          ? _self.score
          : score // ignore: cast_nullable_to_non_nullable
              as int,
      weakItemIds: null == weakItemIds
          ? _self.weakItemIds
          : weakItemIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      isAnswered: null == isAnswered
          ? _self.isAnswered
          : isAnswered // ignore: cast_nullable_to_non_nullable
              as bool,
      selectedItemId: freezed == selectedItemId
          ? _self.selectedItemId
          : selectedItemId // ignore: cast_nullable_to_non_nullable
              as String?,
      isCompleted: null == isCompleted
          ? _self.isCompleted
          : isCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
      stars: null == stars
          ? _self.stars
          : stars // ignore: cast_nullable_to_non_nullable
              as int,
      isPlayingAudio: null == isPlayingAudio
          ? _self.isPlayingAudio
          : isPlayingAudio // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }

  /// Create a copy of QaidaQuizState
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
}

/// Adds pattern-matching-related methods to [QaidaQuizState].
extension QaidaQuizStatePatterns on QaidaQuizState {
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
    TResult Function(_QaidaQuizState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaQuizState() when $default != null:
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
    TResult Function(_QaidaQuizState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaQuizState():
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
    TResult? Function(_QaidaQuizState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaQuizState() when $default != null:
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
            QaidaQuizType quizType,
            int currentIndex,
            List<QaidaQuizQuestion> questions,
            int score,
            List<String> weakItemIds,
            bool isAnswered,
            String? selectedItemId,
            bool isCompleted,
            int stars,
            bool isPlayingAudio)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QaidaQuizState() when $default != null:
        return $default(
            _that.lesson,
            _that.quizType,
            _that.currentIndex,
            _that.questions,
            _that.score,
            _that.weakItemIds,
            _that.isAnswered,
            _that.selectedItemId,
            _that.isCompleted,
            _that.stars,
            _that.isPlayingAudio);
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
            QaidaQuizType quizType,
            int currentIndex,
            List<QaidaQuizQuestion> questions,
            int score,
            List<String> weakItemIds,
            bool isAnswered,
            String? selectedItemId,
            bool isCompleted,
            int stars,
            bool isPlayingAudio)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaQuizState():
        return $default(
            _that.lesson,
            _that.quizType,
            _that.currentIndex,
            _that.questions,
            _that.score,
            _that.weakItemIds,
            _that.isAnswered,
            _that.selectedItemId,
            _that.isCompleted,
            _that.stars,
            _that.isPlayingAudio);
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
            QaidaQuizType quizType,
            int currentIndex,
            List<QaidaQuizQuestion> questions,
            int score,
            List<String> weakItemIds,
            bool isAnswered,
            String? selectedItemId,
            bool isCompleted,
            int stars,
            bool isPlayingAudio)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QaidaQuizState() when $default != null:
        return $default(
            _that.lesson,
            _that.quizType,
            _that.currentIndex,
            _that.questions,
            _that.score,
            _that.weakItemIds,
            _that.isAnswered,
            _that.selectedItemId,
            _that.isCompleted,
            _that.stars,
            _that.isPlayingAudio);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _QaidaQuizState implements QaidaQuizState {
  const _QaidaQuizState(
      {this.lesson,
      this.quizType = QaidaQuizType.listening,
      this.currentIndex = 0,
      List<QaidaQuizQuestion> questions = const [],
      this.score = 0,
      List<String> weakItemIds = const [],
      this.isAnswered = false,
      this.selectedItemId,
      this.isCompleted = false,
      this.stars = 0,
      this.isPlayingAudio = false})
      : _questions = questions,
        _weakItemIds = weakItemIds;

  @override
  final QaidaLesson? lesson;
  @override
  @JsonKey()
  final QaidaQuizType quizType;
  @override
  @JsonKey()
  final int currentIndex;
  final List<QaidaQuizQuestion> _questions;
  @override
  @JsonKey()
  List<QaidaQuizQuestion> get questions {
    if (_questions is EqualUnmodifiableListView) return _questions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_questions);
  }

  @override
  @JsonKey()
  final int score;
  final List<String> _weakItemIds;
  @override
  @JsonKey()
  List<String> get weakItemIds {
    if (_weakItemIds is EqualUnmodifiableListView) return _weakItemIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_weakItemIds);
  }

  @override
  @JsonKey()
  final bool isAnswered;
  @override
  final String? selectedItemId;
  @override
  @JsonKey()
  final bool isCompleted;
  @override
  @JsonKey()
  final int stars;
  @override
  @JsonKey()
  final bool isPlayingAudio;

  /// Create a copy of QaidaQuizState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$QaidaQuizStateCopyWith<_QaidaQuizState> get copyWith =>
      __$QaidaQuizStateCopyWithImpl<_QaidaQuizState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _QaidaQuizState &&
            (identical(other.lesson, lesson) || other.lesson == lesson) &&
            (identical(other.quizType, quizType) ||
                other.quizType == quizType) &&
            (identical(other.currentIndex, currentIndex) ||
                other.currentIndex == currentIndex) &&
            const DeepCollectionEquality()
                .equals(other.questions, _questions) &&
            (identical(other.score, score) || other.score == score) &&
            const DeepCollectionEquality()
                .equals(other.weakItemIds, _weakItemIds) &&
            (identical(other.isAnswered, isAnswered) ||
                other.isAnswered == isAnswered) &&
            (identical(other.selectedItemId, selectedItemId) ||
                other.selectedItemId == selectedItemId) &&
            (identical(other.isCompleted, isCompleted) ||
                other.isCompleted == isCompleted) &&
            (identical(other.stars, stars) || other.stars == stars) &&
            (identical(other.isPlayingAudio, isPlayingAudio) ||
                other.isPlayingAudio == isPlayingAudio));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        lesson,
        quizType,
        currentIndex,
        const DeepCollectionEquality().hash(_questions),
        score,
        const DeepCollectionEquality().hash(_weakItemIds),
        isAnswered,
        selectedItemId,
        isCompleted,
        stars,
        isPlayingAudio);
  }

  @override
  String toString() {
    return 'QaidaQuizState(lesson: $lesson, quizType: $quizType, currentIndex: $currentIndex, questions: $questions, score: $score, weakItemIds: $weakItemIds, isAnswered: $isAnswered, selectedItemId: $selectedItemId, isCompleted: $isCompleted, stars: $stars, isPlayingAudio: $isPlayingAudio)';
  }
}

/// @nodoc
abstract mixin class _$QaidaQuizStateCopyWith<$Res>
    implements $QaidaQuizStateCopyWith<$Res> {
  factory _$QaidaQuizStateCopyWith(
          _QaidaQuizState value, $Res Function(_QaidaQuizState) _then) =
      __$QaidaQuizStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {QaidaLesson? lesson,
      QaidaQuizType quizType,
      int currentIndex,
      List<QaidaQuizQuestion> questions,
      int score,
      List<String> weakItemIds,
      bool isAnswered,
      String? selectedItemId,
      bool isCompleted,
      int stars,
      bool isPlayingAudio});

  @override
  $QaidaLessonCopyWith<$Res>? get lesson;
}

/// @nodoc
class __$QaidaQuizStateCopyWithImpl<$Res>
    implements _$QaidaQuizStateCopyWith<$Res> {
  __$QaidaQuizStateCopyWithImpl(this._self, this._then);

  final _QaidaQuizState _self;
  final $Res Function(_QaidaQuizState) _then;

  /// Create a copy of QaidaQuizState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? lesson = freezed,
    Object? quizType = null,
    Object? currentIndex = null,
    Object? questions = null,
    Object? score = null,
    Object? weakItemIds = null,
    Object? isAnswered = null,
    Object? selectedItemId = freezed,
    Object? isCompleted = null,
    Object? stars = null,
    Object? isPlayingAudio = null,
  }) {
    return _then(_QaidaQuizState(
      lesson: freezed == lesson
          ? _self.lesson
          : lesson // ignore: cast_nullable_to_non_nullable
              as QaidaLesson?,
      quizType: null == quizType
          ? _self.quizType
          : quizType // ignore: cast_nullable_to_non_nullable
              as QaidaQuizType,
      currentIndex: null == currentIndex
          ? _self.currentIndex
          : currentIndex // ignore: cast_nullable_to_non_nullable
              as int,
      questions: null == questions
          ? _self._questions
          : questions // ignore: cast_nullable_to_non_nullable
              as List<QaidaQuizQuestion>,
      score: null == score
          ? _self.score
          : score // ignore: cast_nullable_to_non_nullable
              as int,
      weakItemIds: null == weakItemIds
          ? _self._weakItemIds
          : weakItemIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      isAnswered: null == isAnswered
          ? _self.isAnswered
          : isAnswered // ignore: cast_nullable_to_non_nullable
              as bool,
      selectedItemId: freezed == selectedItemId
          ? _self.selectedItemId
          : selectedItemId // ignore: cast_nullable_to_non_nullable
              as String?,
      isCompleted: null == isCompleted
          ? _self.isCompleted
          : isCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
      stars: null == stars
          ? _self.stars
          : stars // ignore: cast_nullable_to_non_nullable
              as int,
      isPlayingAudio: null == isPlayingAudio
          ? _self.isPlayingAudio
          : isPlayingAudio // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }

  /// Create a copy of QaidaQuizState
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
}

// dart format on
