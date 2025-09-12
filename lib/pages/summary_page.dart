import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class SummaryPage extends StatefulWidget {
  @override
  _SummaryPageState createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  Map<String, int> setsPerMuscle = {};
  Map<String, List<Map<String, dynamic>>> progressByExercise = {};

  @override
  void initState() {
    super.initState();
    loadWorkoutData();
  }

  void loadWorkoutData() async {
    final prefs = await SharedPreferences.getInstance();
    String? workoutData = prefs.getString('workoutLog');

    if (workoutData != null) {
      List<dynamic> logs = json.decode(workoutData);
      Map<String, int> tempSets = {};
      Map<String, List<Map<String, dynamic>>> tempProgress = {};

      for (var entry in logs) {
        String muscle = entry['muscle'] ?? 'Other';
        String exercise = entry['exercise'] ?? 'Unknown';
        int sets = entry['sets'] ?? 0;
        int reps = entry['reps'] ?? 0;
        double weight = entry['weight']?.toDouble() ?? 0.0;

        // Sets per muscle group
        tempSets[muscle] = (tempSets[muscle] ?? 0) + sets;

        // Track each entry per exercise
        if (!tempProgress.containsKey(exercise)) {
          tempProgress[exercise] = [];
        }
        tempProgress[exercise]!.add({
          'sets': sets,
          'reps': reps,
          'weight': weight,
        });
      }

      setState(() {
        setsPerMuscle = tempSets;
        progressByExercise = tempProgress;
      });
    }
  }

  Widget buildProgressCard(String exercise, List<Map<String, dynamic>> entries) {
    int totalEntries = entries.length;
    double totalWeight = 0;
    double maxWeight = 0;
    double totalVolume = 0;

    for (var e in entries) {
      double weight = e['weight'] ?? 0;
      int sets = e['sets'] ?? 0;
      int reps = e['reps'] ?? 0;
      totalWeight += weight;
      maxWeight = weight > maxWeight ? weight : maxWeight;
      totalVolume += sets * reps * weight;
    }

    return Card(
      elevation: 3,
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              exercise,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4),
            Text("Average Weight: ${(totalWeight / totalEntries).toStringAsFixed(1)}"),
            Text("Max Weight: ${maxWeight.toStringAsFixed(1)}"),
            Text("Total Volume: ${totalVolume.toStringAsFixed(1)} lbs/kg"),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Weekly Summary'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListView(
          children: [
            Text(
              "Sets per Muscle Group",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            ...setsPerMuscle.entries.map((entry) => ListTile(
              title: Text(entry.key),
              trailing: Text("${entry.value} sets"),
            )),
            SizedBox(height: 24),
            Text(
              "Progress by Exercise",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            ...progressByExercise.entries
                .map((entry) => buildProgressCard(entry.key, entry.value))
                .toList(),
          ],
        ),
      ),
    );
  }
}
