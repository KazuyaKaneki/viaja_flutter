class ContributorApplication {
  final int id;
  final String name;
  final String birthDate;
  final String location;
  final double latitude;
  final double longitude;
  final String status;
  final String? reviewNotes;

  const ContributorApplication({
    required this.id,
    required this.name,
    required this.birthDate,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.status,
    this.reviewNotes,
  });

  factory ContributorApplication.fromJson(Map<String, dynamic> json) {
    double readCoordinate(String key) {
      final value = json[key];
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? 0;
    }

    return ContributorApplication(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? '',
      birthDate: json['birth_date']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      latitude: readCoordinate('latitude'),
      longitude: readCoordinate('longitude'),
      status: json['status']?.toString() ?? 'pending',
      reviewNotes: json['review_notes']?.toString(),
    );
  }
}
