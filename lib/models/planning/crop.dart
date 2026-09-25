class Crop {
  final int id;
  final String name;
  final String idealSeason;
  final int durationDays;
  final String idealSowingPeriod;

  Crop({
    required this.id,
    required this.name,
    required this.idealSeason,
    required this.durationDays,
    required this.idealSowingPeriod,
  });

  factory Crop.fromJson(Map<String, dynamic> json) {
    return Crop(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? 'Crop',
      idealSeason: json['ideal_season']?.toString() ?? 'All Season',
      durationDays: json['duration_days'] is int ? json['duration_days'] as int : int.tryParse(json['duration_days']?.toString() ?? '90') ?? 90,
      idealSowingPeriod: json['ideal_sowing_period']?.toString() ?? 'Anytime',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'ideal_season': idealSeason,
      'duration_days': durationDays,
      'ideal_sowing_period': idealSowingPeriod,
    };
  }
}