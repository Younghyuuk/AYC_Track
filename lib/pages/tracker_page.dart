// FULLY UPDATED TRACKER_PAGE

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class TrackerPage extends StatefulWidget {
  final String selectedSplitType; // "Upper", "Lower", "Push", "Pull", "Legs"

  const TrackerPage({super.key, required this.selectedSplitType});

  @override
  State<TrackerPage> createState() => _TrackerPageState();
}

class _TrackerPageState extends State<TrackerPage> {
  final List<Map<String, dynamic>> _workouts = [];
  final TextEditingController _exerciseController = TextEditingController();
  final TextEditingController _setsController = TextEditingController();
  final TextEditingController _repsController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _exerciseNotesController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String _weightUnit = 'lbs';

  final List<String> _preloadedExercises = [
    'Cable Lateral Raises',
    'Romanian Deadlifts',
    'Unilateral Leg Press',
    'Assisted Pull Ups',
    'Pull Ups',
    'Pec Dec',
    'Bent Over Row',
    'Cable Tricep Extension',
    'Machine Tricep Extension',
    'Leg Extensions',
    'Seated Leg Curl',
    'Lying Leg Curl',
    'Deltoid Raise Machine',
    'Squats',
    'Other',
  ];

  String _selectedExercise = '';
  bool _showNotes = false;
  String _autoSplitLabel = '';
  late SharedPreferences _prefs;

  @override
  void initState() {
    super.initState();
    _selectedExercise = _preloadedExercises[0];
    _initPrefs();
  }

  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    await _generateAutoSplitLabel();
    _loadWorkouts();
  }

  Future<void> _generateAutoSplitLabel() async {
    final count = await _getWorkoutCountThisWeek(widget.selectedSplitType);
    setState(() {
      _autoSplitLabel = '${widget.selectedSplitType} ${count + 1}';
    });
  }

  bool _isDateInThisWeek(DateTime date) {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    return date.isAfter(startOfWeek.subtract(const Duration(seconds: 1))) &&
        date.isBefore(endOfWeek.add(const Duration(days: 1)));
  }

  Future<int> _getWorkoutCountThisWeek(String splitType) async {
    final keys = _prefs.getKeys().where((k) => k.startsWith('workout_'));
    int count = 0;
    for (var key in keys) {
      final dateStr = key.replaceFirst('workout_', '');
      final date = DateTime.tryParse(dateStr);
      if (date != null && _isDateInThisWeek(date)) {
        final data = _prefs.getString(key);
        if (data != null) {
          final decoded = jsonDecode(data);
          final entries = List<Map<String, dynamic>>.from(decoded['entries']);
          if (entries.isNotEmpty && (decoded['splitLabel'] ?? '').startsWith(splitType)) {
            count++;
          }
        }
      }
    }
    return count;
  }

  void _loadWorkouts() {
    final dateKey = DateTime.now().toIso8601String().substring(0, 10);
    final data = _prefs.getString('workout_$dateKey');
    if (data != null) {
      final decoded = jsonDecode(data) as Map<String, dynamic>;
      setState(() {
        _workouts.addAll(List<Map<String, dynamic>>.from(decoded['entries']));
        _notesController.text = decoded['notes'] ?? '';
        _showNotes = true;
      });
    }
  }

  void _addExercise() {
    final reps = _repsController.text;
    final weight = _weightController.text;
    if (reps.isEmpty || weight.isEmpty || _setsController.text.isEmpty) return;

    final entry = {
      'split': widget.selectedSplitType,
      'splitLabel': _autoSplitLabel,
      'exercise': _selectedExercise == 'Other'
          ? _exerciseController.text
          : _selectedExercise,
      'sets': int.tryParse(_setsController.text) ?? 0,
      'reps': reps,
      'weight': "$weight $_weightUnit",
      'exerciseNotes': _exerciseNotesController.text,
    };

    setState(() {
      _workouts.add(entry);
      _exerciseController.clear();
      _setsController.clear();
      _repsController.clear();
      _weightController.clear();
      _exerciseNotesController.clear();
    });
  }

  void _endWorkout() {
    final dateKey = DateTime.now().toIso8601String().substring(0, 10);
    final data = {
      'splitLabel': _autoSplitLabel,
      'entries': _workouts,
      'notes': _notesController.text,
    };
    _prefs.setString('workout_$dateKey', jsonEncode(data));

    setState(() {
      _showNotes = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Workout saved!')),
    );
  }

  void _deleteExercise(int index) {
    setState(() {
      _workouts.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final date = DateTime.now().toIso8601String().substring(0, 10);
    return Scaffold(
      appBar: AppBar(title: Text("Workout Tracker - $date ($_autoSplitLabel)")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Select Preloaded Exercise:"),
            DropdownButton<String>(
              value: _selectedExercise,
              onChanged: (value) {
                setState(() {
                  _selectedExercise = value!;
                });
              },
              items: _preloadedExercises.map((exercise) {
                return DropdownMenuItem(
                  value: exercise,
                  child: Text(exercise),
                );
              }).toList(),
            ),
            if (_selectedExercise == 'Other')
              TextField(
                controller: _exerciseController,
                decoration: const InputDecoration(labelText: 'Custom Exercise Name'),
              ),
            TextField(
              controller: _setsController,
              decoration: const InputDecoration(labelText: 'Sets'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _repsController,
              decoration: const InputDecoration(labelText: 'Reps (e.g. 10 or 10, 9, 8)'),
            ),
            TextField(
              controller: _weightController,
              decoration: const InputDecoration(labelText: 'Weight (e.g. 150 or 150, 145, 140)'),
            ),
            Row(
              children: [
                const Text("Unit:"),
                Radio<String>(
                  value: 'lbs',
                  groupValue: _weightUnit,
                  onChanged: (value) => setState(() => _weightUnit = value!),
                ),
                const Text("lbs"),
                Radio<String>(
                  value: 'kg',
                  groupValue: _weightUnit,
                  onChanged: (value) => setState(() => _weightUnit = value!),
                ),
                const Text("kg"),
              ],
            ),
            TextField(
              controller: _exerciseNotesController,
              decoration: const InputDecoration(labelText: 'Optional Notes for This Exercise'),
            ),
            ElevatedButton(
              onPressed: _addExercise,
              child: const Text("Add Exercise"),
            ),
            const Divider(height: 40),
            const Text("Today's Entries:", style: TextStyle(fontSize: 18)),
            ..._workouts.asMap().entries.map((entry) {
              final i = entry.key;
              final e = entry.value;
              return ListTile(
                title: Text("${e['exercise']} (${e['weight']})"),
                subtitle: Text("Sets: ${e['sets']} | Reps: ${e['reps']}\n${e['exerciseNotes'] ?? ''}"),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _deleteExercise(i),
                ),
              );
            }),
            if (_showNotes) ...[
              const Text("Workout Notes:"),
              TextField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(hintText: "How did the workout feel today?"),
              ),
            ],
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _endWorkout,
              icon: const Icon(Icons.check),
              label: const Text("End Workout & Save"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),
          ],
        ),
      ),
    );
  }
}