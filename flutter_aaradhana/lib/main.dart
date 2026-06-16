import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'features/panchangam/panchangam_screen.dart';

void main() {
  runApp(const AaradhanaApp());
}

class AaradhanaApp extends StatelessWidget {
  const AaradhanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aaradhana',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const PanchangamScreen(),
    );
  }
}
