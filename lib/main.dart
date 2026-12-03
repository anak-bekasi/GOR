import 'package:flutter/material.dart';
import 'package:wireframe/screens/login_screen.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const GorBookingApp());
}

class GorBookingApp extends StatelessWidget {
  const GorBookingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GOR Booking',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: const ColorScheme.light(
          primary: Colors.black,
          secondary: Colors.grey,
        ),
      ),
      home: const LoginScreen(),
    );
  }
}
