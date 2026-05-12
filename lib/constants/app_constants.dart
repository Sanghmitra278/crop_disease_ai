import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:page_transition/page_transition.dart';

class AppConstants {
  static const String appName = 'CROP DISEASE DETECTION APP';

  // static String baseURL =
  //     // "https://Uttarpradesh.ncog.gov.in/DataFeederAgricultureDeptMobApp/";
  //      "http://192.168.100.25:8081/";
  static String em_baseURL =
      //  "http://10.0.2.2:8082/";
   "http://14.139.43.115:8090/crop_disease_ml/"; // live_db

  // "http://192.168.100.25:8081/";

  // SHARED PREFERENCES KEYS
  static const String isLogin = 'isLogin';

  // LOGIN DATA
  static const String userName = 'userName';
  static const String userDivision = 'userDivision';
  static const String userPost = 'userPost';
  static const String userMobileNumber = 'userMobileNumber';

  static const String latitude = 'latitude';
  static const String longitude = 'longitude';
  static var primaryColor = Colors.teal;

  // late Position _currentPosition;
  final ImagePicker _picker = ImagePicker();
  final List<Map<String, dynamic>> _imagesWithGpsData = [];
  String pickedImagebase64 = '';

  //SNACK BAR METHOD
  static void showSnackBar(BuildContext context, String msg, Color color) {
    final snackBar = SnackBar(
      content: Text(
        msg,
        style: TextStyle(fontFamily: GoogleFonts.beVietnamPro().fontFamily),
      ),
      backgroundColor: color,
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  //PAGE TRANSITION METHOD
  static void pageTransition(BuildContext context, Widget child) {
    Navigator.pushReplacement(
      context,
      PageTransition(type: PageTransitionType.fade, child: child),
    );
  }

  static Future<Object?> successSubmitDialog(BuildContext context) {
    return AwesomeDialog(
      context: context,
      closeIcon: const Icon(
        Icons.close_rounded,
        color: Colors.black,
        weight: 5,
      ),
      dialogType: DialogType.success,
      borderSide: const BorderSide(color: Colors.green, width: 2),
      width: 400,
      buttonsBorderRadius: const BorderRadius.all(Radius.circular(10)),
      dismissOnTouchOutside: true,
      dismissOnBackKeyPress: false,
      onDismissCallback: (type) {},
      headerAnimationLoop: true,
      animType: AnimType.leftSlide,
      title: 'SUCCESS!!',
      desc: 'Your data recorded successfully!',
      showCloseIcon: true,
      btnCancelOnPress: () {},
      // Optional cancel button
      btnOkOnPress: () {
        Navigator.pop(context);
        // Navigator.push(ll
        //     context,
        //     PageTransition(
        //         type: PageTransitionType.leftToRight,
        //         child: NetCheckPg(index: null))); // Close the current screen
      },
    ).show();
  }

  // Future<bool> sendDataToServer(List<Map<String, dynamic>> data) async {
  //   final uri = Uri.parse('${AppConstants.baseURL}insertCorridorRecord');
  //   try {
  //     final response = await http.post(
  //       uri,
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode({'data': data}),
  //     );
  //
  //     if (response.statusCode == 200) {
  //       print('Data sent successfully!');
  //       return true;
  //     } else {
  //       print('Failed to send data: ${response.statusCode}');
  //       return false;
  //     }
  //   } catch (e) {
  //     print('Error sending data: $e');
  //     return false;
  //   }
  // }
}
