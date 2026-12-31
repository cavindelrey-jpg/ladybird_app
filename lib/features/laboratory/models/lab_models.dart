// lib/features/laboratory/models/lab_models.dart
// Core data models for Academia Laboratory (100% offline, framework-agnostic).

import 'dart:convert';

enum LabDiscipline {
  physics,
  chemistry,
  biology,
  computerScience,
}

extension LabDisciplineX on LabDiscipline {
  String get id => switch (this) {
        LabDiscipline.physics => 'physics',
        LabDiscipline.chemistry => 'chemistry',
        LabDiscipline.biology => 'biology',
        LabDiscipline.computerScience => 'cs',
      };

  String get label => switch (this) {
        LabDiscipline.physics => 'Physics',
        LabDiscipline.chemistry => 'Chemistry',
        LabDiscipline.biology => 'Biology',
        LabDiscipline.computerScience => 'Computer Science',
      };

  String get labelFr => switch (this) {
        LabDiscipline.physics => 'Physique',
        LabDiscipline.chemistry => 'Chimie',
        LabDiscipline.biology => 'Biologie',
        LabDiscipline.computerScience => 'Informatique',
      };

  String get shortLabel => switch (this) {
        LabDiscipline.physics => 'Physics',
        LabDiscipline.chemistry => 'Chemistry',
        LabDiscipline.biology => 'Biology',
        LabDiscipline.computerScience => 'CS & Logic',
      };
}

enum LabDifficulty {
  foundation, // Form 1–3
  oLevel, // GCE O-Level / Form 4–5
  aLevel, // GCE A-Level / Sixth Form
}

extension LabDifficultyX on LabDifficulty {
  String get label => switch (this) {
        LabDifficulty.foundation => 'Form 1–3',
        LabDifficulty.oLevel => 'GCE O-Level',
        LabDifficulty.aLevel => 'GCE A-Level',
      };
}

/// Describes one adjustable parameter exposed beneath the Flame workbench.
class LabControlSpec {
  final String key;
  final String label;
  final String unit;
  final double min;
  final double max;
  final double initial;
  final int? divisions;
  final int decimals;
  final List<String>? discreteLabels;

  const LabControlSpec({
    required this.key,
    required this.label,
    this.unit = '',
    required this.min,
    required this.max,
    required this.initial,
    this.divisions,
    this.decimals = 2,
    this.discreteLabels,
  });

  String formatValue(double value) {
    if (discreteLabels != null && discreteLabels!.isNotEmpty) {
      final idx = value.round().clamp(0, discreteLabels!.length - 1);
      return discreteLabels![idx];
    }
    final formatted = value.toStringAsFixed(decimals);
    return unit.isEmpty ? formatted : '$formatted $unit';
  }
}

/// Column specification for the experiment's measurement table.
class LabDataColumn {
  final String key;
  final String label;
  final String unit;
  final int decimals;

  const LabDataColumn({
    required this.key,
    required this.label,
    this.unit = '',
    this.decimals = 3,
  });

  String get header => unit.isEmpty ? label : '$label ($unit)';
}

/// How the experiment's data table maps onto the scientific graph and
/// linear-regression analysis.
class LabGraphSpec {
  final String title;
  final String xKey;
  final String yKey;
  final String xLabel;
  final String yLabel;
  final bool showLinearRegression;
  final String? derivedConstantName;
  final String? derivedConstantUnit;
  final double? theoreticalConstant;

  /// Optional formula converting OLS slope -> derived physical constant.
  /// E.g., for Simple Pendulum (T² vs L), slope = 4π²/g, so g = 4π²/slope.
  final String? slopeFormulaId;

  const LabGraphSpec({
    required this.title,
    required this.xKey,
    required this.yKey,
    required this.xLabel,
    required this.yLabel,
    this.showLinearRegression = true,
    this.derivedConstantName,
    this.derivedConstantUnit,
    this.theoreticalConstant,
    this.slopeFormulaId,
  });
}

class LabQuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const LabQuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

/// Complete offline specification for one experiment.
class LabExperimentSpec {
  final String id;
  final LabDiscipline discipline;
  final LabDifficulty difficulty;
  final String title;
  final String subtitle;
  final String aim;
  final String equation;
  final String theory;
  final List<String> apparatus;
  final List<String> procedure;
  final List<String> safetyAndAccuracyNotes;
  final List<LabControlSpec> controls;
  final List<LabDataColumn> columns;
  final LabGraphSpec graphSpec;
  final List<LabQuizQuestion> quiz;
  final bool isReferenceFlagship;
  final bool isSyllabusPrescribed;
  final String interactionHint;
  final int recommendedTrials;

  const LabExperimentSpec({
    required this.id,
    required this.discipline,
    required this.difficulty,
    required this.title,
    required this.subtitle,
    required this.aim,
    required this.equation,
    required this.theory,
    required this.apparatus,
    required this.procedure,
    required this.safetyAndAccuracyNotes,
    required this.controls,
    required this.columns,
    required this.graphSpec,
    required this.quiz,
    this.isReferenceFlagship = false,
    this.isSyllabusPrescribed = true,
    this.interactionHint = 'Drag apparatus directly on the bench or adjust controls below.',
    this.recommendedTrials = 5,
  });

  String get syllabusClassification => isSyllabusPrescribed
      ? '${difficulty.label} Practical'
      : 'Enrichment Activity';
}

/// Single recorded trial row in the student's measurement table.
class LabTrialRow {
  final int trialNumber;
  final Map<String, double> values;
  final String note;
  final DateTime recordedAt;

  const LabTrialRow({
    required this.trialNumber,
    required this.values,
    this.note = '',
    required this.recordedAt,
  });

  Map<String, dynamic> toJson() => {
        'trialNumber': trialNumber,
        'values': values,
        'note': note,
        'recordedAt': recordedAt.toIso8601String(),
      };

  factory LabTrialRow.fromJson(Map<String, dynamic> json) {
    final raw = (json['values'] as Map?) ?? const {};
    final parsed = <String, double>{};
    for (final entry in raw.entries) {
      final v = entry.value;
      if (v is num) parsed[entry.key.toString()] = v.toDouble();
    }
    return LabTrialRow(
      trialNumber: (json['trialNumber'] as num?)?.toInt() ?? 1,
      values: parsed,
      note: (json['note'] as String?) ?? '',
      recordedAt: DateTime.tryParse((json['recordedAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}

/// Live telemetry badge emitted by a Flame workbench scene into Flutter HUD.
class LabTelemetry {
  final List<(String label, String value)> metrics;
  final String statusText;
  final bool isRunning;

  const LabTelemetry({
    required this.metrics,
    this.statusText = '',
    this.isRunning = false,
  });
}

/// Linear regression & experimental error summary computed from trials.
class LabRegressionResult {
  final int sampleCount;
  final double slope;
  final double intercept;
  final double rSquared;
  final double? derivedConstant;
  final double? percentError;

  const LabRegressionResult({
    required this.sampleCount,
    required this.slope,
    required this.intercept,
    required this.rSquared,
    this.derivedConstant,
    this.percentError,
  });
}

/// Student's saved offline laboratory report.
class LabReportRecord {
  final String id;
  final String experimentId;
  final String experimentTitle;
  final LabDiscipline discipline;
  final String studentName;
  final String hypothesis;
  final String observations;
  final String conclusion;
  final List<LabTrialRow> trials;
  final double? slope;
  final double? rSquared;
  final double? derivedConstant;
  final double? percentError;
  final int quizScore;
  final int quizTotal;
  final DateTime savedAt;

  const LabReportRecord({
    required this.id,
    required this.experimentId,
    required this.experimentTitle,
    required this.discipline,
    required this.studentName,
    required this.hypothesis,
    required this.observations,
    required this.conclusion,
    required this.trials,
    this.slope,
    this.rSquared,
    this.derivedConstant,
    this.percentError,
    required this.quizScore,
    required this.quizTotal,
    required this.savedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'experimentId': experimentId,
        'experimentTitle': experimentTitle,
        'discipline': discipline.id,
        'studentName': studentName,
        'hypothesis': hypothesis,
        'observations': observations,
        'conclusion': conclusion,
        'trials': trials.map((t) => t.toJson()).toList(),
        'slope': slope,
        'rSquared': rSquared,
        'derivedConstant': derivedConstant,
        'percentError': percentError,
        'quizScore': quizScore,
        'quizTotal': quizTotal,
        'savedAt': savedAt.toIso8601String(),
      };

  factory LabReportRecord.fromJson(Map<String, dynamic> json) {
    final discId = (json['discipline'] as String?) ?? 'physics';
    final discipline = LabDiscipline.values.firstWhere(
      (d) => d.id == discId,
      orElse: () => LabDiscipline.physics,
    );
    final trialsRaw = (json['trials'] as List?) ?? const [];
    return LabReportRecord(
      id: (json['id'] as String?) ?? '',
      experimentId: (json['experimentId'] as String?) ?? '',
      experimentTitle: (json['experimentTitle'] as String?) ?? '',
      discipline: discipline,
      studentName: (json['studentName'] as String?) ?? 'Student',
      hypothesis: (json['hypothesis'] as String?) ?? '',
      observations: (json['observations'] as String?) ?? '',
      conclusion: (json['conclusion'] as String?) ?? '',
      trials: trialsRaw
          .whereType<Map>()
          .map((m) => LabTrialRow.fromJson(Map<String, dynamic>.from(m)))
          .toList(),
      slope: (json['slope'] as num?)?.toDouble(),
      rSquared: (json['rSquared'] as num?)?.toDouble(),
      derivedConstant: (json['derivedConstant'] as num?)?.toDouble(),
      percentError: (json['percentError'] as num?)?.toDouble(),
      quizScore: (json['quizScore'] as num?)?.toInt() ?? 0,
      quizTotal: (json['quizTotal'] as num?)?.toInt() ?? 0,
      savedAt: DateTime.tryParse((json['savedAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }

  String toFormattedPlainText(LabExperimentSpec? spec) {
    final buf = StringBuffer()
      ..writeln('ACADEMIA LABORATORY — PRACTICAL REPORT')
      ..writeln('======================================')
      ..writeln('Experiment : $experimentTitle (${discipline.label})')
      ..writeln('Student    : $studentName')
      ..writeln('Date       : ${savedAt.toLocal().toString().split('.').first}')
      ..writeln();
    if (spec != null) {
      buf
        ..writeln('AIM')
        ..writeln(spec.aim)
        ..writeln()
        ..writeln('KEY EQUATION: ${spec.equation}')
        ..writeln();
    }
    buf
      ..writeln('HYPOTHESIS')
      ..writeln(hypothesis.trim().isEmpty ? '(Not entered)' : hypothesis.trim())
      ..writeln()
      ..writeln('RECORDED MEASUREMENTS (${trials.length} trials)');
    if (spec != null) {
      buf.writeln(
        ['#', ...spec.columns.map((c) => c.header)].join(' | '),
      );
      for (final row in trials) {
        final cells = [
          '${row.trialNumber}',
          ...spec.columns.map((c) {
            final v = row.values[c.key];
            return v == null ? '-' : v.toStringAsFixed(c.decimals);
          }),
        ];
        buf.writeln(cells.join(' | '));
      }
    }
    buf.writeln();
    if (slope != null) {
      buf
        ..writeln('GRAPHICAL ANALYSIS')
        ..writeln('Slope     : ${slope!.toStringAsFixed(4)}')
        ..writeln('R² Fit    : ${rSquared?.toStringAsFixed(4) ?? '-'}');
      if (derivedConstant != null && spec?.graphSpec.derivedConstantName != null) {
        buf.writeln(
          '${spec!.graphSpec.derivedConstantName} : '
          '${derivedConstant!.toStringAsFixed(3)} ${spec.graphSpec.derivedConstantUnit ?? ''}',
        );
      }
      if (percentError != null) {
        buf.writeln('% Error   : ${percentError!.toStringAsFixed(2)}%');
      }
      buf.writeln();
    }
    buf
      ..writeln('OBSERVATIONS')
      ..writeln(
        observations.trim().isEmpty ? '(Not entered)' : observations.trim(),
      )
      ..writeln()
      ..writeln('CONCLUSION')
      ..writeln(conclusion.trim().isEmpty ? '(Not entered)' : conclusion.trim())
      ..writeln()
      ..writeln('ASSESSMENT SCORE: $quizScore / $quizTotal');
    return buf.toString();
  }

  static String encodeList(List<LabReportRecord> records) =>
      jsonEncode(records.map((r) => r.toJson()).toList());

  static List<LabReportRecord> decodeList(String raw) {
    try {
      final list = jsonDecode(raw);
      if (list is! List) return const [];
      return list
          .whereType<Map>()
          .map((m) => LabReportRecord.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    } catch (_) {
      return const [];
    }
  }
}
