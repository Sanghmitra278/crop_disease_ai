import 'package:flutter/material.dart';
import '../model/disease_info2.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class DiseaseResultPage extends StatelessWidget {
  final DiseaseInfo2 diseaseInfo2;

  const DiseaseResultPage({super.key, required this.diseaseInfo2});

  Future<DiseaseInfo2?> fetchDiseaseInfo(String diseaseName) async {
    final uri = Uri.parse(
        'http://YOUR_API_IP:PORT/getDiseaseInfo?disease_name=$diseaseName');

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);

      if (data['status'] == true && data['total_records'] > 0) {
        final firstRecord = data['data'][0];
        return DiseaseInfo2.fromJson(firstRecord);
      } else {
        return null; // No data found
      }
    } else {
      throw Exception('Failed to fetch disease info');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Disease Result"),
        centerTitle: true,
        backgroundColor: Colors.green.shade800,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Carousel Slider
          // if (diseaseInfo2.images.isNotEmpty)
          //   CarouselSlider(
          //     options: CarouselOptions(
          //       height: 200,
          //       enlargeCenterPage: true,
          //       autoPlay: true,
          //       aspectRatio: 16 / 9,
          //       autoPlayInterval: const Duration(seconds: 3),
          //       viewportFraction: 0.9,
          //     ),
          //     items: diseaseInfo2.images.map((url) {
          //       return ClipRRect(
          //         borderRadius: BorderRadius.circular(16),
          //         child: Image.network(
          //           url,
          //           fit: BoxFit.cover,
          //           width: double.infinity,
          //           errorBuilder: (context, error, stackTrace) =>
          //           const Icon(Icons.broken_image, size: 50),
          //         ),
          //       );
          //     }).toList(),
          //   ),

          const SizedBox(height: 16),

          // Disease Info Card
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Cause: ${diseaseInfo2.diseaseCause}",
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),

                    // About Disease
                    const Text("About the Disease",
                        style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(diseaseInfo2.about,
                        style: const TextStyle(fontSize: 14, height: 1.5)),
                    const SizedBox(height: 12),

                    // Symptoms
                    const Text("Symptoms",
                        style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(diseaseInfo2.symptoms,
                        style: const TextStyle(fontSize: 14, height: 1.5)),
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
