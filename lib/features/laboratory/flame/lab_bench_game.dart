// lib/features/laboratory/flame/lab_bench_game.dart
// Reusable Flame base game for Academia Laboratory interactive environments.
// Provides responsive canvas sizing, subtle laboratory grid, dark/light theme
// adaptation, throttled telemetry emission to Flutter widgets, and clean pause/
// resume for smooth 60fps performance on ordinary Android phones.

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../models/lab_models.dart';

typedef TelemetryCallback = void Function(LabTelemetry telemetry);
typedef ParameterSyncCallback = void Function(String key, double value);
typedef AutoTrialCallback = void Function(Map<String, double> measurement, String note);

abstract class LabBenchGame extends FlameGame {
  final String experimentId;
  bool isDarkMode;
  final TelemetryCallback? onTelemetry;
  final ParameterSyncCallback? onParameterChangedByBench;
  final AutoTrialCallback? onAutoTrialCaptured;

  double _telemetryAccum = 0;

  LabBenchGame({
    required this.experimentId,
    required this.isDarkMode,
    this.onTelemetry,
    this.onParameterChangedByBench,
    this.onAutoTrialCaptured,
  });

  @override
  Color backgroundColor() =>
      isDarkMode ? const Color(0xFF0B141A) : const Color(0xFFF6F8FC);

  /// Updates a named parameter from Flutter sliders/controls.
  void setParameter(String key, double value);

  /// Toggles primary simulation action (e.g. Start/Stop Stopwatch, Launch,
  /// Dispense Drops, Run Sort, Step Cycle).
  void triggerPrimaryAction();

  /// Label for the primary action button in the Flutter control bar.
  String get primaryActionLabel;

  /// Optional secondary toggle (e.g. Force Vectors on Pendulum, Power switch).
  String? get secondaryActionLabel => null;
  void triggerSecondaryAction() {}

  /// Resets the current apparatus/simulation cleanly.
  void resetSimulation();

  /// Captures the current experiment readings for the Flutter measurement table.
  Map<String, double> captureMeasurement();

  /// Builds current live telemetry for the Flutter HUD strip.
  LabTelemetry buildTelemetry();

  void emitTelemetryNow() {
    onTelemetry?.call(buildTelemetry());
  }

  @override
  void update(double dt) {
    final safeDt = dt.clamp(0.0, 0.05);
    super.update(safeDt);
    _telemetryAccum += safeDt;
    // Throttle telemetry updates to ~15 Hz so Flutter HUD stays silky-smooth
    // without rebuilding widget trees at 60fps on budget Android devices.
    if (_telemetryAccum >= 0.066) {
      _telemetryAccum = 0;
      emitTelemetryNow();
    }
  }

  @override
  void render(Canvas canvas) {
    _renderBenchBackdrop(canvas);
    super.render(canvas);
  }

  void _renderBenchBackdrop(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    if (w <= 0 || h <= 0) return;

    // Subtle precision engineering graph paper grid
    final gridPaint = Paint()
      ..color = isDarkMode
          ? const Color(0xFF222E35).withValues(alpha: 0.65)
          : const Color(0xFFCBD5E1).withValues(alpha: 0.45)
      ..strokeWidth = 0.7;
    const step = 24.0;
    for (double x = 0; x < w; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), gridPaint);
    }
    for (double y = 0; y < h; y += step) {
      canvas.drawLine(Offset(0, y), Offset(w, y), gridPaint);
    }

    // Lab bench wooden/slate tabletop along the bottom edge
    final benchTop = h - 22;
    final benchPaint = Paint()
      ..color = isDarkMode
          ? const Color(0xFF111B21)
          : const Color(0xFFE2E8F0);
    canvas.drawRect(Rect.fromLTWH(0, benchTop, w, 22), benchPaint);

    final edgePaint = Paint()
      ..color = isDarkMode
          ? const Color(0xFF2A3942)
          : const Color(0xFF94A3B8)
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(0, benchTop), Offset(w, benchTop), edgePaint);
  }

  /// Helper to draw crisp text on any Flame canvas without external font files.
  void drawCanvasLabel(
    Canvas canvas,
    String text,
    Offset offset, {
    double fontSize = 11,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
    TextAlign align = TextAlign.left,
    bool centered = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color ??
              (isDarkMode
                  ? const Color(0xFFE9EDEF)
                  : const Color(0xFF0F172A)),
        ),
      ),
      textAlign: align,
      textDirection: TextDirection.ltr,
    )..layout();
    final drawOffset = centered
        ? Offset(offset.dx - tp.width / 2, offset.dy - tp.height / 2)
        : offset;
    tp.paint(canvas, drawOffset);
  }
}
