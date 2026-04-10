import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_stats.dart';
import '../models/word_progress.dart';

class ProgressService {
  static const _progressKey = 'word_progress';
  static const _statsKey = 'user_stats';

  Future<Map<int, WordProgress>> loadAllProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_progressKey);
    if (jsonString == null) return {};
    final Map<String, dynamic> decoded =
        json.decode(jsonString) as Map<String, dynamic>;
    return decoded.map((key, value) => MapEntry(
          int.parse(key),
          WordProgress.fromJson(value as Map<String, dynamic>),
        ));
  }

  Future<void> saveAllProgress(Map<int, WordProgress> progress) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(
      progress.map((key, value) => MapEntry(key.toString(), value.toJson())),
    );
    await prefs.setString(_progressKey, encoded);
  }

  Future<UserStats> loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_statsKey);
    if (jsonString == null) return const UserStats();
    return UserStats.fromJson(
        json.decode(jsonString) as Map<String, dynamic>);
  }

  Future<void> saveStats(UserStats stats) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_statsKey, json.encode(stats.toJson()));
  }
}
