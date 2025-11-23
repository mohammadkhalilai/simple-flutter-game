

import 'package:flutter/material.dart';
// import 'fruit.dart';
import 'gamescreen.dart';

void main() {
  // Start our awesome fruit slicing game!
  runApp(const FruitSliceGame());
}

class FruitSliceGame extends StatelessWidget {
  const FruitSliceGame({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fruit Slice',
      theme: ThemeData(
        primarySwatch: Colors.orange, // Citrusy color theme
        scaffoldBackgroundColor: const Color(0xFFF0F9FF), // Light sky blue
      ),
      home: const GameScreen(),
      debugShowCheckedModeBanner: false, // Remove the debug banner
    );
  }
}

