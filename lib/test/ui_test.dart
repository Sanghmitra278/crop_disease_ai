import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CropHealthUI extends StatelessWidget {
  const CropHealthUI({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Gradient Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 60, left: 20, right: 20, bottom: 30),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4caf50), Color(0xFF2e7d32)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("🌱 Crop Health Detection",
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      )),
                  const SizedBox(height: 8),
                  Text("Welcome Kate Winslet 👋",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.white70,
                      )),
                  const SizedBox(height: 20),

                  // Location Card (Glass effect)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(0.2)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.location_on, color: Colors.white, size: 28),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Latitude: 37.42200",
                                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 14)),
                                Text("Longitude: -122.08400",
                                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 14)),
                              ],
                            ),
                            const Spacer(),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text("23-09-2025",
                                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 14)),
                                Text("05:32 PM",
                                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 14)),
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

            const SizedBox(height: 25),

            // Upload Button
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF43a047),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                elevation: 6,
                shadowColor: Colors.greenAccent.withOpacity(0.4),
              ),
              onPressed: () {},
              icon: const Icon(Icons.camera_alt, color: Colors.white),
              label: Text("Choose / Capture Image",
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 16)),
            ),

            const SizedBox(height: 25),

            // Result Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 12,
                    spreadRadius: 2,
                    offset: const Offset(0, 6),
                  )
                ],
              ),
              child: Column(
                children: [
                  _buildResultRow("🌱 Crop", "Tomato", Colors.green),
                  const Divider(height: 25, thickness: 0.5),
                  _buildResultRow("🦠 Disease", "Bacterial Spot", Colors.red),
                  const Divider(height: 25, thickness: 0.5),
                  _buildResultRow("✅ Confidence", "71.41%", Colors.teal),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String title, String value, Color color) {
    return Row(
      children: [
        Text(title,
            style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w500)),
        const Spacer(),
        Text(value,
            style: GoogleFonts.poppins(
                fontSize: 16, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}
