import 'dart:math';

import 'package:flutter/material.dart';

import '../models/quran_word.dart';

enum EvaluationPhase { preSession, endOfSession, milestone, inactive }

class QuizQuestion {
  final QuranWord word;
  final List<String> options; // 4 options, one correct
  final int correctIndex;
  bool? userAnswer; // null = not answered, true = correct, false = wrong
  int? selectedIndex; // which option the user tapped

  QuizQuestion({
    required this.word,
    required this.options,
    required this.correctIndex,
  });
}

class EvaluationProvider extends ChangeNotifier {
  final _random = Random();

  EvaluationPhase _phase = EvaluationPhase.inactive;
  List<QuizQuestion> _questions = [];
  int _currentIndex = 0;
  int _correctCount = 0;
  int _totalAnswered = 0;
  List<QuranWord> _retryWords = [];
  bool _isRetryRound = false;

  // Tracks ALL correctly answered words across all rounds (first + retries)
  List<QuranWord> _allCorrectWords = [];

  // The session deck to remember which words were studied
  List<QuranWord> _sessionWords = [];

  EvaluationPhase get phase => _phase;
  List<QuizQuestion> get questions => _questions;
  int get currentIndex => _currentIndex;
  int get correctCount => _correctCount;
  int get totalAnswered => _totalAnswered;
  int get totalQuestions => _questions.length;
  bool get isRetryRound => _isRetryRound;
  bool get isComplete => _currentIndex >= _questions.length;
  List<QuranWord> get retryWords => _retryWords;
  List<QuranWord> get sessionWords => _sessionWords;
  List<QuranWord> get allCorrectWords => _allCorrectWords;

  QuizQuestion? get currentQuestion =>
      _questions.isNotEmpty && _currentIndex < _questions.length
          ? _questions[_currentIndex]
          : null;

  double get score =>
      _totalAnswered == 0 ? 0 : _correctCount / _totalAnswered;

  /// Start end-of-session evaluation for the words just studied.
  void startEndOfSessionEval(
      List<QuranWord> sessionWords, List<QuranWord> allWords) {
    _phase = EvaluationPhase.endOfSession;
    _sessionWords = List.from(sessionWords);
    _isRetryRound = false;
    _correctCount = 0;
    _totalAnswered = 0;
    _retryWords = [];
    _allCorrectWords = [];
    _buildQuestions(sessionWords, allWords);
    notifyListeners();
  }

  /// Start pre-session review for words from previous sessions.
  void startPreSessionReview(
      List<QuranWord> reviewWords, List<QuranWord> allWords) {
    if (reviewWords.isEmpty) {
      _phase = EvaluationPhase.inactive;
      notifyListeners();
      return;
    }
    _phase = EvaluationPhase.preSession;
    _sessionWords = [];
    _isRetryRound = false;
    _correctCount = 0;
    _totalAnswered = 0;
    _retryWords = [];
    _allCorrectWords = [];
    _buildQuestions(reviewWords, allWords);
    notifyListeners();
  }

  /// Start milestone checkpoint evaluation.
  void startMilestoneEval(
      List<QuranWord> sampleWords, List<QuranWord> allWords) {
    if (sampleWords.isEmpty) {
      _phase = EvaluationPhase.inactive;
      notifyListeners();
      return;
    }
    _phase = EvaluationPhase.milestone;
    _sessionWords = [];
    _isRetryRound = false;
    _correctCount = 0;
    _totalAnswered = 0;
    _retryWords = [];
    _allCorrectWords = [];
    _buildQuestions(sampleWords, allWords);
    notifyListeners();
  }

  /// Start a retry round with words the user got wrong.
  void startRetryRound(List<QuranWord> allWords) {
    if (_retryWords.isEmpty) return;
    _isRetryRound = true;
    final wordsToRetry = List<QuranWord>.from(_retryWords);
    _retryWords = [];
    // Reset counters for this round only
    _correctCount = 0;
    _totalAnswered = 0;
    _buildQuestions(wordsToRetry, allWords);
    notifyListeners();
  }

  void answerQuestion(int selectedIndex) {
    if (_currentIndex >= _questions.length) return;

    final question = _questions[_currentIndex];
    final correct = selectedIndex == question.correctIndex;
    question.userAnswer = correct;
    question.selectedIndex = selectedIndex;
    _totalAnswered++;

    if (correct) {
      _correctCount++;
      _allCorrectWords.add(question.word);
    } else {
      _retryWords.add(question.word);
    }

    notifyListeners();
  }

  void nextQuestion() {
    if (_currentIndex < _questions.length) {
      _currentIndex++;
      notifyListeners();
    }
  }

  void finish() {
    _phase = EvaluationPhase.inactive;
    _questions = [];
    _currentIndex = 0;
    _retryWords = [];
    _sessionWords = [];
    _allCorrectWords = [];
    _isRetryRound = false;
    notifyListeners();
  }

  void _buildQuestions(List<QuranWord> words, List<QuranWord> allWords) {
    final shuffled = List<QuranWord>.from(words)..shuffle(_random);
    _questions = shuffled.map((word) {
      final wrongMeanings = _getDistractors(word, allWords);
      final options = [word.meaning, ...wrongMeanings]..shuffle(_random);
      final correctIndex = options.indexOf(word.meaning);
      return QuizQuestion(
        word: word,
        options: options,
        correctIndex: correctIndex,
      );
    }).toList();
    _currentIndex = 0;
  }

  List<String> _getDistractors(QuranWord target, List<QuranWord> allWords) {
    final candidates = allWords
        .where((w) => w.rank != target.rank && w.meaning != target.meaning)
        .toList()
      ..shuffle(_random);
    return candidates.take(3).map((w) => w.meaning).toList();
  }
}
