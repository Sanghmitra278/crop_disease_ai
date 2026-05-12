import 'package:crop_disease_ai/user_details.dart';
import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';

class OnboardingPage extends StatelessWidget {
  OnboardingPage({super.key});

  final List<PageViewModel> pages = [
    PageViewModel(
      title: "Welcome to Crop Health Detector",
      body: "Quickly detect diseases in your crops using smart AI technology.",
      image: buildImage('https://cdn-icons-png.flaticon.com/512/2909/2909592.png'),
      decoration: getPageDecoration(Colors.greenAccent.shade100, Colors.green.shade300),
    ),
    PageViewModel(
      title: "Snap & Diagnose",
      body: "Upload or take a photo of a leaf to get instant diagnosis.",
      image: buildImage('https://cdn-icons-png.flaticon.com/512/7280/7280173.png'),
      decoration: getPageDecoration(Colors.orangeAccent.shade100, Colors.deepOrange.shade300),
    ),
    PageViewModel(
      title: "Get Remedies",
      body: "View symptoms, prevention, and treatment advice to safeguard your crops.",
      image: buildImage('https://cdn-icons-png.flaticon.com/512/3928/3928961.png'),
      decoration: getPageDecoration(Colors.purpleAccent.shade100, Colors.deepPurple.shade300),
    ),
  ];

  static Widget buildImage(String url) => Center(
    child: Container(
      height: 180,
      width: 180,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 15,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Image.network(url),
    ),
  );

  static PageDecoration getPageDecoration(Color startColor, Color endColor) {
    return PageDecoration(
      titleTextStyle: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
      bodyTextStyle: TextStyle(fontSize: 18, color: Colors.white.withOpacity(0.9)),
      imagePadding: EdgeInsets.only(top: 30),
      contentMargin: EdgeInsets.symmetric(horizontal: 20),
      boxDecoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [startColor, endColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: IntroductionScreen(
        pages: pages,
        onDone: () {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) =>  FarmerDetailsPage()),
          );

        },
        onSkip: () {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => FarmerDetailsPage()),
          );

        },
        showSkipButton: true,
        skip: const Text("Skip", style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
        next: const Icon(Icons.arrow_forward_ios, color: Colors.white),
        done: const Text("Start", style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
        dotsDecorator: DotsDecorator(
          size: Size(10, 10),
          activeSize: Size(22, 10),
          activeColor: Colors.white,
          color: Colors.white54,
          activeShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(25)),
          ),
        ),
        globalBackgroundColor: Colors.transparent,
      ),
    );
  }
}
