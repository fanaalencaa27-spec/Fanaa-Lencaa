import 'package:flutter/material.dart';
import 'screens/login/login_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BetXApp());
}

class BetXApp extends StatelessWidget {
  const BetXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BetX Ethiopia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7F2),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0B7A53),
          primary: const Color(0xFF0B7A53),
          secondary: const Color(0xFFFFC928),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF083D2B),
          foregroundColor: Colors.white,
        ),
      ),
      home: const LoginScreen(),
    );
  }
}
