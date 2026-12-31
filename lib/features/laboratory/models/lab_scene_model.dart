// lib/features/laboratory/models/lab_scene_model.dart
// Scene-graph data structures for Academia's Tinkercad-inspired Open Laboratory,
// adopting the clean Scene -> Node -> Transform -> Camera hierarchy inspired by
// flutter_scene while remaining lightweight, 2D-first, and 100% offline.

import 'dart:convert';
import 'lab_models.dart';

/// Spatial transform of a laboratory apparatus node on the drafting plane.
class LabTransform2D {
  final double x;
  final double y;
  final double rotationDeg;
  final double scale;

  const LabTransform2D({
    required this.x,
    required this.y,
    this.rotationDeg = 0,
    this.scale = 1.0,
  });

  LabTransform2D copyWith({
    double? x,
    double? y,
    double? rotationDeg,
    double? scale,
  }) {
    return LabTransform2D(
      x: x ?? this.x,
      y: y ?? this.y,
      rotationDeg: rotationDeg ?? this.rotationDeg,
      scale: scale ?? this.scale,
    );
  }

  Map<String, dynamic> toJson() => {
        'x': x,
        'y': y,
        'rotationDeg': rotationDeg,
        'scale': scale,
      };

  factory LabTransform2D.fromJson(Map<String, dynamic> json) {
    return LabTransform2D(
      x: (json['x'] as num?)?.toDouble() ?? 160,
      y: (json['y'] as num?)?.toDouble() ?? 160,
      rotationDeg: (json['rotationDeg'] as num?)?.toDouble() ?? 0,
      scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
    );
  }
}

/// One manipulable piece of apparatus placed inside an Open Laboratory scene.
class LabSceneNode {
  final String id;
  final String equipmentId;
  final String label;
  final LabTransform2D transform;
  final Map<String, double> properties;
  final int zOrder;

  const LabSceneNode({
    required this.id,
    required this.equipmentId,
    required this.label,
    required this.transform,
    this.properties = const {},
    this.zOrder = 0,
  });

  LabSceneNode copyWith({
    String? label,
    LabTransform2D? transform,
    Map<String, double>? properties,
    int? zOrder,
  }) {
    return LabSceneNode(
      id: id,
      equipmentId: equipmentId,
      label: label ?? this.label,
      transform: transform ?? this.transform,
      properties: properties ?? this.properties,
      zOrder: zOrder ?? this.zOrder,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'equipmentId': equipmentId,
        'label': label,
        'transform': transform.toJson(),
        'properties': properties,
        'zOrder': zOrder,
      };

  factory LabSceneNode.fromJson(Map<String, dynamic> json) {
    final rawProps = json['properties'] as Map? ?? const {};
    return LabSceneNode(
      id: json['id']?.toString() ?? '',
      equipmentId: json['equipmentId']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      transform: LabTransform2D.fromJson(
        Map<String, dynamic>.from(json['transform'] as Map? ?? const {}),
      ),
      properties: {
        for (final e in rawProps.entries)
          e.key.toString(): (e.value as num).toDouble(),
      },
      zOrder: (json['zOrder'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Logical link between two apparatus nodes (wire, tubing, mechanical link,
/// optical axis, or digital signal wire).
class LabSceneConnection {
  final String id;
  final String fromNodeId;
  final String toNodeId;
  final String kind;

  const LabSceneConnection({
    required this.id,
    required this.fromNodeId,
    required this.toNodeId,
    this.kind = 'link',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'fromNodeId': fromNodeId,
        'toNodeId': toNodeId,
        'kind': kind,
      };

  factory LabSceneConnection.fromJson(Map<String, dynamic> json) {
    return LabSceneConnection(
      id: json['id']?.toString() ?? '',
      fromNodeId: json['fromNodeId']?.toString() ?? '',
      toNodeId: json['toNodeId']?.toString() ?? '',
      kind: json['kind']?.toString() ?? 'link',
    );
  }
}

/// Viewport camera state for the interactive Open Laboratory drafting bench.
class LabSceneCamera {
  final double panX;
  final double panY;
  final double zoom;
  final bool gridSnap;
  final double gridSize;

  const LabSceneCamera({
    this.panX = 0,
    this.panY = 0,
    this.zoom = 1.0,
    this.gridSnap = true,
    this.gridSize = 20.0,
  });

  LabSceneCamera copyWith({
    double? panX,
    double? panY,
    double? zoom,
    bool? gridSnap,
    double? gridSize,
  }) {
    return LabSceneCamera(
      panX: panX ?? this.panX,
      panY: panY ?? this.panY,
      zoom: (zoom ?? this.zoom).clamp(0.55, 2.2),
      gridSnap: gridSnap ?? this.gridSnap,
      gridSize: gridSize ?? this.gridSize,
    );
  }

  double snap(double value) {
    if (!gridSnap || gridSize <= 0) return value;
    return (value / gridSize).round() * gridSize;
  }
}

/// One student-recorded observation or measurement inside an Open Laboratory.
class LabObservationEntry {
  final String id;
  final String label;
  final String value;
  final String unit;
  final String note;
  final DateTime recordedAt;

  const LabObservationEntry({
    required this.id,
    required this.label,
    required this.value,
    this.unit = '',
    this.note = '',
    required this.recordedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'value': value,
        'unit': unit,
        'note': note,
        'recordedAt': recordedAt.toIso8601String(),
      };

  factory LabObservationEntry.fromJson(Map<String, dynamic> json) {
    return LabObservationEntry(
      id: json['id']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
      unit: json['unit']?.toString() ?? '',
      note: json['note']?.toString() ?? '',
      recordedAt:
          DateTime.tryParse(json['recordedAt']?.toString() ?? '') ??
              DateTime.now(),
    );
  }
}

/// Locally persisted custom experiment constructed in the Open Laboratory.
class SavedOpenLabExperiment {
  final String id;
  final LabDiscipline discipline;
  final String name;
  final String description;
  final List<LabSceneNode> nodes;
  final List<LabSceneConnection> connections;
  final List<LabObservationEntry> observations;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SavedOpenLabExperiment({
    required this.id,
    required this.discipline,
    required this.name,
    required this.description,
    required this.nodes,
    required this.connections,
    required this.observations,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
  });

  SavedOpenLabExperiment copyWith({
    String? name,
    String? description,
    List<LabSceneNode>? nodes,
    List<LabSceneConnection>? connections,
    List<LabObservationEntry>? observations,
    String? notes,
    DateTime? updatedAt,
  }) {
    return SavedOpenLabExperiment(
      id: id,
      discipline: discipline,
      name: name ?? this.name,
      description: description ?? this.description,
      nodes: nodes ?? this.nodes,
      connections: connections ?? this.connections,
      observations: observations ?? this.observations,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'discipline': discipline.id,
        'name': name,
        'description': description,
        'nodes': nodes.map((n) => n.toJson()).toList(),
        'connections': connections.map((c) => c.toJson()).toList(),
        'observations': observations.map((o) => o.toJson()).toList(),
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory SavedOpenLabExperiment.fromJson(Map<String, dynamic> json) {
    final discId = json['discipline']?.toString() ?? 'physics';
    final disc = LabDiscipline.values.firstWhere(
      (d) => d.id == discId,
      orElse: () => LabDiscipline.physics,
    );
    return SavedOpenLabExperiment(
      id: json['id']?.toString() ?? '',
      discipline: disc,
      name: json['name']?.toString() ?? 'Untitled Experiment',
      description: json['description']?.toString() ?? '',
      nodes: (json['nodes'] as List? ?? const [])
          .whereType<Map>()
          .map((m) => LabSceneNode.fromJson(Map<String, dynamic>.from(m)))
          .toList(),
      connections: (json['connections'] as List? ?? const [])
          .whereType<Map>()
          .map((m) => LabSceneConnection.fromJson(Map<String, dynamic>.from(m)))
          .toList(),
      observations: (json['observations'] as List? ?? const [])
          .whereType<Map>()
          .map(
              (m) => LabObservationEntry.fromJson(Map<String, dynamic>.from(m)))
          .toList(),
      notes: json['notes']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  static String encodeList(List<SavedOpenLabExperiment> list) =>
      jsonEncode(list.map((e) => e.toJson()).toList());

  static List<SavedOpenLabExperiment> decodeList(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((m) =>
              SavedOpenLabExperiment.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    } catch (_) {
      return const [];
    }
  }
}
