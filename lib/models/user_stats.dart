class UserStats {
  final int currentStreak;
  final DateTime? lastStudyDate;
  final int totalReviewSessions;
  final Map<String, int> weeklyActivity; // ISO date string -> words reviewed

  const UserStats({
    this.currentStreak = 0,
    this.lastStudyDate,
    this.totalReviewSessions = 0,
    this.weeklyActivity = const {},
  });

  UserStats copyWith({
    int? currentStreak,
    DateTime? lastStudyDate,
    int? totalReviewSessions,
    Map<String, int>? weeklyActivity,
  }) {
    return UserStats(
      currentStreak: currentStreak ?? this.currentStreak,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
      totalReviewSessions: totalReviewSessions ?? this.totalReviewSessions,
      weeklyActivity: weeklyActivity ?? this.weeklyActivity,
    );
  }

  Map<String, dynamic> toJson() => {
        'currentStreak': currentStreak,
        'lastStudyDate': lastStudyDate?.toIso8601String(),
        'totalReviewSessions': totalReviewSessions,
        'weeklyActivity': weeklyActivity,
      };

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      currentStreak: json['currentStreak'] as int? ?? 0,
      lastStudyDate: json['lastStudyDate'] != null
          ? DateTime.parse(json['lastStudyDate'] as String)
          : null,
      totalReviewSessions: json['totalReviewSessions'] as int? ?? 0,
      weeklyActivity: (json['weeklyActivity'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, v as int)) ??
          {},
    );
  }
}
