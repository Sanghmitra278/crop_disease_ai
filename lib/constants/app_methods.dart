// import 'dart:convert';
// import 'dart:io';
//
// // import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:geolocator/geolocator.dart';
//
// import 'package:path/path.dart' as path;
// import 'package:http/http.dart' as http;
//
// class AppMethods {
//   double _latitude = 0.0;
//   double _longitude = 0.0;
//
//   Future<void> _getLocation() async {
//     LocationPermission permission = await Geolocator.checkPermission();
//
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//       if (permission == LocationPermission.denied) {
//         return Future.error('Location permissions are denied');
//       }
//     }
//
//     if (permission == LocationPermission.deniedForever) {
//       return Future.error(
//         'Location permissions are permanently denied, we cannot request permissions.',
//       );
//     }
//
//     Position position = await Geolocator.getCurrentPosition();
//     setState(() {
//       _latitude = position.latitude;
//       _longitude = position.longitude;
//     });
//   }
// }
