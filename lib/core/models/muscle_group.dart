enum MuscleGroup {
  chest,
  frontDelts,
  sideDelts,
  rearDelts,
  traps,
  lats,
  midBack,
  lowerBack,
  biceps,
  triceps,
  forearms,
  abs,
  obliques,
  quads,
  hamstrings,
  glutes,
  adductors,
  calves;

  String label(bool isTr) {
    switch (this) {
      case MuscleGroup.chest:
        return isTr ? 'Göğüs' : 'Chest';
      case MuscleGroup.frontDelts:
        return isTr ? 'Ön Omuz' : 'Front Delts';
      case MuscleGroup.sideDelts:
        return isTr ? 'Yan Omuz' : 'Side Delts';
      case MuscleGroup.rearDelts:
        return isTr ? 'Arka Omuz' : 'Rear Delts';
      case MuscleGroup.traps:
        return isTr ? 'Trapez' : 'Traps';
      case MuscleGroup.lats:
        return isTr ? 'Kanat (Lat)' : 'Lats';
      case MuscleGroup.midBack:
        return isTr ? 'Orta Sırt' : 'Mid Back';
      case MuscleGroup.lowerBack:
        return isTr ? 'Bel (Alt Sırt)' : 'Lower Back';
      case MuscleGroup.biceps:
        return isTr ? 'Biceps (Ön Kol)' : 'Biceps';
      case MuscleGroup.triceps:
        return isTr ? 'Triceps (Arka Kol)' : 'Triceps';
      case MuscleGroup.forearms:
        return isTr ? 'Önkol / Bilek' : 'Forearms';
      case MuscleGroup.abs:
        return isTr ? 'Karın (Abs)' : 'Abs';
      case MuscleGroup.obliques:
        return isTr ? 'Yan Karın' : 'Obliques';
      case MuscleGroup.quads:
        return isTr ? 'Ön Bacak (Quads)' : 'Quadriceps';
      case MuscleGroup.hamstrings:
        return isTr ? 'Arka Bacak' : 'Hamstrings';
      case MuscleGroup.glutes:
        return isTr ? 'Kalça (Glutes)' : 'Glutes';
      case MuscleGroup.adductors:
        return isTr ? 'İç Bacak' : 'Adductors';
      case MuscleGroup.calves:
        return isTr ? 'Kalf (Baldır)' : 'Calves';
    }
  }

  /// Whether this muscle group is primarily visible on the front anatomy map.
  bool get isFrontView {
    switch (this) {
      case MuscleGroup.chest:
      case MuscleGroup.frontDelts:
      case MuscleGroup.sideDelts:
      case MuscleGroup.traps:
      case MuscleGroup.biceps:
      case MuscleGroup.forearms:
      case MuscleGroup.abs:
      case MuscleGroup.obliques:
      case MuscleGroup.quads:
      case MuscleGroup.adductors:
      case MuscleGroup.calves:
        return true;
      default:
        return false;
    }
  }

  /// Whether this muscle group is primarily visible on the back anatomy map.
  bool get isBackView {
    switch (this) {
      case MuscleGroup.traps:
      case MuscleGroup.rearDelts:
      case MuscleGroup.sideDelts:
      case MuscleGroup.lats:
      case MuscleGroup.midBack:
      case MuscleGroup.lowerBack:
      case MuscleGroup.triceps:
      case MuscleGroup.forearms:
      case MuscleGroup.glutes:
      case MuscleGroup.hamstrings:
      case MuscleGroup.calves:
        return true;
      default:
        return false;
    }
  }

  /// Typical full recovery window in hours for the Muscle Recovery Heatmap.
  int get fullRecoveryHours {
    switch (this) {
      case MuscleGroup.quads:
      case MuscleGroup.hamstrings:
      case MuscleGroup.glutes:
      case MuscleGroup.lats:
      case MuscleGroup.lowerBack:
      case MuscleGroup.chest:
      case MuscleGroup.midBack:
        return 72;
      case MuscleGroup.frontDelts:
      case MuscleGroup.sideDelts:
      case MuscleGroup.rearDelts:
      case MuscleGroup.traps:
      case MuscleGroup.triceps:
      case MuscleGroup.biceps:
      case MuscleGroup.adductors:
        return 48;
      case MuscleGroup.abs:
      case MuscleGroup.obliques:
      case MuscleGroup.forearms:
      case MuscleGroup.calves:
        return 36;
    }
  }

  static MuscleGroup fromName(String raw) {
    return MuscleGroup.values.firstWhere(
      (m) => m.name == raw,
      orElse: () => MuscleGroup.chest,
    );
  }
}
