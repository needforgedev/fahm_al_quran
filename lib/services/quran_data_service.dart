import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/quran_word.dart';

class QuranDataService {
  List<QuranWord>? _cachedWords;

  Future<List<QuranWord>> loadWords() async {
    if (_cachedWords != null) return _cachedWords!;
    final jsonString =
        await rootBundle.loadString('assets/quran_words_enriched.json');
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
    _cachedWords = jsonList
        .map((e) => QuranWord.fromJson(e as Map<String, dynamic>))
        .toList();
    return _cachedWords!;
  }
}
