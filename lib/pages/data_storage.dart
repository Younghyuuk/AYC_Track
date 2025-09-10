import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class DataStorage {
  static const String _storageKey = 'workout_entries';

  // Save a single workout entry
  static Future<void> saveWorkoutData(Map<String, dynamic> entry) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> existingEntries = prefs.getStringList(_storageKey) ?? [];

    existingEntries.add(jsonEncode(entry));
    await prefs.setStringList(_storageKey, existingEntries);
  }

  // Load all saved workout entries
  static Future<List<Map<String, dynamic>>> loadWorkoutData() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> entries = prefs.getStringList(_storageKey) ?? [];

    return entries.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
  }

  // Clear all entries (optional helper)
  static Future<void> clearAllWorkoutData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
