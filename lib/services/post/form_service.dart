// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../constants/app_constants.dart';

class FormService {
  static Future insertDetectedRecord(
    BuildContext context,
    String predCrop,
    String predDisease,
    String latitude,
    String longitude,
    String curDatetime,
    // String symptoms,
    // String remedy,
    // String soilHealth,
    String image1Base64,
  ) async {
    var uri = "${AppConstants.em_baseURL}insertCropDiseaseRecord";
    var postURL = Uri.parse(uri);

    Map<String, String> body = {
      "pred_crop": predCrop,
      "pred_disease": predDisease,
      "lat": latitude,
      "lon": longitude,
      "cur_dateTime": curDatetime,
      // "symptoms": symptoms,
      // "remedy": remedy,
      // "soil_health": soilHealth,
      "img_path": image1Base64,
    };
    print('Pred disease: $predDisease');
    try {
      var response = await http.post(
        postURL,
        body: jsonEncode(body),
        headers: {'Content-Type': 'Application/JSON'},
      );

      var jsonData = jsonDecode(response.body);
      if (jsonData["status"] == true) {
        Future.delayed(const Duration(milliseconds: 100), () {
          AppConstants.successSubmitDialog(context);
        });
      } else {
        Future.delayed(const Duration(milliseconds: 100), () {
          AppConstants.showSnackBar(
            context,
            "Failed to insert data. ${jsonData["message"]}.",
            Colors.red,
          );
        });
      }
    } catch (e) {
      Future.delayed(const Duration(milliseconds: 100), () {
        AppConstants.showSnackBar(
          context,
          "Failed to insert data due to $e.",
          Colors.red,
        );
      });
    }
  }

  static Future insertUserRecordService(
    BuildContext context,
    String farmerN,
    String mobile,
    String location,
    String latitude,
    String longitude,
    String image1Base64,
  ) async {
    var uri = "${AppConstants.em_baseURL}insertUserRecord";
    var postURL = Uri.parse(uri);

    Map<String, dynamic> body = {
      "user_n": farmerN,
      "mobile": mobile,
      "location": location,
      "lat": latitude,
      "lon": longitude,
      "img_path": image1Base64,
    };

    try {
      var response = await http.post(
        postURL,
        body: jsonEncode(body),
        headers: {'Content-Type': 'application/json'},
      );

      var jsonData = jsonDecode(response.body);
      if (jsonData["status"] == true) {
        Future.delayed(const Duration(milliseconds: 100), () {
          AppConstants.successSubmitDialog(context);
        });
      } else {
        Future.delayed(const Duration(milliseconds: 100), () {
          AppConstants.showSnackBar(
            context,
            "Failed to insert data. ${jsonData["message"]}.",
            Colors.red,
          );
        });
      }
    } catch (e) {
      Future.delayed(const Duration(milliseconds: 100), () {
        AppConstants.showSnackBar(
          context,
          "Failed to insert data due to $e.",
          Colors.red,
        );
      });
    }
  }
}
