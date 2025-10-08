import 'package:flutter/material.dart';
import 'package:randomimage/app/theme/theme.dart';
import 'package:randomimage/features/random_image/presentation/pages/random_image_page.dart';

class RandomImageApp extends StatelessWidget {
  const RandomImageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Random Image',
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: ThemeMode.system,
      home: const RandomImagePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
