class SupplementItem {
  const SupplementItem({
    required this.id,
    required this.nameTr,
    required this.nameEn,
    required this.dosage,
  });

  final String id;
  final String nameTr;
  final String nameEn;
  final String dosage;

  String name(bool isTr) => isTr ? nameTr : nameEn;

  static const List<SupplementItem> defaults = [
    SupplementItem(
      id: 'creatine',
      nameTr: 'Kreatin Monohidrat',
      nameEn: 'Creatine Monohydrate',
      dosage: '5 g',
    ),
    SupplementItem(
      id: 'whey',
      nameTr: 'Protein Shake (Whey)',
      nameEn: 'Protein Shake (Whey)',
      dosage: '1 ölçek',
    ),
    SupplementItem(
      id: 'multivitamin',
      nameTr: 'Multivitamin',
      nameEn: 'Multivitamin',
      dosage: '1 tab',
    ),
    SupplementItem(
      id: 'omega3',
      nameTr: 'Omega-3 Balık Yağı',
      nameEn: 'Omega-3 Fish Oil',
      dosage: '2000 mg',
    ),
    SupplementItem(
      id: 'd3',
      nameTr: 'D3 + K2 Vitamini',
      nameEn: 'Vitamin D3 + K2',
      dosage: '2000 IU',
    ),
  ];

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameTr': nameTr,
        'nameEn': nameEn,
        'dosage': dosage,
      };

  factory SupplementItem.fromJson(Map<String, dynamic> json) => SupplementItem(
        id: json['id'] as String,
        nameTr: json['nameTr'] as String? ?? 'Takviye',
        nameEn: json['nameEn'] as String? ?? 'Supplement',
        dosage: json['dosage'] as String? ?? '',
      );
}

class DailyHabitLog {
  const DailyHabitLog({
    required this.dateKey,
    this.waterMl = 0,
    this.waterGoalMl = 3000,
    this.takenSupplements = const {},
  });

  final String dateKey;
  final int waterMl;
  final int waterGoalMl;
  final Map<String, bool> takenSupplements;

  double get waterProgress =>
      waterGoalMl <= 0 ? 0 : (waterMl / waterGoalMl).clamp(0.0, 1.0);

  DailyHabitLog copyWith({
    String? dateKey,
    int? waterMl,
    int? waterGoalMl,
    Map<String, bool>? takenSupplements,
  }) {
    return DailyHabitLog(
      dateKey: dateKey ?? this.dateKey,
      waterMl: waterMl ?? this.waterMl,
      waterGoalMl: waterGoalMl ?? this.waterGoalMl,
      takenSupplements: takenSupplements ?? this.takenSupplements,
    );
  }

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'waterMl': waterMl,
        'waterGoalMl': waterGoalMl,
        'takenSupplements': takenSupplements,
      };

  factory DailyHabitLog.fromJson(Map<String, dynamic> json) {
    final rawMap = json['takenSupplements'] as Map? ?? const {};
    return DailyHabitLog(
      dateKey: json['dateKey'] as String? ?? '',
      waterMl: (json['waterMl'] as num?)?.toInt() ?? 0,
      waterGoalMl: (json['waterGoalMl'] as num?)?.toInt() ?? 3000,
      takenSupplements: rawMap.map(
        (key, value) => MapEntry(key.toString(), value == true),
      ),
    );
  }
}
