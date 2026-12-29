import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/daily_stats.dart';
import '../models/user_profile.dart';

class StorageService {
  static const _profileKey = 'profile';
  static const _statsKey = 'daily_stats';

  Future<UserProfile> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null) return UserProfile.empty;
    return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<Map<String, DailyStats>> loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_statsKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (key, value) => MapEntry(
        key,
        DailyStats.fromJson(value as Map<String, dynamic>),
      ),
    );
  }

  Future<void> saveStats(Map<String, DailyStats> stats) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = stats.map((key, value) => MapEntry(key, value.toJson()));
    await prefs.setString(_statsKey, jsonEncode(encoded));
  }
}
