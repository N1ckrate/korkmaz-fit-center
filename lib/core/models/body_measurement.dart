class BodyMeasurement {
  const BodyMeasurement({
    required this.id,
    required this.date,
    required this.weightKg,
    this.chestCm,
    this.waistCm,
    this.armsCm,
    this.thighsCm,
    this.bodyFatPercent,
    this.notes = '',
  });

  final String id;
  final DateTime date;
  final double weightKg;
  final double? chestCm;
  final double? waistCm;
  final double? armsCm;
  final double? thighsCm;
  final double? bodyFatPercent;
  final String notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'weightKg': weightKg,
        'chestCm': chestCm,
        'waistCm': waistCm,
        'armsCm': armsCm,
        'thighsCm': thighsCm,
        'bodyFatPercent': bodyFatPercent,
        'notes': notes,
      };

  factory BodyMeasurement.fromJson(Map<String, dynamic> json) =>
      BodyMeasurement(
        id: json['id'] as String,
        date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
        weightKg: (json['weightKg'] as num?)?.toDouble() ?? 78.0,
        chestCm: (json['chestCm'] as num?)?.toDouble(),
        waistCm: (json['waistCm'] as num?)?.toDouble(),
        armsCm: (json['armsCm'] as num?)?.toDouble(),
        thighsCm: (json['thighsCm'] as num?)?.toDouble(),
        bodyFatPercent: (json['bodyFatPercent'] as num?)?.toDouble(),
        notes: json['notes'] as String? ?? '',
      );
}
