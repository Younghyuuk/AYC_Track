import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'workout_model.dart';

class DataStorage {
  static Future<void> saveWorkout(Workout workout) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> workouts =
        prefs.getStringList('workouts') ?? <String>[];

    workouts.add(jsonEncode(workout.toJson()));
    await prefs.setStringList('workouts', workouts);
  }

  static Future<List<Workout>> loadWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> workouts =
        prefs.getStringList('workouts') ?? <String>[];

    return workouts
        .map((jsonStr) => Workout.fromJson(jsonDecode(jsonStr)))
        .toList();
  }

  static Future<void> clearWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('workouts');
  }
}
