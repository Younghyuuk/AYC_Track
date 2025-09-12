import 'package:flutter/material.dart';
import 'tracker_page.dart';
import 'summary_page.dart';
import 'history_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _selectedSplit = 'Full Body';

  final List<String> _splits = [
    'Full Body',
    'Upper/Lower',
    'Push Pull Legs',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AYC Track'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Choose your workout split:',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 16),
            DropdownButton<String>(
              value: _selectedSplit,
              items: _splits.map((split) {
                return DropdownMenuItem<String>(
                  value: split,
                  child: Text(split),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedSplit = value!;
                });
              },
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        TrackerPage(selectedSplitType: _selectedSplit),
                  ),
                );
              },
              child: const Text('Go to Workout Tracker'),
            ),
            // ElevatedButton(
            //   onPressed: () {
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(builder: (context) => SummaryPage()),
            //     );
            //   },
            //   child: const Text("View Summary"),
            // ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => HistoryPage()),
                );
              },
              child: const Text("View History"),
            ),

          ],
        ),
      ),
    );
  }
}
