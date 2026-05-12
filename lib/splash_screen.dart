import 'dart:async';
import 'package:crop_disease_ai/user_details.dart';
import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeController.forward();
    _slideController.forward();

    // Navigate after splash
    Timer(const Duration(seconds: 4), () {
      Navigator.pushReplacement(
        context,
        PageTransition(
          type: PageTransitionType.rightToLeft,
          duration: const Duration(milliseconds: 600),
          child:  FarmerDetailsPage(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          /// 🌿 Background Image (fixed scaling)
          Image.asset("assets/images/bg_wall.png", fit: BoxFit.cover),

          /// 🎨 Gradient Overlay (refined)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.yellow.shade300.withOpacity(0.85),
                  Colors.black.withOpacity(0.45),
                  Colors.black,
                ],
              ),
            ),
          ),

          /// ✨ Animated Content
          SafeArea(
            child: FadeTransition(
              opacity: _fadeController,
              child: SlideTransition(
                position:
                    Tween<Offset>(
                      begin: const Offset(0, 0.25),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(
                        parent: _slideController,
                        curve: Curves.easeOutCubic,
                      ),
                    ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    /// Logo
                    Image.asset("assets/images/rsac_logo.png", height: 80),
                    const SizedBox(height: 18),

                    /// App Title
                    const Text(
                      'Crop Health Detector',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.lightBlueAccent,
                        letterSpacing: 0.5,
                      ),
                    ),

                    const SizedBox(height: 8),

                    /// Tagline
                    Text(
                      'Diagnose diseases, protect your harvest',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.greenAccent.shade400,
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
