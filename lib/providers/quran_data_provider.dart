import 'package:flutter/material.dart';

import '../models/quran_word.dart';
import '../services/quran_data_service.dart';

class QuranDataProvider extends ChangeNotifier {
  final QuranDataService _dataService = QuranDataService();

  List<QuranWord> _words = [];
  bool _isLoading = true;

  List<QuranWord> get words => _words;
  bool get isLoading => _isLoading;
  int get totalWords => _words.length;

  QuranWord? get wordOfTheDay {
    if (_words.isEmpty) return null;
    final daysSinceEpoch =
        DateTime.now().difference(DateTime(2024, 1, 1)).inDays;
    return _words[daysSinceEpoch % _words.length];
  }

  Future<void> loadData() async {
    _words = await _dataService.loadWords();
    _isLoading = false;
    notifyListeners();
  }
}
