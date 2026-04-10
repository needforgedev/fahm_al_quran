enum MasteryLevel { newWord, learning, reviewing, mastered }

class WordProgress {
  final int wordRank;
  final double easeFactor;
  final int interval;
  final int repetitions;
  final DateTime? nextReviewDate;
  final DateTime? lastReviewDate;
  final MasteryLevel masteryLevel;
  final int correctCount;
  final int totalCount;

  const WordProgress({
    required this.wordRank,
    this.easeFactor = 2.5,
    this.interval = 0,
    this.repetitions = 0,
    this.nextReviewDate,
    this.lastReviewDate,
    this.masteryLevel = MasteryLevel.newWord,
    this.correctCount = 0,
    this.totalCount = 0,
  });

  WordProgress copyWith({
    double? easeFactor,
    int? interval,
    int? repetitions,
    DateTime? nextReviewDate,
    DateTime? lastReviewDate,
    MasteryLevel? masteryLevel,
    int? correctCount,
    int? totalCount,
  }) {
    return WordProgress(
      wordRank: wordRank,
      easeFactor: easeFactor ?? this.easeFactor,
      interval: interval ?? this.interval,
      repetitions: repetitions ?? this.repetitions,
      nextReviewDate: nextReviewDate ?? this.nextReviewDate,
      lastReviewDate: lastReviewDate ?? this.lastReviewDate,
      masteryLevel: masteryLevel ?? this.masteryLevel,
      correctCount: correctCount ?? this.correctCount,
      totalCount: totalCount ?? this.totalCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'wordRank': wordRank,
        'easeFactor': easeFactor,
        'interval': interval,
        'repetitions': repetitions,
        'nextReviewDate': nextReviewDate?.toIso8601String(),
        'lastReviewDate': lastReviewDate?.toIso8601String(),
        'masteryLevel': masteryLevel.index,
        'correctCount': correctCount,
        'totalCount': totalCount,
      };

  factory WordProgress.fromJson(Map<String, dynamic> json) {
    return WordProgress(
      wordRank: json['wordRank'] as int,
      easeFactor: (json['easeFactor'] as num).toDouble(),
      interval: json['interval'] as int,
      repetitions: json['repetitions'] as int,
      nextReviewDate: json['nextReviewDate'] != null
          ? DateTime.parse(json['nextReviewDate'] as String)
          : null,
      lastReviewDate: json['lastReviewDate'] != null
          ? DateTime.parse(json['lastReviewDate'] as String)
          : null,
      masteryLevel: MasteryLevel.values[json['masteryLevel'] as int],
      correctCount: json['correctCount'] as int? ?? 0,
      totalCount: json['totalCount'] as int? ?? 0,
    );
  }
}
