import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gradient_progress_indicator/widget/gradient_progress_indicator_widget.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:slide_to_submit_button/slide_to_submit_button.dart';

import '../constants/app_constants.dart';
import '../image_preview.dart';
import '../model/disease_info2.dart';
import '../services/post/form_service.dart';

class PredictScreen extends StatefulWidget {
  final String userName;
  final String phone;
  final String location;

  const PredictScreen({
    super.key,
    required this.userName,
    required this.phone,
    required this.location,
  });

  @override
  State<PredictScreen> createState() => _PredictScreenState();
}

class _PredictScreenState extends State<PredictScreen> {
  DiseaseInfo2? diseaseInfo;
  final TextEditingController _diseaseInputController = TextEditingController();
  double? _latitude;
  double? _longitude;
  File? _file;
  String? _predictionResult;
  File? pickedImage1;
  String? pickedImage1Base64;
  final double confidence = 0.0;
  String? _predictedRawDisease;
  File? pickedFile;
  bool isDataUploading = false;
  bool isLoading = true;
  bool _isLoading = false;
  String? _errorMessage;
  bool _predictionConfirmed = false;
  bool _showMore = false;
  final GlobalKey _btnKey = GlobalKey();

  Future<void> fetchDiseaseInfo(String diseaseName) async {
    final url = Uri.parse(
      '${AppConstants.em_baseURL}getDiseaseInfo?disease_name=$diseaseName',
    );
    print("⏳ Fetching info for: $diseaseName");
    print("🔗 URL: $url");

    try {
      final response = await http.get(url);
      print("📥 Status: ${response.statusCode}");
      print("📦 Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final info =
            data['data'][0]; // 👈 extract first object from the data array

        setState(() {
          diseaseInfo = DiseaseInfo2(
            about: info['about'] ?? "No info about the disease",
            symptoms: info['symptoms'] ?? "No symptoms info",
            diseaseCause:
                info['disease_cause'] ?? "No info about disease cause",
          );

          _errorMessage = null;
        });
        print('Symptoms: ${diseaseInfo!.symptoms}');
      } else {
        setState(() {
          _errorMessage = "Disease info not found";
          diseaseInfo = null;
        });
      }
    } catch (e) {
      setState(() {
        // _errorMessage = "Error fetching disease info: $e";
        diseaseInfo = null;
      });
      setState(() {
        diseaseInfo = null;
      });

      showDialog(
        context: context,
        builder: (BuildContext context) {
          return Align(
            alignment: Alignment.bottomCenter,
            child: Card(
              elevation: 4,
              color: Colors.teal.shade100,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  "Information about detected disease is not found",
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w500,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
          );
        },
      );
    }
  }

  final List<Map<String, String>> items = [
    {
      'name': 'Apple',
      'url':
          'https://image.similarpng.com/file/similarpng/very-thumbnail/2020/07/Red-Apple-vector-PNG.png',
    },
    {
      'name': 'Blueberry',
      'url':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQdKDr9sDGv-8MuYCRUECMGvJU-04o7Uq-HSqLglrRf7oX-s25bCfGjq-sJ1pjpz1MTkRM&usqp=CAU',
    },
    {
      'name': 'Cherry',
      'url':
          'https://www.kindpng.com/picc/m/13-134963_cherries-png-image-cherry-png-transparent-png.png',
    },
    {
      'name': 'Corn',
      'url':
          'https://i.pinimg.com/736x/c0/2f/eb/c02feb92941a5fed89ab37d9c6184a7c.jpg',
    },
    {
      'name': 'Cucumber',
      'url':
          'https://media.istockphoto.com/id/91516166/photo/cucumber-slices-on-a-white-background.jpg?s=612x612&w=0&k=20&c=n4R8_HB2qEmTgOU3xlINv1Am2Z_Mt4CuJiITPta58vw=',
    },
    {
      'name': 'Grapes',
      'url':
          'https://static.vecteezy.com/system/resources/thumbnails/036/706/310/small/ai-generated-purple-grapes-with-leaves-on-transparent-background-ai-generated-free-png.png',
    },
    {
      'name': 'Guava',
      'url':
          'https://cdn.pixabay.com/photo/2023/07/16/08/24/guava-8130276_1280.png',
    },
    {
      'name': 'Jamun',
      'url':
          'https://www.freshkartfarms.com/assets/img/product_img/450X450/jamun1.jpg',
    },
    {
      'name': 'Mango',
      'url':
          'https://www.shutterstock.com/image-photo/fresh-alphonso-mango-fruit-green-600nw-2452114047.jpg',
    },
    {
      'name': 'Orange',
      'url':
          'https://i.pinimg.com/736x/3c/bf/ec/3cbfec1259635898efae5b57ea3ddea3.jpg',
    },
    {
      'name': 'Peach',
      'url':
          'https://i.pinimg.com/736x/44/7f/eb/447febe56cfa9fbfd308fbd6749fb114.jpg',
    },

    {
      'name': 'Bell Paper',
      'url':
          'https://toppng.com/uploads/preview/green-pepper-11528337125opsekdm300.png',
    },
    {
      'name': 'Pomegranate',
      'url':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRao0E7VPrlDOQO_rcWau8F9o54HgdrqmZUtA&s',
    },
    {
      'name': 'Potato',
      'url':
          'https://images.rawpixel.com/image_png_800/cHJpdmF0ZS9sci9pbWFnZXMvd2Vic2l0ZS8yMDIzLTAzL3JtNjExYmF0Y2gyLWItcG90YXRvLTAwMS5wbmc.png',
    },
    {
      'name': 'Raspberry',
      'url':
          'https://static.vecteezy.com/system/resources/thumbnails/022/825/587/small_2x/raspberry-fruit-raspberries-on-transparent-background-png.png',
    },
    {
      'name': 'Rice',
      'url':
          'https://media.istockphoto.com/id/519309790/photo/pile-of-raw-basmati-rice-with-a-spoon.jpg?s=612x612&w=0&k=20&c=A9A87HykypkOo5qLMQm6bZjBQn83NE1NHMppw8-6Tnc=',
    },

    {
      'name': 'Soybean',
      'url':
          'https://static.vecteezy.com/system/resources/thumbnails/047/829/838/small/soybeans-on-transparent-background-png.png',
    },
    {
      'name': 'Pumpkin',
      'url':
          'https://w7.pngwing.com/pngs/329/100/png-transparent-pumpkin-calabaza-gourd-bell-pepper-summer-squash-pumpkin-food-melon-scary-pumpkin-thumbnail.png',
    },
    {
      'name': 'Strawberry',
      'url':
          'https://rosepng.com/wp-content/uploads/2023/09/sharia_strawberry_isolated_on_white_background_10484eda-49b2-4277-97d6-82b1accb1279-photoroom-png-photoroom.png',
    },
    {
      'name': 'Tea',
      'url':
          'https://media.istockphoto.com/id/157308877/photo/growing-tea-leaves.jpg?s=612x612&w=0&k=20&c=88qSETCeJX2Y2d3M-8_nYUeizN5V_q17NgA0OG1XLh4=',
    },
    {
      'name': 'Tomato',
      'url':
          'https://img.freepik.com/free-psd/tomato-fruit-isolated-transparent-background_191095-15473.jpg',
    },
    {
      'name': 'Wheat',
      'url':
          'https://static.vecteezy.com/system/resources/thumbnails/055/578/183/small_2x/close-up-view-of-immature-wheat-seeds-natural-environment-high-angle-perspective-photo.jpg',
    },
  ];

  void _showImageOptions(BuildContext context, GlobalKey key) async {
    final RenderBox button =
        key.currentContext!.findRenderObject() as RenderBox;
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;

    final Offset position = button.localToGlobal(Offset.zero);

    final value = await showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx, // left
        position.dy + button.size.height, // top = just under the button
        overlay.size.width - position.dx - button.size.width,
        overlay.size.height - position.dy,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      items: [
        PopupMenuItem(
          value: "gallery",
          child: ListTile(
            leading: const Icon(Icons.photo_library, color: Colors.teal),
            title: const Text("Choose from Gallery"),
          ),
        ),
        PopupMenuItem(
          value: "camera",
          child: ListTile(
            leading: const Icon(Icons.camera_alt, color: Colors.teal),
            title: const Text("Capture from Camera"),
          ),
        ),
      ],
    );

    if (value == "gallery") {
      _chooseFromGallery();
    } else if (value == "camera") {
      _captureFromCamera();
    }
  }

  // void _showImageOptions() {
  //   showModalBottomSheet(
  //     context: context,
  //     shape: RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  //     ),
  //     builder: (BuildContext ctx) {
  //       return Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           ListTile(
  //             leading: Icon(Icons.photo_library),
  //             title: Text("Choose from Gallery"),
  //             onTap: () {
  //               Navigator.pop(ctx);
  //               _chooseFromGallery();
  //             },
  //           ),
  //           ListTile(
  //             leading: Icon(Icons.camera_alt),
  //             title: Text("Capture from Camera"),
  //             onTap: () {
  //               Navigator.pop(ctx);
  //               _captureFromCamera();
  //             },
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  @override
  void initState() {
    super.initState(); // TODO: implement initState
    _getLocation();
  }

  @override
  void dispose() {
    _diseaseInputController.dispose();
    super.dispose();
  }

  Future<void> _chooseFromGallery() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      final imageFile = File(pickedFile.path);

      setState(() {
        _file = imageFile;
        pickedImage1 = imageFile;
        pickedImage1Base64 = base64Encode(imageFile.readAsBytesSync());
        // pickedImage1Base64 = "data:image/png;base64,$pickedImage1Base64";
      });

      await _predictImage(imageFile);
    }
  }

  Future<void> _captureFromCamera() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.camera,
    );
    if (pickedFile != null) {
      //  setState(() => _file = File(pickedFile.path));
      setState(() {
        _file = File(pickedFile.path);
        pickedImage1 = File(pickedFile.path);
        pickedImage1Base64 = base64Encode(
          File(pickedFile.path).readAsBytesSync(),
        );
      });
      await _predictImage(_file!);
    }
  }

  Future<void> _predictImage(File imageFile) async {
    // 🔄 Reset state before prediction
    setState(() {
      _isLoading = true;
      _predictionResult = null;
      diseaseInfo = null;
      _predictedRawDisease = null;
      _errorMessage = null;
      _showMore = false;
      _predictionConfirmed = false;
    });

    // ✅ Validate image file
    if (!(await imageFile.exists())) {
      setState(() {
        _isLoading = false;
        _errorMessage = "⚠️ Image file is missing or invalid.";
      });
      return;
    }

    try {
      var uri = Uri.parse("${AppConstants.em_baseURL}predict");
      var request = http.MultipartRequest('POST', uri);
      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      var response = await request.send();
      String respStr = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        if (respStr.trim().isEmpty) {
          setState(() {
            _predictionResult = "⚠️ Empty response from server.";
          });
          return;
        }

        try {
          final parsed = jsonDecode(respStr);
          final rawLabel = parsed['label'] ?? "Unknown___Unknown";

          // Robust confidence extraction
          final confidenceValue =
              double.tryParse(parsed['confidence'].toString()) ?? 0.0;

          // 🌱 Split into crop and disease
          // List<String> parts = rawLabel.split("___");
          // String crop =
          //     parts.isNotEmpty ? parts[0].replaceAll("_", " ") : "Unknown Crop";
          // String disease =
          //     parts.length > 1
          //         ? parts[1].replaceAll("_", " ")
          //         : "Unknown Disease";
          List<String> parts = rawLabel.split("___");

          String crop = parts.isNotEmpty
              ? parts[0].replaceAll("_", " ")
              : "Unknown Crop";

          final disease = parts.length > 1
              ? parts.sublist(1).join(" ").replaceAll("_", " ")
              : "Unknown Disease";

          setState(() {
            _predictionResult =
                "Crop: $crop\n Disease: $disease\n  ${(confidenceValue * 100).toStringAsFixed(2)}%";
            _predictedRawDisease = rawLabel;
          });

          // Optional: Handle confirmation dialog
          // await _showPredictionDialog(context, crop, disease);
        } catch (e) {
          setState(() {
            _predictionResult = "⚠️ Failed to parse response: $respStr";
          });
        }
      } else {
        setState(() {
          _predictionResult = "❌ Server error: ${response.statusCode}";
        });
      }
    } catch (e) {
      setState(() {
        _predictionResult = "🚫 Exception: ${e.toString()}";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _getLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Location permissions are permanently denied, we cannot request permissions.',
      );
    }

    Position position = await Geolocator.getCurrentPosition();
    setState(() {
      _latitude = position.latitude;
      _longitude = position.longitude;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(240.0),
        child: AppBar(
          automaticallyImplyLeading: false,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xffe4879e), Color(0xffc32454)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(50),
                bottomRight: Radius.circular(50),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(),
                        Text(
                          "Crop Health Detection",
                          style: GoogleFonts.laBelleAurore(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 24,
                          ),
                        ),
                        Align(
                          alignment: Alignment.topRight,
                          child: Image.asset(
                            "assets/images/rsac_logo.png",
                            scale: 5.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        'Welcome ${widget.userName} !!',
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: Colors.yellow,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                        // blur background
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            // glass transparency
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              // light border
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(2, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Left side (Lat/Long)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Latitude",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Colors.greenAccent,
                                    ),
                                  ),
                                  Text(
                                    _latitude?.toStringAsFixed(5) ?? "N/A",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    "Longitude",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Colors.greenAccent,
                                    ),
                                  ),
                                  Text(
                                    _longitude?.toStringAsFixed(5) ?? "N/A",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),

                              // Right side (Date/Time)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Icon(
                                    Icons.access_time,
                                    color: Colors.greenAccent,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    DateFormat(
                                      'dd-MM-yyyy',
                                    ).format(DateTime.now()),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.yellowAccent,
                                    ),
                                  ),
                                  Text(
                                    DateFormat(
                                      'hh:mm:ss a',
                                    ).format(DateTime.now()),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.yellowAccent,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(12),
              child: Card(
                color: Colors.white54,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: items.map((crop) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              backgroundImage: NetworkImage(crop['url'] ?? ""),
                              radius: 30,
                              backgroundColor: Colors.white,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              crop['name'] ?? "",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Card(
                color: Colors.white,
                elevation: 8,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      SizedBox(height: 10),
                      // 📸 Image Display
                      _file == null
                          ? Icon(
                              Icons.image_outlined,
                              size: 150,
                              color: Colors.grey[400],
                            )
                          : GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ImagePreviewPage(imageFile: _file!),
                                  ),
                                );
                              },
                              child: Hero(
                                tag: 'selectedImage',
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.file(_file!, height: 240),
                                ),
                              ),
                            ),
                      const SizedBox(height: 20),

                      // 📥 Upload Button
                      ElevatedButton.icon(
                        key: _btnKey,
                        icon: Icon(Icons.camera_alt, color: Colors.white),
                        onPressed: () {
                          _showImageOptions(context, _btnKey);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal.shade700,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 14,
                          ),
                        ),
                        label: Text(
                          "Choose / Capture Image",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ⏳ Loading Animation
                      if (_isLoading)
                        GradientProgressIndicator(
                          radius: 100,
                          duration: 3,
                          strokeWidth: 12,
                          gradientStops: const [0.2, 0.8],
                          gradientColors: const [Colors.white, Colors.grey],
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Text(
                                'Performing ',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Diagnosis...',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // 🧠 Prediction Result
                      if (_predictionResult != null)
                        // Card(
                        //   elevation: 5,
                        //   shape: RoundedRectangleBorder(
                        //     borderRadius: BorderRadius.circular(16),
                        //     side: BorderSide(
                        //       color: Colors.teal.shade200,
                        //       width: 1.5,
                        //     ),
                        //   ),
                        //   margin: const EdgeInsets.symmetric(
                        //     horizontal: 24,
                        //     vertical: 12,
                        //   ),
                        //   child: Container(
                        //     decoration: BoxDecoration(
                        //       borderRadius: BorderRadius.circular(16),
                        //       gradient: LinearGradient(
                        //         colors: [
                        //           Colors.teal.shade100,
                        //           Colors.teal.shade50,
                        //         ],
                        //         begin: Alignment.topLeft,
                        //         end: Alignment.bottomRight,
                        //       ),
                        //       boxShadow: [
                        //         BoxShadow(
                        //           color: Colors.teal.shade100.withOpacity(0.4),
                        //           blurRadius: 12,
                        //           offset: Offset(0, 6),
                        //         ),
                        //       ],
                        //     ),
                        //     padding: const EdgeInsets.symmetric(
                        //       vertical: 16,
                        //       horizontal: 20,
                        //     ),
                        //     child: RichText(
                        //       textAlign: TextAlign.center,
                        //       text: TextSpan(
                        //         style: TextStyle(
                        //           fontSize: 18,
                        //           fontWeight: FontWeight.w600,
                        //           color: Colors.teal.shade900,
                        //           letterSpacing: 0.5,
                        //           height: 1.8,
                        //         ),
                        //         children: [
                        //           if (_predictionResult != null
                        //           // _predictionResult!.contains("Crop")
                        //           ) ...[
                        //             TextSpan(
                        //               text: "Crop: ",
                        //               style: TextStyle(
                        //                 fontWeight: FontWeight.bold,
                        //                 color: Colors.black,
                        //               ),
                        //             ),
                        //             TextSpan(
                        //               text:
                        //               '${_predictionResult!.split('\n')[0].replaceFirst("Crop: ", "")}\n',
                        //             ),
                        //             TextSpan(
                        //               text: "Disease: ",
                        //               style: TextStyle(
                        //                 fontWeight: FontWeight.bold,
                        //                 color: Colors.black,
                        //               ),
                        //             ),
                        //             TextSpan(
                        //               text:
                        //               '${_predictionResult!.split('\n')[1].replaceFirst("Disease: ", "")}\n',
                        //             ),
                        //             TextSpan(
                        //               text:
                        //               '${_predictionResult!.split('\n')[1].replaceFirst("Disease: ", "")}\n',
                        //             ),
                        //             TextSpan(
                        //               text: "Confidence Score: ",
                        //               style: TextStyle(
                        //                 fontWeight: FontWeight.bold,
                        //                 color: Colors.black,
                        //               ),
                        //             ),
                        //             TextSpan(
                        //               text: _predictionResult!
                        //                   .split('\n')[2]
                        //                   .replaceFirst("Confidence Score: ", ""),
                        //             ),
                        //           ] else
                        //             TextSpan(text: _predictionResult ?? ""),
                        //         ],
                        //       ),
                        //     ),
                        //   ),
                        // ),
                        Card(
                          elevation: 6,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: Colors.teal.shade300,
                              width: 1.2,
                            ),
                          ),
                          margin: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: LinearGradient(
                                colors: [
                                  Colors.teal.shade50,
                                  Colors.teal.shade100,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.teal.shade200.withOpacity(0.3),
                                  blurRadius: 10,
                                  offset: Offset(0, 5),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 20,
                              horizontal: 18,
                            ),
                            child: _predictionResult != null
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Crop
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.agriculture,
                                            color: Colors.teal.shade900,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            "Crop: ${_predictionResult!.split('\n')[0].replaceFirst("Crop: ", "")}",
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.teal.shade900,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),

                                      // Disease
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.coronavirus,
                                            color: Colors.red.shade400,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              "Disease: ${_predictionResult!.split('\n')[1].replaceFirst("Disease: ", "")}",
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.black87,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      // Disease Cause
                                      const SizedBox(height: 8),

                                      // Confidence Score
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.verified,
                                            color: Colors.green.shade600,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            "Confidence Score: ",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 16,
                                            ),
                                          ),
                                          //  const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 6,
                                              horizontal: 0,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.green.shade100,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              _predictionResult!
                                                  .split('\n')[2]
                                                  .replaceFirst(
                                                    "Confidence Score: ",
                                                    "",
                                                  ),
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.green,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  )
                                : Text(
                                    _predictionResult ?? "",
                                    style: const TextStyle(fontSize: 16),
                                  ),
                          ),
                        ),
                      const SizedBox(height: 5),
                      // 🔍 Show More Info Button
                      if (_predictedRawDisease != null)
                        Align(
                          alignment: Alignment.topRight,
                          child: ElevatedButton(
                            onPressed: () async {
                              if (!_showMore && diseaseInfo == null) {
                                await fetchDiseaseInfo(_predictedRawDisease!);
                              }
                              setState(() => _showMore = !_showMore);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black87,
                              foregroundColor: Colors.white,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(_showMore ? "Hide Info" : "Show More"),
                                const SizedBox(width: 6),
                                Icon(
                                  _showMore
                                      ? Icons.expand_less
                                      : Icons.expand_more,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (_showMore && diseaseInfo != null)
              Padding(
                padding: const EdgeInsets.all(5.0),
                child: Card(
                  color: Colors.green.shade50,
                  elevation: 12,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(2.0),
                              child: SizedBox(
                                width: MediaQuery.of(context).size.width / 1.2,
                                child: Center(
                                  child: Card(
                                    color: Colors.white,
                                    elevation: 10,
                                    shadowColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: BorderSide(
                                        color: Colors.white54,
                                        width: 2,
                                      ),
                                    ),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Logo
                                          Container(
                                            margin: const EdgeInsets.only(
                                              right: 12,
                                            ),
                                            child: Image.asset(
                                              "assets/images/icar.png",
                                              width: 60,
                                              height: 60,
                                              fit: BoxFit.contain,
                                            ),
                                          ),

                                          // Text Section
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: const [
                                                Text(
                                                  "Source",
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                                SizedBox(height: 4),
                                                Text(
                                                  "ICAR (Indian Council of Agricultural Research)\n"
                                                  "Central Integrated Pest Management Centres (CIPMCs)",
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontStyle: FontStyle.italic,
                                                    color: Colors.green,
                                                    fontWeight: FontWeight.bold,
                                                    height: 1.4,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5),
                        Text(
                          "Crop Status Breakdown",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal[700],
                          ),
                        ),
                        SizedBox(height: 8),
                        Card(
                          elevation: 4,
                          shadowColor: Colors.teal,
                          color: Colors.grey.shade100,

                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              diseaseInfo!.about,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 12),
                        // Disease cause section
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.bug_report, color: Colors.redAccent),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  "Pathogen: ${diseaseInfo!.diseaseCause}",
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.red.shade800,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 12),

                        // Symptoms section
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.add_circle,
                                        color: Colors.tealAccent,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        "Symptoms",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.teal,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 10),

                                  // Split and map symptoms
                                  ...diseaseInfo!.symptoms
                                      .split(";")
                                      .where(
                                        (s) => s.trim().isNotEmpty,
                                      ) // remove empty ones
                                      .map(
                                        (symptom) => Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 4.0,
                                            horizontal: 10.0,
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Icon(
                                                Icons.check_circle,
                                                color: Colors.green,
                                                size: 18,
                                              ),
                                              SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  symptom.trim(),
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                ],
                              ),
                              SizedBox(height: 10),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: SlideToSubmit(
                            sliderWidth: 150,
                            sliderIcon: Icons.send,
                            text: "Submit Now",
                            onSubmit: (controller) async {
                              // Example: you probably already have these values from your widget/state
                              String farmerN = widget.userName;
                              String mobile = widget.phone;
                              String location = widget.location;
                              // String latitude = "22.5726"; // replace with Geolocator lat
                              // String longitude = "88.3639"; // replace with Geolocator lon
                              // String image1Base64 = ""; // pass image if available

                              await FormService.insertUserRecordService(
                                context,
                                farmerN,
                                mobile,
                                location,
                                _latitude!.toString(),
                                _longitude!.toString(),
                                pickedImage1Base64!,
                              );
                              print(_latitude);
                              controller.reset(); // reset slider after submit
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            // ❗ Error Message
            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Colors.red),
                ),
              ),
            // Padding(
            //   padding: const EdgeInsets.all(8.0),
            //   child: SlideToSubmit(
            //     sliderWidth: 150,
            //     onSubmit: (controller) {
            //       // Example lat/lon values (replace with your actual logic from Geolocator)
            //       double latitude = 22.5726;
            //       double longitude = 88.3639;
            //
            //       AwesomeDialog(
            //         context: context,
            //         dialogType: DialogType.success,
            //         animType: AnimType.scale,
            //         title: "Success!",
            //         desc:
            //         "Data Submitted Successfully 🎉\n\n"
            //             "👤 Name: ${widget.userName}\n"
            //             "📱 Phone: ${widget.phone}\n"
            //             "📍 Location: ${widget.location}\n"
            //             "🗺 Lat: $latitude, Lon: $longitude",
            //         btnOkOnPress: () {},
            //       ).show();
            //
            //       controller.reset(); // reset the slider after submit
            //     },
            //     sliderIcon: Icons.send,
            //     text: "Submit Now",
            //   ),
            // ),
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
