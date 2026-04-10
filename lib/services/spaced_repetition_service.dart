import '../models/word_progress.dart';

class SpacedRepetitionService {
  /// Reviews a word and returns updated progress.
  /// [quality]: 0 = Again, 3 = Good, 5 = Easy
  WordProgress reviewWord(WordProgress current, int quality) {
    double ef = current.easeFactor;
    int reps = current.repetitions;
    int interval = current.interval;
    final bool correct = quality >= 3;

    if (quality < 3) {
      // Failed — reset repetitions
      reps = 0;
      interval = 0;
    } else {
      reps += 1;
      if (quality == 5) {
        // Easy path — longer intervals
        if (reps == 1) {
          interval = 4;
        } else if (reps == 2) {
          interval = 10;
        } else {
          interval = (interval * ef).round();
        }
      } else {
        // Good path
        if (reps == 1) {
          interval = 1;
        } else if (reps == 2) {
          interval = 6;
        } else {
          interval = (interval * ef).round();
        }
      }
      // SM-2 ease factor adjustment
      ef = ef + (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02));
      if (ef < 1.3) ef = 1.3;
    }

    return WordProgress(
      wordRank: current.wordRank,
      easeFactor: ef,
      interval: interval,
      repetitions: reps,
      nextReviewDate:
          interval > 0 ? DateTime.now().add(Duration(days: interval)) : null,
      lastReviewDate: DateTime.now(),
      masteryLevel: _calculateMastery(reps),
      correctCount: current.correctCount + (correct ? 1 : 0),
      totalCount: current.totalCount + 1,
    );
  }

  MasteryLevel _calculateMastery(int reps) {
    if (reps == 0) return MasteryLevel.newWord;
    if (reps <= 2) return MasteryLevel.learning;
    if (reps <= 5) return MasteryLevel.reviewing;
    return MasteryLevel.mastered;
  }
}
