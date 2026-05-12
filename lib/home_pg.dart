import 'dart:convert';
import 'dart:io';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:crop_disease_ai/services/post/form_service.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gradient_progress_indicator/widget/gradient_progress_indicator_widget.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'constants/app_constants.dart';
import 'image_preview.dart';
import 'model/disease_info.dart';

class HomePg extends StatefulWidget {
  const HomePg({super.key});

  @override
  State<HomePg> createState() => _HomePgState();
}

class _HomePgState extends State<HomePg> {
  DiseaseInfo? diseaseInfo;
  File? _file;
  String? _predictionResult;
  String? _predictedRawDisease; // stores the raw disease name for API
  bool _isLoading = false;
  bool _showMore = false;
  String? _errorMessage;
  bool _predictionConfirmed = false;
  final bool _userRejectedPrediction = false;
  final TextEditingController _diseaseInputController = TextEditingController();
  final TextEditingController _cropNameController = TextEditingController();
  double? _latitude;
  double? _longitude;
  late var formattedDisease = '';
  final double confidence = 0.0;
  File? pickedImage1;
  String? pickedImage1Base64;
  File? pickedFile;
  bool isDataUploading = false;
  bool isLoading = true;
  final bool _isHealthy = false;

  final String crop = "Tomato";
  final String disease = "Leaf mold";
  final String scientificName = "Passalora fulva";

  final List<String> diseaseImages = [
    "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ2AjG2S8HIYT7HTndKPRfuMKOfEZd1BVRpTQ&s",
    "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSZL0z428h-26mGvazVBn4pwfqLAh-MfhSdsg&s",
    "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQNs2r-uItOY7Zm-r6xNUlMLDKkp9xsSr4mPlFpo_gUaHHUnAxy_o-orfiKztre8PLjrzo&usqp=CAU",
  ];

  final String aboutDisease =
      "Tomato leaf mold, caused by the fungus Passalora fulva, "
      "is a disease characterized by pale green spots on the upper leaf surface.";

  final List<String> symptoms = [
    "Pale green spots on upper leaf surface",
    "Velvety olive-green to grayish patches on underside",
    "Yellowing and curling leaves",
    "Premature defoliation",
    "Damage to fruits and flowers in severe cases",
  ];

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
          diseaseInfo = DiseaseInfo(
            about_info: info['about'] ?? "No info about the disease",
            symptoms: info['symptoms'] ?? "No symptoms info",
            remedy: info['remedy'] ?? "No remedy info",
            soil_health: info['soil_health'] ?? "No soil health info",
            diseaseName: '',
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

// ✅ Read status from backend
          final status = parsed['status'] ?? "success";
          final rawLabel = parsed['label'] ?? "Unknown___Unknown";
          final confidenceValue =
              double.tryParse(parsed['confidence'].toString()) ?? 0.0;

          if (status == "no_match") {
            setState(() {
              _predictionResult =
              "⚠️ No Data Found\nConfidence: ${(confidenceValue * 100).toStringAsFixed(2)}%";
              _predictedRawDisease = null;
            });
            if (confidenceValue < 0.8) {
              // Show mild warning like:
              // "Prediction confidence is moderate."
              setState(() {
                _predictionResult =
                "Prediction confidence is moderate. ${(confidenceValue * 100).toStringAsFixed(2)}%";
                _predictedRawDisease = null;
              });

            }
            return;
          }

          // 🌱 Split into crop and disease
          // List<String> parts = rawLabel.split("___");
          // String crop =
          //     parts.isNotEmpty ? parts[0].replaceAll("_", " ") : "Unknown Crop";
          // String disease =
          //     parts.length > 1
          //         ? parts[1].replaceAll("_", " ")
          //         : "Unknown Disease";
          List<String> parts = rawLabel.split("___");

          String crop =
          parts.isNotEmpty ? parts[0].replaceAll("_", " ") : "Unknown Crop";

          final disease =
          parts.length > 1
              ? parts.sublist(1).join(" ").replaceAll("_", " ")
              : "Unknown Disease";

          setState(() {
            _predictionResult =
            "Crop: $crop\nDisease: $disease\nConfidence: ${(confidenceValue * 100).toStringAsFixed(2)}%";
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

  // Future<void> captureAndUploadImage(CameraController controller) async {
  //   final image = await controller.takePicture();
  //   final uri = Uri.parse("${AppConstants.em_baseURL}retrain");
  //
  //   var request = http.MultipartRequest('POST', uri);
  //   request.files.add(await http.MultipartFile.fromPath('image', image.path));
  //
  //   var response = await request.send();
  //   print(await response.stream.bytesToString());
  // }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext ctx) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.photo_library),
              title: Text("Choose from Gallery"),
              onTap: () {
                Navigator.pop(ctx);
                _chooseFromGallery();
              },
            ),
            ListTile(
              leading: Icon(Icons.camera_alt),
              title: Text("Capture from Camera"),
              onTap: () {
                Navigator.pop(ctx);
                _captureFromCamera();
              },
            ),
          ],
        );
      },
    );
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

  @override
  Widget build(BuildContext context) {
    double confidence = 0.0;
    final lines = _predictionResult?.split('\n') ?? [];

    // Safely extract disease
    String disease = '';
    if (lines.length > 1) {
      disease = '${lines[1].replaceFirst("Disease: ", "")}\n';
    } else {
      disease = 'Not Available\n';
    }

    // Safely extract confidence
    if (lines.length > 2) {
      final confidenceString =
      lines[2].replaceFirst("Confidence Score: ", "").trim();
      confidence = double.tryParse(confidenceString) ?? 0.0;
    }
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(230.0),
        child: AppBar(
          automaticallyImplyLeading: false,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue, Colors.black],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomRight: Radius.circular(120),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "Crop Health Detection",
                      style: GoogleFonts.habibi(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      elevation: 0,
                      color: Colors.transparent,
                      shadowColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: const [
                                Icon(
                                  Icons.location_on,
                                  color: Colors.greenAccent,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Current Location',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.tealAccent,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Latitude",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black87,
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
                                        color: Colors.black,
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
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: Colors.yellow,
                                      ),
                                    ),
                                    Text(
                                      DateFormat(
                                        'hh:mm:ss a',
                                      ).format(DateTime.now()),
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: Colors.yellow,
                                      ),
                                    ),
                                  ],
                                ),
                                //SizedBox(height: 0,)
                              ],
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
        ),
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(12),
              child: Row(
                children:
                    items.map((crop) {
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

            Text(
              "Selected crops",
              style: GoogleFonts.aBeeZee(
                color: Colors.green.shade800,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
            SizedBox(height: 10),
            SizedBox(height: 16),
            Card(
              color: Colors.white,
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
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
                                builder:
                                    (_) => ImagePreviewPage(imageFile: _file!),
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
                      icon: Icon(Icons.camera_alt, color: Colors.white),
                      onPressed: _showImageOptions,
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
                      Card(
                        elevation: 5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: Colors.teal.shade200,
                            width: 1.5,
                          ),
                        ),
                        margin: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: LinearGradient(
                              colors: [
                                Colors.teal.shade100,
                                Colors.teal.shade50,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.teal.shade100.withOpacity(0.4),
                                blurRadius: 12,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 20,
                          ),
                          child: RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.teal.shade900,
                                letterSpacing: 0.5,
                                height: 1.8,
                              ),
                              children: [
                                // if (_predictionResult != null
                                // // _predictionResult!.contains("Crop")
                                // ) ...[
                                //   TextSpan(
                                //     text: "Crop: ",
                                //     style: TextStyle(
                                //       fontWeight: FontWeight.bold,
                                //       color: Colors.black,
                                //     ),
                                //   ),
                                //   TextSpan(
                                //     text: lines.isNotEmpty
                                //         ? lines[0].replaceFirst("Crop: ", "") +
                                //         '\n'
                                //         : "Crop: Unknown\n",
                                //   ),
                                //   TextSpan(
                                //     text: lines.length > 1
                                //         ? lines[1].replaceFirst(
                                //         "Disease: ", "") + '\n'
                                //         : "Disease: Not Available\n",
                                //   ),
                                //   TextSpan(
                                //     text:
                                //     '${_predictionResult!.split('\n')[1]
                                //         .replaceFirst("Disease: ", "")}\n',
                                //   ),
                                //   TextSpan(
                                //     text: lines.length > 2
                                //         ? lines[2].replaceFirst(
                                //         "Confidence Score: ", "")
                                //         : "Confidence: N/A",
                                //   ),
                                //   TextSpan(
                                //     text: _predictionResult!
                                //         .split('\n')[2]
                                //         .replaceFirst("Confidence Score: ", ""),
                                //   ),
                                // ] else
                                //   TextSpan(text: _predictionResult ?? ""),
                                if (_predictionResult != null &&
                                    _predictionResult!.isNotEmpty) ...[
                                  // Split safely once
                                  TextSpan(
                                    text: "Crop: ",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        lines.isNotEmpty
                                            ? '${lines[0].replaceFirst("Crop: ", "")}\n'
                                            : "Crop: Unknown\n",
                                  ),

                                  TextSpan(
                                    text: "Disease: ",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        lines.length > 1
                                            ? '${lines[1].replaceFirst("Disease: ", "")}\n'
                                            : "Disease: Not Available\n",
                                  ),
                                  TextSpan(
                                    text: "Confidence Score: ",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        lines.length > 2
                                            ? lines[2].replaceFirst(
                                              "Confidence Score: ",
                                              "",
                                            )
                                            : "Confidence: N/A",
                                  ),
                                ] else ...[
                                  TextSpan(
                                    text: "No prediction results available.",
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // 📝 Manual Correction UI
            if (_userRejectedPrediction && _file != null) ...[
              const SizedBox(height: 20),
              Card(
                color: Colors.orange.shade50,
                elevation: 10,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Correct Crop Name",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _cropNameController,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'e.g., Tomato',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Correct Disease Name",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _diseaseInputController,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'e.g., Bacterial_spot',
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: Icon(Icons.download_outlined),
                        label: Text("Record Details"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange.shade700,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () async {
                          final crop = _cropNameController.text.trim();
                          final disease = _diseaseInputController.text.trim();
                          final imageId = pickedImage1Base64!;
                          if (crop.isEmpty || disease.isEmpty) return;
                          // await submitFeedback(
                          //   imageId: pickedImage1Base64!,
                          //   // e.g., file name or generated UUID
                          //   isCorrect: true,
                          //   correctLabel: _cropNameController.text,
                          //   // optional if incorrect
                          //   correctDisease: _diseaseInputController.text,
                          // );
                          formattedDisease = '${crop}___$disease';
                          print('Image Path :$imageId');
                          print(formattedDisease);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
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
                      Icon(_showMore ? Icons.expand_less : Icons.expand_more),
                    ],
                  ),
                ),
              ),
            // 📄 Disease Info Display
            if (_showMore && diseaseInfo != null)
              // InkWell(
              //   onTap: () {
              //     Navigator.of(context).push(
              //       PageRouteBuilder(
              //         pageBuilder:
              //             (context, animation, secondaryAnimation) =>
              //                 HomePg(selectedCrops: widget.selectedCrops),
              //         transitionsBuilder: (
              //           context,
              //           animation,
              //           secondaryAnimation,
              //           child,
              //         ) {
              //           final tween = Tween(
              //             begin: const Offset(0.0, 1.0),
              //             end: Offset.zero,
              //           ).chain(CurveTween(curve: Curves.easeOutCubic));
              //           return SlideTransition(
              //             position: animation.drive(tween),
              //             child: child,
              //           );
              //         },
              //       ),
              //     );
              //   },
              //   child: Card(
              //     margin: const EdgeInsets.symmetric(
              //       vertical: 20,
              //       horizontal: 16,
              //     ),
              //     elevation: 8,
              //     shadowColor: Colors.teal.shade200,
              //     color: Colors.white,
              //     shape: RoundedRectangleBorder(
              //       borderRadius: BorderRadius.circular(24),
              //     ),
              //     child: Padding(
              //       padding: const EdgeInsets.all(24),
              //       child: Column(
              //         crossAxisAlignment: CrossAxisAlignment.start,
              //         children: [
              //           // Title
              //          // if(disease == 'healthy' || 'Healthy')
              //           Text(
              //             "About the Disease",
              //             style: TextStyle(
              //               color: Colors.teal.shade700,
              //               fontSize: 22,
              //               fontWeight: FontWeight.bold,
              //             ),
              //           ),
              //           const SizedBox(height: 16),
              //           // About Info
              //           Text(
              //             diseaseInfo!.about_info,
              //             style: GoogleFonts.abyssinicaSil(
              //               color: Colors.grey.shade800,
              //               fontSize: 18,
              //               height: 1.4,
              //             ),
              //           ),
              //           const SizedBox(height: 24),
              //
              //           // Custom info sections
              //           _buildInfoBlock(
              //             icon: Icons.local_hospital,
              //             title: "Symptoms",
              //             content: diseaseInfo!.symptoms,
              //             backgroundColor: Colors.red.shade50,
              //             iconColor: Colors.redAccent,
              //           ),
              //           const SizedBox(height: 16),
              //           _buildInfoBlock(
              //             icon: Icons.healing,
              //             title: "Remedy",
              //             content: diseaseInfo!.remedy,
              //             backgroundColor: Colors.green.shade50,
              //             iconColor: Colors.green,
              //           ),
              //           const SizedBox(height: 16),
              //           _buildInfoBlock(
              //             icon: Icons.eco,
              //             title: "Soil Health",
              //             content: diseaseInfo!.soil_health,
              //             backgroundColor: Colors.brown.shade100,
              //             iconColor: Colors.blueAccent,
              //           ),
              //         ],
              //       ),
              //     ),
              //   ),
              // ),
              // ❗ Error Message
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: Colors.red),
                  ),
                ),
            SizedBox(height: 10),
            // ElevatedButton(
            //   onPressed: () {
            //     print(
            //       "Prediction Result: ${_predictionResult}\n Symptoms: ${diseaseInfo!.symptoms}\n Remedy: ${diseaseInfo!.remedy}\n  Soil Health: ${diseaseInfo!.soil_health}",
            //     );
            //     print(pickedImage1Base64!);
            //   },
            //   child: Text("Submit"),
            // ),
            SizedBox(height: 10),
            Container(
              height: 400,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.green.shade100, // you can set a background color
                borderRadius: BorderRadius.all(
                  Radius.circular(20), // rounded corners
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    // === Image Carousel ===
                    CarouselSlider(
                      options: CarouselOptions(
                        height: 200,
                        enlargeCenterPage: true,
                        autoPlay: true,
                        aspectRatio: 16 / 9,
                        autoPlayInterval: const Duration(seconds: 3),
                        viewportFraction: 0.9,
                      ),
                      items:
                          diseaseImages.map((url) {
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.network(
                                url,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                loadingBuilder: (context, child, progress) {
                                  if (progress == null) return child;
                                  return Center(
                                    child: CircularProgressIndicator(),
                                  );
                                },
                                errorBuilder:
                                    (context, error, stackTrace) => Container(
                                      color: Colors.grey.shade200,
                                      child: const Icon(
                                        Icons.broken_image,
                                        size: 50,
                                        color: Colors.grey,
                                      ),
                                    ),
                              ),
                            );
                          }).toList(),
                    ),

                    // === IMAGE AT THE TOP ===
                    // SizedBox(
                    //   height: 160,
                    //   child: ListView(
                    //     scrollDirection: Axis.horizontal,
                    //     children: [
                    //       Padding(
                    //         padding: const EdgeInsets.only(right: 8),
                    //         child: ClipRRect(
                    //           borderRadius: BorderRadius.circular(12),
                    //           child: Image.network(
                    //             "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ2AjG2S8HIYT7HTndKPRfuMKOfEZd1BVRpTQ&s",
                    //             width: 220,
                    //             fit: BoxFit.cover,
                    //           ),
                    //         ),
                    //       ),
                    //       Padding(
                    //         padding: const EdgeInsets.only(right: 8),
                    //         child: ClipRRect(
                    //           borderRadius: BorderRadius.circular(12),
                    //           child: Image.network(
                    //             "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSZL0z428h-26mGvazVBn4pwfqLAh-MfhSdsg&s",
                    //             width: 220,
                    //             fit: BoxFit.cover,
                    //           ),
                    //         ),
                    //       ),
                    //       Padding(
                    //         padding: const EdgeInsets.only(right: 8),
                    //         child: ClipRRect(
                    //           borderRadius: BorderRadius.circular(12),
                    //           child: Image.network(
                    //             "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQNs2r-uItOY7Zm-r6xNUlMLDKkp9xsSr4mPlFpo_gUaHHUnAxy_o-orfiKztre8PLjrzo&usqp=CAU",
                    //             width: 220,
                    //             fit: BoxFit.cover,
                    //           ),
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () async {
                        if (diseaseInfo!.symptoms.toString().isEmpty) {
                          AppConstants.showSnackBar(
                            context,
                            "Please wait for symptoms of the disease detected",
                            Colors.red,
                          );
                        } else if (diseaseInfo!.remedy.toString().isEmpty) {
                          AppConstants.showSnackBar(
                            context,
                            "Please wait for remedy of the disease detected",
                            Colors.red,
                          );
                        } else if (diseaseInfo!.soil_health
                            .toString()
                            .isEmpty) {
                          AppConstants.showSnackBar(
                            context,
                            "Please wait for soil health of the disease detected",
                            Colors.red,
                          );
                        } else if (pickedImage1Base64 == null ||
                            pickedImage1Base64!.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Please take a photo before submitting',
                              ),
                            ),
                          );
                          return;
                        } else {
                          print(diseaseInfo!.symptoms);
                          setState(() {
                            isDataUploading = true;
                          });
                          try {
                            // String disease = '${_predictionResult!.split('\n')[1].replaceFirst("Disease: ", "")}\n';
                            String disease = '';
                            if (_predictionResult != null &&
                                _predictionResult!.split('\n').length > 1) {
                              disease =
                                  '${_predictionResult!.split('\n')[1].replaceFirst("Disease: ", "")}\n';
                            }
                            await FormService.insertDetectedRecord(
                              context,
                              _predictionResult!
                                  .split('\n')[0]
                                  .replaceFirst("Crop: ", ""),
                              disease.toString(),
                              _latitude.toString(),
                              _longitude.toString(),
                              DateTime.now().toString(),
                              // diseaseInfo!.symptoms.toString(),
                              // diseaseInfo!.remedy.toString(),
                              // diseaseInfo!.soil_health.toString(),
                              pickedImage1Base64!,
                            );
                            print("Tell disease name: $disease");
                            print("Prediction result:  $_predictionResult");
                          } catch (error) {
                            print("Error: $error");
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $error')),
                            );
                          } finally {
                            setState(() {
                              isDataUploading = false;
                            });
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black54,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 60,
                          vertical: 12,
                        ),
                      ),
                      child:
                          isDataUploading
                              ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                              : Text(
                                "Submit",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                ),
                              ),
                    ),
                    const SizedBox(height: 16),
                    // === Disease Info Card ===
                    Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.eco,
                                  color: Colors.green.shade700,
                                  size: 24,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "Crop:  ${_predictionResult!.split('\n')[0].replaceFirst("Crop: ", "")}\n",
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Icon(
                                  Icons.bug_report,
                                  color: Colors.red.shade700,
                                  size: 24,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "Disease:  ${_predictionResult!.split('\n')[1].replaceFirst("Disease: ", "")}\n",
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.red.shade700,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  Icons.biotech,
                                  color: Colors.green.shade600,
                                  size: 22,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "Caused by: $scientificName",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Confidence Bar
                            const Text(
                              "Confidence Score",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            // ✅ Tween animation inside Column
                            TweenAnimationBuilder<double>(
                              tween: Tween<double>(
                                begin: 0,
                                end: confidence / 100,
                              ),
                              duration: const Duration(seconds: 2),
                              builder: (context, value, child) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: LinearProgressIndicator(
                                        value: value,
                                        minHeight: 12,
                                        backgroundColor: Colors.grey.shade300,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              value < 0.5
                                                  ? Colors.red
                                                  : value < 0.8
                                                  ? Colors.orange
                                                  : Colors.green,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      "${(value * 100).toStringAsFixed(0)}%",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color:
                                            value < 0.5
                                                ? Colors.red.shade800
                                                : value < 0.8
                                                ? Colors.orange.shade800
                                                : Colors.green.shade800,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            // TweenAnimationBuilder<double>(
                            //   tween: Tween<double>(begin: 0, end: confidence / 100),
                            //   duration: const Duration(seconds: 2),
                            //   builder: (context, value, child) {
                            //     return Column(
                            //       crossAxisAlignment: CrossAxisAlignment.start,
                            //       children: [
                            //         ClipRRect(
                            //           borderRadius: BorderRadius.circular(8),
                            //           child: LinearProgressIndicator(
                            //             value: value,
                            //             minHeight: 12,
                            //             backgroundColor: Colors.grey.shade300,
                            //             valueColor: AlwaysStoppedAnimation<Color>(
                            //               value < 0.5
                            //                   ? Colors.red
                            //                   : value < 0.8
                            //                   ? Colors.orange
                            //                   : Colors.green,
                            //             ),
                            //           ),
                            //         ),
                            //         const SizedBox(height: 6),
                            //         Text(
                            //           "${(value * 100).toStringAsFixed(0)}%",
                            //           style: TextStyle(
                            //             fontWeight: FontWeight.bold,
                            //             color: Colors.green.shade800,
                            //           ),
                            //         ),
                            //       ],
                            //     );
                            //   },
                            // ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // About Disease
                    Card(
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ExpansionTile(
                        leading: Icon(
                          Icons.info_outline,
                          color: Colors.green.shade700,
                          size: 26,
                        ),
                        title: const Text(
                          "About the Disease",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Text(
                              aboutDisease,
                              style: const TextStyle(fontSize: 16, height: 1.5),
                              textAlign: TextAlign.justify,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Symptoms
                    Card(
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ExpansionTile(
                        leading: Icon(
                          Icons.local_florist,
                          color: Colors.orange.shade700,
                          size: 26,
                        ),
                        title: const Text(
                          "Symptoms",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        children:
                            symptoms
                                .map(
                                  (symptom) => ListTile(
                                    leading: const Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                    ),
                                    title: Text(
                                      symptom,
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                  ),
                                )
                                .toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoSection({
    required IconData icon,
    required String label,
    required String content,
    required Color color,
  }) {
    return Hero(
      tag: 'heroTag',
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 28, color: Colors.black54),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      content,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBlock({
    required IconData icon,
    required String title,
    required String content,
    required Color backgroundColor,
    required Color iconColor,
  }) {
    // Split the content into list items using semicolon
    List<String> points =
        content
            .split(';')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: iconColor.withOpacity(0.2),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                ...points.map(
                  (point) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("•  ", style: TextStyle(fontSize: 16)),
                        Expanded(
                          child: Text(
                            point,
                            style: GoogleFonts.abyssinicaSil(
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                              color: Colors.black87,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> submitFeedback({
    required String imageId,
    required bool isCorrect,
    String? correctLabel, // optional field
    String? correctDisease, // optional field
  }) async {
    final uri = Uri.parse(
      '${AppConstants.em_baseURL}feedback',
    ); // Replace with actual API

    final body = {'imageId': imageId, 'isCorrect': isCorrect};

    if (!isCorrect && correctLabel != null) {
      body['correctLabel'] = correctLabel; // Optional correction
    }

    try {
      final response = await http.post(
        uri,
        body: jsonEncode(body),
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("✅ Feedback submitted successfully."),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        throw Exception('Failed to submit feedback');
      }
    } catch (e) {
      print("Feedback error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Failed to submit feedback. Please try again."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
