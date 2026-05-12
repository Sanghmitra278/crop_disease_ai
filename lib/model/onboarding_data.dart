import 'package:flutter/material.dart';

import '../constants.dart';

class OnboardingPageModel {
  final String title;
  final String description;
  final String image;
  final Color bgColor;
  final Color textColor;

  OnboardingPageModel({
    required this.title,
    required this.description,
    required this.image,
    this.bgColor = Colors.blue,
    this.textColor = Colors.white
  });
}

List<OnboardingPageModel> onboardingPages = [
  OnboardingPageModel(
    title: Constants.titleOne,
    description: Constants.descriptionOne,
    image: Constants.imageOne,
    bgColor: Color(0xD2244F1B),
  ),
  OnboardingPageModel(
    title: Constants.titleTwo,
    description: Constants.descriptionTwo,
    image: Constants.imageTwo,
    bgColor: const Color(0xff6b6121),
  ),
  OnboardingPageModel(
    title: Constants.titleThree,
    description: Constants.descriptionThree,
    image: Constants.imageThree,
    bgColor: const Color(0xff413c17),
  ),
];
