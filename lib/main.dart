import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'screens/main_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CarClassifierApp());
}

class CarClassifierApp extends StatelessWidget {
  const CarClassifierApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Arabul',
      theme: AppTheme.lightTheme,
      home: const MainShell(),
    );
  }
}
