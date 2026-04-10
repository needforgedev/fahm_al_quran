import 'package:flutter/material.dart';

import '../models/user_stats.dart';
import '../models/word_progress.dart';
import '../services/progress_service.dart';
import '../services/spaced_repetition_service.dart';

class ProgressProvider extends ChangeNotifier {
  final ProgressService _progressService = ProgressService();
  final SpacedRepetitionService _srService = SpacedRepetitionService();

  Map<int, WordProgress> _wordProgress = {};
  UserStats _stats = const UserStats();
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;
  UserStats get stats => _stats;
  Map<int, WordProgress> get wordProgress => _wordProgress;

  int get wordsLearned => _wordProgress.values
      .where((p) => p.masteryLevel != MasteryLevel.newWord)
      .length;

  int get wordsMastered => _wordProgress.values
      .where((p) => p.masteryLevel == MasteryLevel.mastered)
      .length;

  double masteryPercentage(int totalWords) =>
      totalWords == 0 ? 0 : wordsLearned / totalWords;

  int get dailyStreak => _stats.currentStreak;

  double get avgAccuracy {
    int totalCorrect = 0;
    int totalReviews = 0;
    for (final p in _wordProgress.values) {
      totalCorrect += p.correctCount;
      totalReviews += p.totalCount;
    }
    if (totalReviews == 0) return 0;
    return totalCorrect / totalReviews;
  }

  Map<String, int> get weeklyActivity => _stats.weeklyActivity;

  WordProgress getProgress(int wordRank) =>
      _wordProgress[wordRank] ?? WordProgress(wordRank: wordRank);

  List<int> getDueWordRanks() {
    final now = DateTime.now();
    return _wordProgress.entries
        .where((e) =>
            e.value.nextReviewDate != null &&
            e.value.nextReviewDate!.isBefore(now))
        .map((e) => e.key)
        .toList();
  }

  Future<void> reviewWord(int wordRank, int quality) async {
    final current = getProgress(wordRank);
    final updated = _srService.reviewWord(current, quality);
    _wordProgress[wordRank] = updated;
    _updateStreak();
    _recordDailyActivity();
    notifyListeners();
    // Persist in the background — UI already updated above
    await _progressService.saveAllProgress(_wordProgress);
    await _progressService.saveStats(_stats);
  }

  Future<void> loadProgress() async {
    _wordProgress = await _progressService.loadAllProgress();
    _stats = await _progressService.loadStats();
    _isLoaded = true;
    notifyListeners();
  }

  void _updateStreak() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastStudy = _stats.lastStudyDate;

    if (lastStudy == null) {
      _stats = _stats.copyWith(currentStreak: 1, lastStudyDate: now);
    } else {
      final lastDay = DateTime(
          lastStudy.year, lastStudy.month, lastStudy.day);
      final diff = today.difference(lastDay).inDays;
      if (diff == 0) {
        // Same day — just update lastStudyDate
        _stats = _stats.copyWith(lastStudyDate: now);
      } else if (diff == 1) {
        // Consecutive day — increment streak
        _stats = _stats.copyWith(
          currentStreak: _stats.currentStreak + 1,
          lastStudyDate: now,
        );
      } else {
        // Streak broken
        _stats = _stats.copyWith(currentStreak: 1, lastStudyDate: now);
      }
    }
    _stats = _stats.copyWith(
        totalReviewSessions: _stats.totalReviewSessions + 1);
  }

  void _recordDailyActivity() {
    final todayKey = DateTime.now().toIso8601String().substring(0, 10);
    final updated = Map<String, int>.from(_stats.weeklyActivity);
    updated[todayKey] = (updated[todayKey] ?? 0) + 1;

    // Keep only last 30 days of activity
    final cutoff =
        DateTime.now().subtract(const Duration(days: 30));
    final cutoffKey = cutoff.toIso8601String().substring(0, 10);
    updated.removeWhere((key, _) => key.compareTo(cutoffKey) < 0);

    _stats = _stats.copyWith(weeklyActivity: updated);
  }
}
