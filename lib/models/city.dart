class City {
  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final String? admin1;
  final String? country;

  const City({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.admin1,
    this.country,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      admin1: json['admin1'] as String?,
      country: json['country'] as String?,
    );
  }

  String get subtitle => [admin1, country]
      .whereType<String>()
      .where((s) => s.isNotEmpty)
      .join(', ');
}
