import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class ImageDescriptionScreen extends StatefulWidget {
  const ImageDescriptionScreen({super.key});

  @override
  State<ImageDescriptionScreen> createState() => _ImageDescriptionScreenState();
}

class _ImageDescriptionScreenState extends State<ImageDescriptionScreen> {
  final String apiKey = "AIzaSyCzBnHiP6UU-lII-xmLdvl_NX_aqWYJ_G8"; // Replace with your actual API key

  File? _selectedImage;
  String? _responseText;
  bool _loading = false;

  final picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _responseText = null;
      });
      _sendToGemini(File(pickedFile.path));
    }
  }

  Future<void> _sendToGemini(File imageFile) async {
    try {
      setState(() => _loading = true);

      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: apiKey,
      );

      final imageBytes = await imageFile.readAsBytes();
      final part = DataPart('image/jpeg', imageBytes);

      final response = await model.generateContent([
        Content.multi([
          TextPart("Describe the image. What is in it?"),
          part,
        ])
      ]);

      setState(() {
        _responseText = response.text ?? "No description received.";
      });
    } catch (e) {
      setState(() {
        _responseText = "Error: $e";
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Image Info via Gemini")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.photo_library),
              label: const Text("Pick Image from Gallery"),
            ),
            const SizedBox(height: 20),
            if (_selectedImage != null)
              Image.file(_selectedImage!, height: 200),
            const SizedBox(height: 20),
            if (_loading)
              const CircularProgressIndicator()
            else if (_responseText != null)
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    _responseText!,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
