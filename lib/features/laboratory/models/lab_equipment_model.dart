// lib/features/laboratory/models/lab_equipment_model.dart
// Structured offline catalogue models for scientific laboratory equipment
// across Physics, Chemistry, Biology, and Computer Science.

import 'lab_models.dart';

/// Editable parameter exposed in the Tinkercad-inspired Open Laboratory
/// inspector whenever this equipment item is placed on the bench.
class LabEquipmentParamSpec {
  final String key;
  final String label;
  final String unit;
  final double min;
  final double max;
  final double defaultValue;
  final int decimals;
  final List<String>? discreteOptions;

  const LabEquipmentParamSpec({
    required this.key,
    required this.label,
    this.unit = '',
    required this.min,
    required this.max,
    required this.defaultValue,
    this.decimals = 1,
    this.discreteOptions,
  });

  String formatValue(double value) {
    if (discreteOptions != null && discreteOptions!.isNotEmpty) {
      final idx = value.round().clamp(0, discreteOptions!.length - 1);
      return discreteOptions![idx];
    }
    final formatted = value.toStringAsFixed(decimals);
    return unit.isEmpty ? formatted : '$formatted $unit';
  }
}

/// One piece of laboratory apparatus or scientific instrument.
class LabEquipmentItem {
  final String id;
  final LabDiscipline discipline;
  final String name;
  final String category;
  final String illustrationId;
  final String purpose;
  final String howToUse;
  final String specification;
  final List<String> experimentIds;
  final List<LabEquipmentParamSpec> params;
  final bool connectable;
  final double defaultWidth;
  final double defaultHeight;

  const LabEquipmentItem({
    required this.id,
    required this.discipline,
    required this.name,
    required this.category,
    required this.illustrationId,
    required this.purpose,
    required this.howToUse,
    required this.specification,
    required this.experimentIds,
    this.params = const [],
    this.connectable = true,
    this.defaultWidth = 96,
    this.defaultHeight = 96,
  });

  Map<String, double> initialProperties() => {
        for (final p in params) p.key: p.defaultValue,
      };
}
