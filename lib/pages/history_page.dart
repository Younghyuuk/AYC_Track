import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late SharedPreferences _prefs;
  Map<String, dynamic> _allWorkouts = {};

  @override
  void initState() {
    super.initState();
    _loadAllWorkouts();
  }

  Future<void> _loadAllWorkouts() async {
    _prefs = await SharedPreferences.getInstance();
    final keys = _prefs.getKeys().where((k) => k.startsWith('workout_'));

    Map<String, dynamic> result = {};
    for (var key in keys) {
      final data = _prefs.getString(key);
      if (data != null) {
        result[key] = jsonDecode(data);
      }
    }

    setState(() {
      _allWorkouts = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final sortedKeys = _allWorkouts.keys.toList()
      ..sort((a, b) => b.compareTo(a)); // newest first

    return Scaffold(
      appBar: AppBar(title: const Text('Workout History')),
      body: _allWorkouts.isEmpty
          ? const Center(child: Text('No workout history found.'))
          : ListView.builder(
        itemCount: sortedKeys.length,
        itemBuilder: (context, index) {
          final dateKey = sortedKeys[index];
          final date = dateKey.replaceFirst('workout_', '');
          final session = _allWorkouts[dateKey];
          final entries = session['entries'] as List<dynamic>;
          final notes = session['notes']?.toString().trim() ?? '';

          final Map<String, List<dynamic>> groupedBySplit = {};
          for (var entry in entries) {
            final split = entry['split'] ?? 'Unknown Split';
            groupedBySplit.putIfAbsent(split, () => []).add(entry);
          }

          return Card(
            margin: const EdgeInsets.all(10),
            child: ExpansionTile(
              title: Text("📅 $date"),
              subtitle: Text("🔀 ${groupedBySplit.keys.join(', ')}"),
              children: [
                ...groupedBySplit.entries.map((group) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Text(
                        "➡️ ${group.key}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    ...group.value.map((entry) => ListTile(
                      title: Text(entry['exercise']),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              "Sets: ${entry['sets']} | Reps: ${entry['reps']} | Weight: ${entry['weight']}"),
                          const SizedBox(height: 4),
                          Text(
                            "🗒 Note: ${entry['exerciseNotes']?.toString().trim().isNotEmpty == true ? entry['exerciseNotes'] : '—'}",
                            style: const TextStyle(fontStyle: FontStyle.italic),
                          ),
                        ],
                      ),
                    )),
                    const SizedBox(height: 10),
                  ],
                )),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                  child: Text(
                    "💬 Session Notes: ${notes.isNotEmpty ? notes : '—'}",
                    style: const TextStyle(
                      fontStyle: FontStyle.italic,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
