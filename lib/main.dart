import 'package:crop_disease_ai/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:heroine/heroine.dart';
void main() {
  runApp( MaterialApp(
    home: SplashScreen(),
    navigatorObservers: [HeroineController()],
    debugShowCheckedModeBanner: false,
  ));
}

