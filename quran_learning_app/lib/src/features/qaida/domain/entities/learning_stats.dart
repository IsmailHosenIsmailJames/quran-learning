/// 100% local daily streak & practice statistics stored in Hive.
class LearningStats {
  final int streakDays;
  final String? lastPracticeDateIso;
  final int todayPracticedCount;
  final int dailyGoal;
  final int totalPracticedItems;
  final int totalQuizzesCompleted;

  const LearningStats({
    this.streakDays = 0,
    this.lastPracticeDateIso,
    this.todayPracticedCount = 0,
    this.dailyGoal = 10,
    this.totalPracticedItems = 0,
    this.totalQuizzesCompleted = 0,
  });

  LearningStats copyWith({
    int? streakDays,
    String? lastPracticeDateIso,
    int? todayPracticedCount,
    int? dailyGoal,
    int? totalPracticedItems,
    int? totalQuizzesCompleted,
  }) {
    return LearningStats(
      streakDays: streakDays ?? this.streakDays,
      lastPracticeDateIso: lastPracticeDateIso ?? this.lastPracticeDateIso,
      todayPracticedCount: todayPracticedCount ?? this.todayPracticedCount,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      totalPracticedItems: totalPracticedItems ?? this.totalPracticedItems,
      totalQuizzesCompleted:
          totalQuizzesCompleted ?? this.totalQuizzesCompleted,
    );
  }

  /// Normalizes today's count to 0 if the stored date is not today,
  /// and resets broken streaks (> 1 day gap) for accurate display.
  LearningStats normalizedForDate(DateTime now) {
    final todayIso = _toIsoDate(now);
    if (lastPracticeDateIso == todayIso) return this;

    final yesterdayIso = _toIsoDate(now.subtract(const Duration(days: 1)));
    final activeStreak = lastPracticeDateIso == yesterdayIso ? streakDays : 0;

    return copyWith(
      streakDays: activeStreak,
      todayPracticedCount: 0,
    );
  }

  /// Records a practice event (item played or quiz completed) and returns updated stats.
  LearningStats recordPractice({
    required DateTime now,
    int itemsIncrement = 1,
    bool completedQuiz = false,
  }) {
    final todayIso = _toIsoDate(now);
    final yesterdayIso = _toIsoDate(now.subtract(const Duration(days: 1)));

    int nextStreak = streakDays;
    int nextTodayCount = todayPracticedCount;

    if (lastPracticeDateIso == todayIso) {
      nextTodayCount += itemsIncrement;
      if (nextStreak == 0) nextStreak = 1;
    } else if (lastPracticeDateIso == yesterdayIso) {
      nextStreak = (streakDays > 0 ? streakDays : 0) + 1;
      nextTodayCount = itemsIncrement;
    } else {
      nextStreak = 1;
      nextTodayCount = itemsIncrement;
    }

    return LearningStats(
      streakDays: nextStreak,
      lastPracticeDateIso: todayIso,
      todayPracticedCount: nextTodayCount,
      dailyGoal: dailyGoal,
      totalPracticedItems: totalPracticedItems + itemsIncrement,
      totalQuizzesCompleted:
          totalQuizzesCompleted + (completedQuiz ? 1 : 0),
    );
  }

  static String _toIsoDate(DateTime dt) =>
      "${dt.year.toString().padLeft(4, '0')}-"
      "${dt.month.toString().padLeft(2, '0')}-"
      "${dt.day.toString().padLeft(2, '0')}";

  Map<String, dynamic> toJson() => {
        "streakDays": streakDays,
        "lastPracticeDateIso": lastPracticeDateIso,
        "todayPracticedCount": todayPracticedCount,
        "dailyGoal": dailyGoal,
        "totalPracticedItems": totalPracticedItems,
        "totalQuizzesCompleted": totalQuizzesCompleted,
      };

  factory LearningStats.fromJson(Map<String, dynamic> json) {
    return LearningStats(
      streakDays: (json["streakDays"] as num?)?.toInt() ?? 0,
      lastPracticeDateIso: json["lastPracticeDateIso"] as String?,
      todayPracticedCount: (json["todayPracticedCount"] as num?)?.toInt() ?? 0,
      dailyGoal: (json["dailyGoal"] as num?)?.toInt() ?? 10,
      totalPracticedItems: (json["totalPracticedItems"] as num?)?.toInt() ?? 0,
      totalQuizzesCompleted:
          (json["totalQuizzesCompleted"] as num?)?.toInt() ?? 0,
    );
  }
}
