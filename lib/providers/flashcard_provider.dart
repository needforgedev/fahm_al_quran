import 'package:flutter/material.dart';

import '../models/quran_word.dart';
import '../models/word_progress.dart';

class FlashcardProvider extends ChangeNotifier {
  List<QuranWord> _deck = [];
  int _currentIndex = 0;
  List<QuranWord> _failedWords = [];

  List<QuranWord> get deck => _deck;
  int get currentIndex => _currentIndex;
  int get deckSize => _deck.length;
  List<QuranWord> get failedWords => _failedWords;
  QuranWord? get currentWord =>
      _deck.isNotEmpty && _currentIndex < _deck.length
          ? _deck[_currentIndex]
          : null;
  bool get isSessionComplete =>
      _deck.isEmpty || _currentIndex >= _deck.length;
  double get sessionProgress =>
      _deck.isEmpty ? 0 : (_currentIndex + 1) / _deck.length;

  /// Queue words that the user got wrong in evaluation for the next session.
  void addFailedWords(List<QuranWord> words) {
    final existingRanks = _failedWords.map((w) => w.rank).toSet();
    for (final w in words) {
      if (!existingRanks.contains(w.rank)) {
        _failedWords.add(w);
      }
    }
  }

  static const int sessionSize = 10;

  /// Builds a mixed deck: failed words first, then due-for-review, then new words.
  /// Always capped at [sessionSize] words.
  void startSession(
      List<QuranWord> allWords, Map<int, WordProgress> progress) {
    final now = DateTime.now();
    final failed = List<QuranWord>.from(_failedWords);
    _failedWords = [];

    // If more failed words than session size, keep extras for next time
    if (failed.length > sessionSize) {
      _failedWords = failed.sublist(sessionSize);
      failed.removeRange(sessionSize, failed.length);
    }

    final failedRanks = failed.map((w) => w.rank).toSet();
    final remaining = sessionSize - failed.length;

    final dueWords = allWords.where((w) {
      if (failedRanks.contains(w.rank)) return false;
      final p = progress[w.rank];
      return p != null &&
          p.nextReviewDate != null &&
          p.nextReviewDate!.isBefore(now);
    }).toList();

    final newWords = allWords
        .where((w) =>
            !progress.containsKey(w.rank) && !failedRanks.contains(w.rank))
        .toList();

    // Fill remaining slots: due words first, then new words
    final filler = [...dueWords, ...newWords].take(remaining).toList();

    _deck = [...failed, ...filler];
    _currentIndex = 0;
    notifyListeners();
  }

  /// Builds a deck of only new/unlearned words.
  void startNewWordsSession(
      List<QuranWord> allWords, Map<int, WordProgress> progress,
      {int count = 10}) {
    _deck = allWords
        .where((w) => !progress.containsKey(w.rank))
        .take(count)
        .toList();
    _currentIndex = 0;
    notifyListeners();
  }

  /// Builds a deck of only words due for review.
  void startReviewSession(
      List<QuranWord> allWords, Map<int, WordProgress> progress) {
    final now = DateTime.now();
    _deck = allWords.where((w) {
      final p = progress[w.rank];
      return p != null &&
          p.nextReviewDate != null &&
          p.nextReviewDate!.isBefore(now);
    }).toList();
    if (_deck.isEmpty) {
      // Fall back to words that have been reviewed (for practice)
      _deck = allWords
          .where((w) => progress.containsKey(w.rank))
          .take(10)
          .toList();
    }
    _currentIndex = 0;
    notifyListeners();
  }

  void nextCard() {
    if (_currentIndex < _deck.length - 1) {
      _currentIndex++;
      notifyListeners();
    }
  }

  void reset() {
    _deck = [];
    _currentIndex = 0;
    notifyListeners();
  }
}
