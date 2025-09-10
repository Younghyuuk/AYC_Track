import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class TrackerPage extends StatefulWidget {
  final String selectedSplit;

  const TrackerPage({super.key, required this.selectedSplit});

  @override
  State<TrackerPage> createState() => _TrackerPageState();
}

class _TrackerPageState extends State<TrackerPage> {
  final List<String> exercises = [
    'Bench Press',
    'Pull Ups',
    'Squats',
    'Deadlifts',
    'Shoulder Press',
  ];

  String? selectedExercise;
  int sets = 0;
  int reps = 0;
  double weight = 0.0;
  bool useKg = false;

  Future<void> saveWorkout() async {
    if (selectedExercise == null) return;

    final prefs = await SharedPreferences.getInstance();
    final workoutData = {
      'split': widget.selectedSplit,
      'exercise': selectedExercise,
      'sets': sets,
      'reps': reps,
      'weight': weight,
      'unit': useKg ? 'kg' : 'lbs',
      'timestamp': DateTime.now().toIso8601String(),
    };

    final storedList = prefs.getStringList('workouts') ?? [];
    storedList.add(jsonEncode(workoutData));
    await prefs.setStringList('workouts', storedList);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Workout saved locally!')),
    );

    // Reset input
    setState(() {
      selectedExercise = null;
      sets = 0;
      reps = 0;
      weight = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Workout Tracker')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButton<String>(
              hint: const Text('Select Exercise'),
              value: selectedExercise,
              onChanged: (val) => setState(() => selectedExercise = val),
              items: exercises.map((exercise) {
                return DropdownMenuItem<String>(
                  value: exercise,
                  child: Text(exercise),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Text('Sets:'),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    onChanged: (val) => sets = int.tryParse(val) ?? 0,
                    decoration: const InputDecoration(hintText: '0'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Text('Reps:'),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    onChanged: (val) => reps = int.tryParse(val) ?? 0,
                    decoration: const InputDecoration(hintText: '0'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Text('Weight:'),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    onChanged: (val) => weight = double.tryParse(val) ?? 0.0,
                    decoration: const InputDecoration(hintText: '0.0'),
                  ),
                ),
                const SizedBox(width: 10),
                ToggleButtons(
                  isSelected: [!useKg, useKg],
                  onPressed: (index) {
                    setState(() => useKg = index == 1);
                  },
                  children: const [Text("lbs"), Text("kg")],
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveWorkout,
              child: const Text('Save Workout'),
            ),
          ],
        ),
      ),
    );
  }
}
