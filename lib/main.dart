import 'package:flutter/material.dart';
import 'pages/home_page.dart';

void main() {
  runApp(AYCTrackApp());
}

class AYCTrackApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AYC Track',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: HomePage(),
    );
  }
}
