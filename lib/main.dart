import 'package:flutter/material.dart';
import 'screens/disclaimer_screen.dart';

void main() {
  runApp(const EndOfShiftApp());
}

class EndOfShiftApp extends StatelessWidget {
  const EndOfShiftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'End of Shift Report',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const DisclaimerScreen(),
    );
  }
}
