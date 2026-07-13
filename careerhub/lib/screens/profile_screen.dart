import 'package:flutter/material.dart';

/// Stand-in for whatever your second tab actually is. Swap this out
/// for your real screen — nothing about the router wiring changes.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: const Center(child: Text('Profile tab')),
    );
  }
}