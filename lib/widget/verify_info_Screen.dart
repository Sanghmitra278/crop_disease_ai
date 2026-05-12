import 'package:flutter/material.dart';

class VerifyInfoPage extends StatelessWidget {
  final String cropName;
  final String diseaseName;
  final String aboutInfo;
  final String symptoms;
  final String remedies;
  final String soilHealth;

  const VerifyInfoPage({
    super.key,
    required this.cropName,
    required this.diseaseName,
    required this.aboutInfo,
    required this.symptoms,
    required this.remedies,
    required this.soilHealth,
  });

  AppBar buildRoundedAppBar() {
    return AppBar(
      title: Text("Verify Crop Information",style: TextStyle(
        color: Colors.white
      ),),
      backgroundColor: Colors.green.shade600,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          // topLeft: Radius.circular(20),
          // topRight: Radius.circular(20),
          bottomLeft: Radius.circular(50),
          bottomRight: Radius.circular(0),
        ),
      ),
      elevation: 0, // optional for flat look
    );
  }

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.85, // 85% of the screen height
      child: Scaffold(
        appBar: buildRoundedAppBar(),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              _buildInfoTile("Crop Name", cropName),
              _buildInfoTile("Disease Name", diseaseName),
              _buildInfoTile("About Info", aboutInfo),
              _buildInfoTile("Symptoms", symptoms),
              _buildInfoTile("Remedies", remedies),
              _buildInfoTile("Soil Health", soilHealth),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.edit),
                      label: Text("Edit"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade600,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                        Navigator.pop(context, "edit"); // Return edit action
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.check_circle),
                      label: Text("Confirm"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Data has been verified successfully"),
                            backgroundColor: Colors.green,
                            duration: Duration(seconds: 2),
                          ),
                        );

                        Future.delayed(Duration(seconds: 2), () {
                          Navigator.pop(context, "confirm"); // Return confirm after showing message
                        });
                      },

                      // onPressed: () {
                      //   Navigator.pop(context, "confirm"); // Return confirm
                      // },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile(String title, String value) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value.isNotEmpty ? value : "Not provided"),
      ),
    );
  }
}
