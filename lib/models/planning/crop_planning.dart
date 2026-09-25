class CropPlanning {
  final int id;
  final int userId;
  final int cropId;
  final String startDate;
  final String expectedHarvestDate;
  final String? notes;
  final bool irrigationReminder;
  final bool fertilizerReminder;
  final String? cropName; // Make this nullable
  final String? createdAt; // Add this field

  CropPlanning({
    required this.id,
    required this.userId,
    required this.cropId,
    required this.startDate,
    required this.expectedHarvestDate,
    this.notes,
    required this.irrigationReminder,
    required this.fertilizerReminder,
    this.cropName, // Make this optional
    this.createdAt, // Make this optional
  });

  factory CropPlanning.fromJson(Map<String, dynamic> json) {
    return CropPlanning(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      userId: json['user_id'] is int ? json['user_id'] as int : int.tryParse(json['user_id']?.toString() ?? '0') ?? 0,
      cropId: json['crop_id'] is int ? json['crop_id'] as int : int.tryParse(json['crop_id']?.toString() ?? '0') ?? 0,
      startDate: json['start_date']?.toString() ?? '',
      expectedHarvestDate: json['expected_harvest_date']?.toString() ?? '',
      notes: json['notes']?.toString(),
      irrigationReminder: json['irrigation_reminder'] == true,
      fertilizerReminder: json['fertilizer_reminder'] == true,
      cropName: json['crop_name']?.toString() ?? 'Crop #${json['crop_id'] ?? ''}',
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'crop_id': cropId,
      'start_date': startDate,
      'expected_harvest_date': expectedHarvestDate,
      'notes': notes,
      'irrigation_reminder': irrigationReminder,
      'fertilizer_reminder': fertilizerReminder,
    };
  }
}