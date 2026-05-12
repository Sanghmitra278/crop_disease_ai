import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:page_transition/page_transition.dart';

import 'modules/predict_Screen.dart';

class FarmerDetailsPage extends StatefulWidget {
  const FarmerDetailsPage({super.key});

  @override
  _FarmerDetailsPageState createState() => _FarmerDetailsPageState();
}

class _FarmerDetailsPageState extends State<FarmerDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  String farmerName = '';
  String phone = '';
  String location = '';

  File? pickedImage1;
  String? pickedImage1Base64;
  double _latitude = 0.0;
  double _longitude = 0.0;

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  Future<void> _getLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) return;
    Position position = await Geolocator.getCurrentPosition();
    setState(() {
      _latitude = position.latitude;
      _longitude = position.longitude;
    });
  }

  Future _openCamera() async {
    XFile? pickedFile = await ImagePicker().pickImage(
      source: ImageSource.camera,
      imageQuality: 50,
    );
    if (pickedFile != null) {
      setState(() {
        pickedImage1 = File(pickedFile.path);
        pickedImage1Base64 = base64Encode(
          File(pickedFile.path).readAsBytesSync(),
        );
      });
    }
  }

  Widget _buildTextField({
    required String label,
    IconData? icon,
    TextInputType keyboardType = TextInputType.text,
    FormFieldSetter<String>? onSaved,
    FormFieldValidator<String>? validator,
    int? maxLength,
  }) {
    return TextFormField(
      decoration: InputDecoration(
        labelText: label,
        prefixIcon:
            icon != null ? Icon(icon, color: Colors.green.shade600) : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.green.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.green.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.green, width: 1.5),
        ),
        counterText: "",
      ),
      keyboardType: keyboardType,
      onSaved: onSaved,
      validator: validator,
      maxLength: maxLength,
    );
  }

  Widget _buildSubmitButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 22),
      label: Text(
        text,
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green.shade600,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(vertical: 14, horizontal: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 4,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 1.0,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  offset: Offset(0, -3),
                ),
              ],
            ),
            child: SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Handle
                  Center(
                    child: Container(
                      width: 50,
                      height: 6,
                      margin: EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  // Animation
                  Lottie.asset('assets/anim/farmer.json', height: 120),
                  const SizedBox(height: 10),

                  // Card
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(35),
                    ),
                    elevation: 8,
                    color: Colors.white,
                    shadowColor: Colors.black,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Center(
                            //   child: Container(
                            //     height: 100,
                            //     width: 110,
                            //     decoration: BoxDecoration(
                            //       border: Border.all(color: Colors.tealAccent,width: 3),
                            //       borderRadius: BorderRadius.circular(50)
                            //     ),
                            //     child: Icon(
                            //       Icons.person,
                            //       size: 100,
                            //       color: Colors.teal,
                            //     ),
                            //   ),
                            // ),
                            SizedBox(height: 5,),
                            Center(
                              child: Text(
                                " User Profile",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade800,
                                ),
                              ),
                            ),
                            SizedBox(height: 20),
                            _buildTextField(
                              label: "Full Name",
                              icon: Icons.person,
                              onSaved: (val) => farmerName = val!,
                              validator:
                                  (val) => val!.isEmpty ? 'Enter name' : null,
                            ),
                            SizedBox(height: 14),
                            _buildTextField(
                              label: "Phone Number",
                              icon: Icons.phone,
                              keyboardType: TextInputType.phone,
                              maxLength: 10,
                              onSaved: (val) => phone = val!,
                              validator:
                                  (val) =>
                                      val!.length < 10
                                          ? 'Enter valid phone'
                                          : null,
                            ),
                            SizedBox(height: 14),
                            _buildTextField(
                              label: " Area Name",
                              icon: Icons.location_city,
                              onSaved: (val) => location = val!,
                              validator:
                                  (val) => val!.isEmpty ? 'Enter area' : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 30),

                  // Action Button
                  _buildSubmitButton(
                    text: "Proceed to Image Scanning",
                    icon: Icons.camera,
                    onPressed: _submitForm,
                  ),
                  SizedBox(height: 40),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      // Navigate to the PredictScreen with the form data
      Navigator.push(
        context,
        PageTransition(
          type: PageTransitionType.fade,
          child: PredictScreen(
            userName: farmerName,
            phone: phone,
            location: location,
          ),
        ),
      );
    }
  }
}
