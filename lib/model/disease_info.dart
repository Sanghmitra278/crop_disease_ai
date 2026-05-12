class DiseaseInfo {
  final String about_info;
  final String diseaseName;
  final String symptoms;
  final String remedy;
  final String soil_health;

  DiseaseInfo({
    required this.about_info,
    required this.diseaseName,
    required this.symptoms,
    required this.remedy,
    required this.soil_health,
  });

  // You might want a factory constructor to parse from your data source
  factory DiseaseInfo.fromJson(Map<String, dynamic> json) {
    return DiseaseInfo(
      diseaseName: json['d_class'] ?? 'Unknown',
      symptoms: json['symptoms'] ?? 'N/A',
      remedy: json['remedy'] ?? 'N/A',
      soil_health: json['soil_health'] ?? 'N/A',
      about_info: json['info'] ?? 'N/A',
    );
  }
}