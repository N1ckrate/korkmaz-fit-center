import 'package:material_ui/material_ui.dart';

enum EquipmentType {
  machine,
  cable,
  barbell,
  dumbbell,
  smithMachine,
  bodyweight,
  ezBar,
  kettlebell;

  String label(bool isTr) {
    switch (this) {
      case EquipmentType.machine:
        return isTr ? 'Makine' : 'Machine';
      case EquipmentType.cable:
        return isTr ? 'Kablo' : 'Cable';
      case EquipmentType.barbell:
        return isTr ? 'Barbell' : 'Barbell';
      case EquipmentType.dumbbell:
        return isTr ? 'Dambıl' : 'Dumbbell';
      case EquipmentType.smithMachine:
        return 'Smith Machine';
      case EquipmentType.bodyweight:
        return isTr ? 'Vücut Ağırlığı' : 'Bodyweight';
      case EquipmentType.ezBar:
        return 'EZ Bar';
      case EquipmentType.kettlebell:
        return 'Kettlebell';
    }
  }

  IconData get icon {
    switch (this) {
      case EquipmentType.machine:
        return Icons.precision_manufacturing_rounded;
      case EquipmentType.cable:
        return Icons.cable_rounded;
      case EquipmentType.barbell:
        return Icons.fitness_center_rounded;
      case EquipmentType.dumbbell:
        return Icons.sports_gymnastics_rounded;
      case EquipmentType.smithMachine:
        return Icons.view_column_rounded;
      case EquipmentType.bodyweight:
        return Icons.accessibility_new_rounded;
      case EquipmentType.ezBar:
        return Icons.linear_scale_rounded;
      case EquipmentType.kettlebell:
        return Icons.sports_handball_rounded;
    }
  }

  static EquipmentType fromName(String raw) {
    return EquipmentType.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => EquipmentType.barbell,
    );
  }
}
