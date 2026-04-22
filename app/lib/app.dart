import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'theme.dart';

class FaceVeilApp extends StatelessWidget {
  const FaceVeilApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'FaceVeil',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const HomeScreen(),
      );
}
