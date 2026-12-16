import 'package:flutter/material.dart';

import 'screens/home_page.dart';
import 'ui/theme.dart';

void main() {
  runApp(const Meov2rayApp());
}

class Meov2rayApp extends StatelessWidget {
  const Meov2rayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppTheme.wrap((light, dark) {
      return MaterialApp(
        title: 'meov2ray',
        debugShowCheckedModeBanner: false,
        theme: light,
        darkTheme: dark,
        themeMode: ThemeMode.system,
        home: const HomePage(),
      );
    });
  }
}
