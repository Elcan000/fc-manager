import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'features/auth/auth_screens.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FaApp());
}

class FaApp extends StatelessWidget {
  const FaApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'F.A. Manager',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const SplashScreen(),
    );
  }
}
