class AppSettings {
  const AppSettings({
    this.languageCode = 'tr',
    this.defaultRestSeconds = 90,
    this.barbellWeightKg = 20.0,
    this.hapticsEnabled = true,
    this.soundEnabled = true,
    this.waterGoalMl = 3000,
  });

  final String languageCode;
  final int defaultRestSeconds;
  final double barbellWeightKg;
  final bool hapticsEnabled;
  final bool soundEnabled;
  final int waterGoalMl;

  bool get isTurkish => languageCode == 'tr';

  AppSettings copyWith({
    String? languageCode,
    int? defaultRestSeconds,
    double? barbellWeightKg,
    bool? hapticsEnabled,
    bool? soundEnabled,
    int? waterGoalMl,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      defaultRestSeconds: defaultRestSeconds ?? this.defaultRestSeconds,
      barbellWeightKg: barbellWeightKg ?? this.barbellWeightKg,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      waterGoalMl: waterGoalMl ?? this.waterGoalMl,
    );
  }

  Map<String, dynamic> toJson() => {
        'languageCode': languageCode,
        'defaultRestSeconds': defaultRestSeconds,
        'barbellWeightKg': barbellWeightKg,
        'hapticsEnabled': hapticsEnabled,
        'soundEnabled': soundEnabled,
        'waterGoalMl': waterGoalMl,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        languageCode: json['languageCode'] as String? ?? 'tr',
        defaultRestSeconds: (json['defaultRestSeconds'] as num?)?.toInt() ?? 90,
        barbellWeightKg:
            (json['barbellWeightKg'] as num?)?.toDouble() ?? 20.0,
        hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
        soundEnabled: json['soundEnabled'] as bool? ?? true,
        waterGoalMl: (json['waterGoalMl'] as num?)?.toInt() ?? 3000,
      );
}
