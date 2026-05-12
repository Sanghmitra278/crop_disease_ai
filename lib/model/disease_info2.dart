class DiseaseInfo2 {
  final String diseaseCause;
  final String about;
  final String symptoms;

  DiseaseInfo2({
    required this.diseaseCause,
    required this.about,
    required this.symptoms,
  });

  factory DiseaseInfo2.fromJson(Map<String, dynamic> json) {
    return DiseaseInfo2(
      diseaseCause: json['disease_cause'] ?? '',
      about: json['about'] ?? '',
      symptoms: json['symptoms'] ?? '',
    );
  }
}
