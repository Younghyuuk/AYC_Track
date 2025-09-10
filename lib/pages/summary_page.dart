import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class SummaryPage extends StatefulWidget {
  const SummaryPage({super.key});

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  Map<String, int> muscleGroupSets = {};

  // Mapping of exercises to primary muscle groups
  final Map<String, String> exerciseToMuscleGroup = {
    'Bench Press': 'Chest',
    'Pull Ups': 'Back',
    'Squats': 'Quads',
    'Deadlifts': 'Hamstrings',
    'Shoulder Press': 'Shoulders',
    // Add more as needed
  };

  @override
  void initState() {
    super.initState();
    loadSummary();
  }

  Future<void> loadSummary() async {
    final prefs = await SharedPreferences.getInstance();
    final storedList = prefs.getStringList('workouts') ?? [];

    final Map<String, int> tempMap = {};

    for (String jsonStr in storedList) {
      final data = jsonDecode(jsonStr);
      final String exercise = data['exercise'];
      final int sets = data['sets'];
      final String group = exerciseToMuscleGroup[exercise] ?? 'Other';

      tempMap[group] = (tempMap[group] ?? 0) + sets;
    }

    setState(() {
      muscleGroupSets = tempMap;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Weekly Muscle Group Summary")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: muscleGroupSets.isEmpty
            ? const Center(child: Text("No workout data found."))
            : ListView(
          children: muscleGroupSets.entries.map((entry) {
            return Card(
              child: ListTile(
                title: Text(entry.key),
                trailing: Text('${entry.value} sets'),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
