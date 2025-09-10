import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class TrackerPage extends StatefulWidget {
  final String selectedSplit;

  TrackerPage({required this.selectedSplit});

  @override
  _TrackerPageState createState() => _TrackerPageState();
}

class _TrackerPageState extends State<TrackerPage> {
  String? selectedExercise;
  String customExercise = '';
  String muscleGroup = '';
  final repsController = TextEditingController();
  final setsController = TextEditingController();
  final weightController = TextEditingController();

  List<Map<String, dynamic>> workoutLog = [];

  final Map<String, String> exerciseMuscleMap = {
    'Bench Press': 'Chest',
    'Cable Lateral Raises': 'Shoulders',
    'Romanian Deadlifts': 'Hamstrings',
    'Unilateral Leg Press': 'Quads',
    'Assisted Pull Ups': 'Back',
    'Pull Ups': 'Back',
    'Pec Dec': 'Chest',
    'Bent Over Row': 'Back',
    'Cable Tricep Extension': 'Triceps',
    'Machine Tricep Extension': 'Triceps',
  };

  final List<String> exerciseList = [
    'Bench Press',
    'Cable Lateral Raises',
    'Romanian Deadlifts',
    'Unilateral Leg Press',
    'Assisted Pull Ups',
    'Pull Ups',
    'Pec Dec',
    'Bent Over Row',
    'Cable Tricep Extension',
    'Machine Tricep Extension',
  ];

  void saveWorkout() async {
    String exerciseName = selectedExercise == 'Other'
        ? customExercise
        : selectedExercise ?? 'Unknown';

    muscleGroup = exerciseMuscleMap[exerciseName] ?? 'Other';

    Map<String, dynamic> workoutEntry = {
      'exercise': exerciseName,
      'muscle': muscleGroup,
      'sets': int.tryParse(setsController.text) ?? 0,
      'reps': int.tryParse(repsController.text) ?? 0,
      'weight': double.tryParse(weightController.text) ?? 0,
      'date': DateTime.now().toIso8601String(),
    };

    setState(() {
      workoutLog.add(workoutEntry);
    });

    final prefs = await SharedPreferences.getInstance();
    String? existingData = prefs.getString('workoutLog');
    List<Map<String, dynamic>> logs =
    existingData != null ? List<Map<String, dynamic>>.from(json.decode(existingData)) : [];

    logs.add(workoutEntry);
    prefs.setString('workoutLog', json.encode(logs));

    // Clear inputs
    selectedExercise = null;
    customExercise = '';
    muscleGroup = '';
    repsController.clear();
    setsController.clear();
    weightController.clear();
  }

  @override
  void dispose() {
    repsController.dispose();
    setsController.dispose();
    weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Workout Tracker'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text("Workout Split: ${widget.selectedSplit}", style: TextStyle(fontSize: 16)),
            SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: selectedExercise,
              items: [...exerciseList, 'Other'].map((exercise) {
                return DropdownMenuItem(
                  value: exercise,
                  child: Text(exercise),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedExercise = value;
                });
              },
              decoration: InputDecoration(labelText: 'Select Exercise'),
            ),
            if (selectedExercise == 'Other') ...[
              TextField(
                decoration: InputDecoration(labelText: 'Enter Custom Exercise'),
                onChanged: (value) {
                  customExercise = value;
                },
              ),
            ],
            TextField(
              controller: setsController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Sets'),
            ),
            TextField(
              controller: repsController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Reps'),
            ),
            TextField(
              controller: weightController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Weight (lbs or kg)'),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveWorkout,
              child: Text('Save Workout'),
            ),
          ],
        ),
      ),
    );
  }
}
