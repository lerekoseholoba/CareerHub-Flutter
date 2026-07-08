import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const CareerHubApp());
}

class CareerHubApp extends StatelessWidget {
  const CareerHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CareerHub Jobs',
      theme: ThemeData(
        useMaterial3: true,
        // Teal, not the Flutter-default blue — see README for why.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const HomeScreen(),
    );
  }
}