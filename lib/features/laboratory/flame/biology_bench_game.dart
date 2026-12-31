// lib/features/laboratory/flame/biology_bench_game.dart
// Reusable Flame Biology Workbench hosting 5 interactive offline experiments:
// Compound Microscope, Osmosis & Plasmolysis, Photosynthesis, Enzyme Kinetics,
// and Mendelian Genetics & Punnett Lab.

import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../engines/biology_lab_engine.dart';
import '../models/lab_models.dart';
import 'lab_bench_game.dart';
import 'reusable_equipment.dart';

class BiologyBenchGame extends LabBenchGame {
  final MicroscopeSimulation microscope = MicroscopeSimulation();
  final OsmosisSimulation osmosis = OsmosisSimulation();
  final PhotosynthesisSimulation photo = PhotosynthesisSimulation();
  final EnzymeKineticsSimulation enzyme = EnzymeKineticsSimulation();
  final GeneticsSimulation genetics = GeneticsSimulation();

  LabDraggableHandle? _dragHandle;
  LabTapPad? _tapPad;
  double _animTime = 0;

  BiologyBenchGame({
    required super.experimentId,
    required super.isDarkMode,
    super.onTelemetry,
    super.onParameterChangedByBench,
    super.onAutoTrialCaptured,
  });

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    if (experimentId == 'bio_microscope') {
      _dragHandle = LabDraggableHandle(
        position: Vector2(160, 120),
        size: Vector2(180, 180),
        onMoved: (_, delta) {
          microscope.stageOffsetX =
              (microscope.stageOffsetX + delta.x / 100.0).clamp(-1.0, 1.0);
          microscope.stageOffsetY =
              (microscope.stageOffsetY + delta.y / 100.0).clamp(-1.0, 1.0);
        },
      );
      add(_dragHandle!);
    } else if (experimentId == 'bio_photosynthesis') {
      _dragHandle = LabDraggableHandle(
        position: Vector2(90, 120),
        size: Vector2(64, 80),
        onMoved: (canvasPos, _) {
          final beakerX = size.x * 0.74;
          final span = (beakerX - 36).clamp(80.0, 260.0);
          final distPx = (beakerX - canvasPos.x).clamp(24.0, span);
          final cm = (10.0 + (distPx / span) * 70.0).clamp(10.0, 80.0);
          photo.lampDistanceCm = cm.roundToDouble();
          onParameterChangedByBench?.call('distance', photo.lampDistanceCm);
          emitTelemetryNow();
        },
      );
      add(_dragHandle!);
    } else if (experimentId == 'bio_genetics') {
      _tapPad = LabTapPad(
        position: Vector2(160, 120),
        size: Vector2(200, 160),
        onTapped: triggerPrimaryAction,
      );
      add(_tapPad!);
    }
    _syncHandles();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _syncHandles();
  }

  void _syncHandles() {
    if (size.x <= 0 || size.y <= 0) return;
    if (experimentId == 'bio_microscope') {
      _dragHandle?.position = Vector2(size.x * 0.50, size.y * 0.46);
    } else if (experimentId == 'bio_photosynthesis') {
      final beakerX = size.x * 0.74;
      final span = (beakerX - 36).clamp(80.0, 260.0);
      final frac = ((photo.lampDistanceCm - 10.0) / 70.0).clamp(0.0, 1.0);
      _dragHandle?.position = Vector2(beakerX - 24 - frac * (span - 24), size.y * 0.48);
    } else if (experimentId == 'bio_genetics') {
      _tapPad?.position = Vector2(size.x * 0.50, size.y * 0.50);
    }
  }

  @override
  void setParameter(String key, double value) {
    switch (experimentId) {
      case 'bio_microscope':
        if (key == 'specimen') microscope.specimenIndex = value.round();
        if (key == 'objective') microscope.objectiveIndex = value.round();
        if (key == 'focus') microscope.focusPosition = value;
        break;
      case 'bio_osmosis':
        if (key == 'molarity') osmosis.sucroseMolarity = value;
        break;
      case 'bio_photosynthesis':
        if (key == 'distance') photo.lampDistanceCm = value;
        if (key == 'co2') photo.co2Percent = value;
        break;
      case 'bio_enzyme':
        if (key == 'tempC') enzyme.temperatureC = value;
        if (key == 'pH') enzyme.pH = value;
        break;
      case 'bio_genetics':
        if (key == 'p1') genetics.parent1Index = value.round();
        if (key == 'p2') genetics.parent2Index = value.round();
        if (key == 'sampleN') genetics.sampleSize = value.round();
        genetics.runCross();
        break;
    }
    _syncHandles();
    emitTelemetryNow();
  }

  @override
  String get primaryActionLabel => switch (experimentId) {
        'bio_microscope' => 'Auto-Focus',
        'bio_osmosis' => 'Toggle 0M / 1M',
        'bio_photosynthesis' => 'Move Lamp',
        'bio_enzyme' => 'Set Optimum 37°C',
        'bio_genetics' => 'Run Cross',
        _ => 'Run',
      };

  @override
  void triggerPrimaryAction() {
    switch (experimentId) {
      case 'bio_microscope':
        microscope.focusPosition = microscope.idealFocus;
        onParameterChangedByBench?.call('focus', microscope.focusPosition);
        break;
      case 'bio_osmosis':
        osmosis.sucroseMolarity = osmosis.sucroseMolarity < 0.5 ? 0.9 : 0.0;
        onParameterChangedByBench?.call('molarity', osmosis.sucroseMolarity);
        break;
      case 'bio_photosynthesis':
        photo.lampDistanceCm = photo.lampDistanceCm < 40 ? 60 : 15;
        onParameterChangedByBench?.call('distance', photo.lampDistanceCm);
        _syncHandles();
        break;
      case 'bio_enzyme':
        enzyme.temperatureC = 37;
        enzyme.pH = 7.0;
        onParameterChangedByBench?.call('tempC', 37);
        onParameterChangedByBench?.call('pH', 7.0);
        break;
      case 'bio_genetics':
        genetics.runCross();
        break;
    }
    emitTelemetryNow();
  }

  @override
  void resetSimulation() {
    microscope.stageOffsetX = 0;
    microscope.stageOffsetY = 0;
    osmosis.sucroseMolarity = 0.0;
    genetics.runCross(seed: 42);
    emitTelemetryNow();
  }

  @override
  Map<String, double> captureMeasurement() => switch (experimentId) {
        'bio_microscope' => microscope.captureMeasurement(),
        'bio_osmosis' => osmosis.captureMeasurement(),
        'bio_photosynthesis' => photo.captureMeasurement(),
        'bio_enzyme' => enzyme.captureMeasurement(),
        'bio_genetics' => genetics.captureMeasurement(),
        _ => const {},
      };

  @override
  LabTelemetry buildTelemetry() {
    switch (experimentId) {
      case 'bio_microscope':
        return LabTelemetry(
          metrics: [
            ('Mag', '${microscope.totalMagnification}×'),
            ('FOV', '${microscope.fieldOfViewUm.round()} µm'),
            ('Sharp', '${(100 - microscope.blurSigma * 8).clamp(0, 100).round()}%'),
          ],
          statusText:
              '${MicroscopeSimulation.specimenNames[microscope.specimenIndex]} • Drag circle to pan slide',
        );
      case 'bio_osmosis':
        return LabTelemetry(
          metrics: [
            ('Sucrose', '${osmosis.sucroseMolarity.toStringAsFixed(2)} M'),
            ('ΔMass', '${osmosis.percentMassChange >= 0 ? '+' : ''}${osmosis.percentMassChange.toStringAsFixed(1)}%'),
            ('Final', '${osmosis.finalMassG.toStringAsFixed(2)} g'),
          ],
          statusText: osmosis.cellState,
        );
      case 'bio_photosynthesis':
        return LabTelemetry(
          metrics: [
            ('Dist', '${photo.lampDistanceCm.round()} cm'),
            ('Light', photo.lightIntensity.toStringAsFixed(2)),
            ('O₂', '${photo.bubblesPerMinute.toStringAsFixed(1)}/min'),
          ],
          statusText: 'Drag bench lamp left/right to test inverse-square law I ∝ 1/d²',
          isRunning: photo.bubblesPerMinute > 1,
        );
      case 'bio_enzyme':
        return LabTelemetry(
          metrics: [
            ('Temp', '${enzyme.temperatureC.round()} °C'),
            ('pH', enzyme.pH.toStringAsFixed(1)),
            ('Rate', '${enzyme.reactionRate.toStringAsFixed(1)}%'),
            ('Clear', '${enzyme.iodineClearTimeSec.round()} s'),
          ],
          statusText: enzyme.isDenatured
              ? 'ENZYME DENATURED — active site unfolded!'
              : 'Amylase active — iodine spot plate clearing starch',
        );
      case 'bio_genetics':
        return LabTelemetry(
          metrics: [
            ('Cross', '${genetics.parent1} × ${genetics.parent2}'),
            ('Tall', '${genetics.dominantCount} (${genetics.dominantPercent.toStringAsFixed(1)}%)'),
            ('Short', '${genetics.recessiveCount}'),
            ('χ²', genetics.chiSquare.toStringAsFixed(2)),
          ],
          statusText: 'Tap Run Cross to simulate a fresh Mendelian cohort of N = ${genetics.sampleSize}',
        );
      default:
        return const LabTelemetry(metrics: []);
    }
  }

  @override
  void update(double dt) {
    final safeDt = dt.clamp(0.0, 0.05);
    _animTime += safeDt;
    super.update(safeDt);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.x <= 0 || size.y <= 0) return;
    switch (experimentId) {
      case 'bio_microscope':
        _renderMicroscope(canvas);
        break;
      case 'bio_osmosis':
        _renderOsmosis(canvas);
        break;
      case 'bio_photosynthesis':
        _renderPhotosynthesis(canvas);
        break;
      case 'bio_enzyme':
        _renderEnzyme(canvas);
        break;
      case 'bio_genetics':
        _renderGenetics(canvas);
        break;
    }
  }

  void _renderMicroscope(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final center = Offset(w * 0.50, h * 0.47);
    final radius = math.min(w, h) * 0.38;

    // Illuminated circular eyepiece aperture
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: radius)));
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFFF8FAFC));

    final blur = microscope.blurSigma;
    final cellPaint = Paint();
    if (blur > 0.4) {
      cellPaint.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
    }

    final zoom = 0.55 + microscope.objectiveIndex * 0.45;
    final panX = microscope.stageOffsetX * 36.0;
    final panY = microscope.stageOffsetY * 36.0;

    if (microscope.specimenIndex == 0) {
      // Onion epidermis: brick-like plant cell walls + stained nuclei
      final cw = 46.0 * zoom;
      final ch = 24.0 * zoom;
      for (var r = -3; r <= 3; r++) {
        for (var c = -3; c <= 3; c++) {
          final rx = center.dx + panX + c * cw + (r.isOdd ? cw * 0.5 : 0);
          final ry = center.dy + panY + r * ch;
          final rect = Rect.fromCenter(center: Offset(rx, ry), width: cw - 2, height: ch - 2);
          canvas.drawRect(
            rect,
            Paint()
              ..color = const Color(0xFFFEF3C7)
              ..maskFilter = cellPaint.maskFilter,
          );
          canvas.drawRect(
            rect,
            Paint()
              ..color = const Color(0xFFB45309)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6
              ..maskFilter = cellPaint.maskFilter,
          );
          canvas.drawCircle(
            Offset(rx + cw * 0.18, ry),
            3.6 * zoom,
            Paint()
              ..color = const Color(0xFF7C2D12)
              ..maskFilter = cellPaint.maskFilter,
          );
        }
      }
    } else if (microscope.specimenIndex == 1) {
      // Human cheek epithelial cells (methylene blue stained)
      for (var i = 0; i < 6; i++) {
        final angle = i * 1.1;
        final cx = center.dx + panX + math.cos(angle) * 34 * zoom;
        final cy = center.dy + panY + math.sin(angle) * 28 * zoom;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, cy), width: 38 * zoom, height: 28 * zoom),
          Paint()
            ..color = const Color(0xFF93C5FD).withValues(alpha: 0.65)
            ..maskFilter = cellPaint.maskFilter,
        );
        canvas.drawCircle(
          Offset(cx, cy),
          5 * zoom,
          Paint()
            ..color = const Color(0xFF1D4ED8)
            ..maskFilter = cellPaint.maskFilter,
        );
      }
    } else if (microscope.specimenIndex == 2) {
      // Elodea leaf cells with green moving chloroplasts (cytoplasmic streaming)
      final cw = 44.0 * zoom;
      final ch = 28.0 * zoom;
      for (var r = -2; r <= 2; r++) {
        for (var c = -2; c <= 2; c++) {
          final rx = center.dx + panX + c * cw;
          final ry = center.dy + panY + r * ch;
          final rect = Rect.fromCenter(center: Offset(rx, ry), width: cw - 2, height: ch - 2);
          canvas.drawRect(
            rect,
            Paint()
              ..color = const Color(0xFFDCFCE7)
              ..maskFilter = cellPaint.maskFilter,
          );
          canvas.drawRect(
            rect,
            Paint()
              ..color = const Color(0xFF15803D)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6
              ..maskFilter = cellPaint.maskFilter,
          );
          for (var k = 0; k < 5; k++) {
            final ang = _animTime * 0.6 + k * 1.25 + r;
            canvas.drawCircle(
              Offset(rx + math.cos(ang) * cw * 0.28, ry + math.sin(ang) * ch * 0.24),
              3.2 * zoom,
              Paint()
                ..color = const Color(0xFF16A34A)
                ..maskFilter = cellPaint.maskFilter,
            );
          }
        }
      }
    } else {
      // Human blood smear: biconcave red blood cells + purple neutrophil
      for (var i = 0; i < 16; i++) {
        final cx = center.dx + panX + math.cos(i * 1.7) * (12 + (i % 4) * 16) * zoom;
        final cy = center.dy + panY + math.sin(i * 2.1) * (10 + (i % 3) * 18) * zoom;
        canvas.drawCircle(
          Offset(cx, cy),
          7.5 * zoom,
          Paint()
            ..color = const Color(0xFFEF4444).withValues(alpha: 0.85)
            ..maskFilter = cellPaint.maskFilter,
        );
        canvas.drawCircle(
          Offset(cx, cy),
          3.0 * zoom,
          Paint()
            ..color = const Color(0xFFFCA5A5)
            ..maskFilter = cellPaint.maskFilter,
        );
      }
      // White blood cell (leukocyte)
      canvas.drawCircle(
        Offset(center.dx + panX, center.dy + panY),
        12 * zoom,
        Paint()
          ..color = const Color(0xFFDDD6FE)
          ..maskFilter = cellPaint.maskFilter,
      );
      canvas.drawCircle(
        Offset(center.dx + panX - 3, center.dy + panY),
        4.5 * zoom,
        Paint()
          ..color = const Color(0xFF6D28D9)
          ..maskFilter = cellPaint.maskFilter,
      );
      canvas.drawCircle(
        Offset(center.dx + panX + 4, center.dy + panY + 2),
        4.0 * zoom,
        Paint()
          ..color = const Color(0xFF6D28D9)
          ..maskFilter = cellPaint.maskFilter,
      );
    }

    // Optical pointer reticle inside eyepiece
    canvas.drawLine(
      Offset(center.dx, center.dy),
      Offset(center.dx + radius * 0.55, center.dy),
      Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.45)..strokeWidth = 1.2,
    );
    canvas.restore();

    // Heavy eyepiece rim
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFF0F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    drawCanvasLabel(
      canvas,
      '${microscope.totalMagnification}× • FOV ${microscope.fieldOfViewUm.round()} µm',
      Offset(center.dx, center.dy + radius + 14),
      fontSize: 10,
      fontWeight: FontWeight.w700,
      centered: true,
    );
  }

  void _renderOsmosis(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final center = Offset(w * 0.48, h * 0.46);
    const cellW = 148.0;
    const cellH = 92.0;

    // Surrounding sucrose bath tint
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: cellW + 70, height: cellH + 54),
        const Radius.circular(14),
      ),
      Paint()
        ..color = const Color(0xFF0EA5E9)
            .withValues(alpha: 0.12 + osmosis.sucroseMolarity * 0.28),
    );

    // Rigid cellulose cell wall
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: cellW, height: cellH),
        const Radius.circular(16),
      ),
      Paint()
        ..color = const Color(0xFF15803D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.0,
    );

    // Plasma membrane + vacuole (shrinks sharply in hypertonic sucrose = plasmolysis!)
    final fill = osmosis.vacuoleFillRatio;
    final protoW = (cellW - 14) * fill;
    final protoH = (cellH - 14) * fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: protoW, height: protoH),
        const Radius.circular(14),
      ),
      Paint()..color = const Color(0xFF86EFAC).withValues(alpha: 0.80),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: protoW * 0.72, height: protoH * 0.65),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.65),
    );

    // Osmotic water-flux arrows
    final inward = osmosis.percentMassChange > 1.0;
    final outward = osmosis.percentMassChange < -1.0;
    if (inward || outward) {
      final arrowColor = inward ? const Color(0xFF1A56DB) : const Color(0xFFDC2626);
      final leftOuter = Offset(center.dx - cellW / 2 - 26, center.dy);
      final leftInner = Offset(center.dx - cellW / 2 + 12, center.dy);
      LabEquipmentArt.drawVectorArrow(
        canvas,
        inward ? leftOuter : leftInner,
        inward ? leftInner : leftOuter,
        color: arrowColor,
      );
      final rightOuter = Offset(center.dx + cellW / 2 + 26, center.dy);
      final rightInner = Offset(center.dx + cellW / 2 - 12, center.dy);
      LabEquipmentArt.drawVectorArrow(
        canvas,
        inward ? rightOuter : rightInner,
        inward ? rightInner : rightOuter,
        color: arrowColor,
      );
    }

    drawCanvasLabel(
      canvas,
      'Vacuole • ${osmosis.cellState}',
      Offset(center.dx, center.dy + cellH / 2 + 18),
      fontSize: 10.5,
      fontWeight: FontWeight.w700,
      centered: true,
    );
  }

  void _renderPhotosynthesis(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final benchY = h - 22.0;
    final beakerX = w * 0.74;
    final span = (beakerX - 36).clamp(80.0, 260.0);
    final frac = ((photo.lampDistanceCm - 10.0) / 70.0).clamp(0.0, 1.0);
    final lampX = beakerX - 24 - frac * (span - 24);
    final lampY = h * 0.44;

    // Light beam cone from lamp to Elodea beaker
    final beam = Path()
      ..moveTo(lampX + 12, lampY - 8)
      ..lineTo(beakerX, benchY - 100)
      ..lineTo(beakerX, benchY - 12)
      ..lineTo(lampX + 12, lampY + 8)
      ..close();
    canvas.drawPath(
      beam,
      Paint()
        ..color = const Color(0xFFFACC15)
            .withValues(alpha: (0.06 + photo.lightIntensity * 0.04).clamp(0.06, 0.34)),
    );

    // Draggable bench lamp
    canvas.drawLine(Offset(lampX, benchY), Offset(lampX, lampY + 12),
        Paint()..color = const Color(0xFF475569)..strokeWidth = 4);
    canvas.drawCircle(Offset(lampX + 4, lampY), 14, Paint()..color = const Color(0xFFF59E0B));
    drawCanvasLabel(canvas, '${photo.lampDistanceCm.round()} cm',
        Offset(lampX, lampY - 22), fontSize: 9.5, fontWeight: FontWeight.w700, centered: true);

    // Water beaker + Elodea pondweed sprig
    final beaker = Rect.fromLTRB(beakerX - 36, benchY - 106, beakerX + 36, benchY);
    canvas.drawRect(
      Rect.fromLTRB(beaker.left + 2, beaker.top + 14, beaker.right - 2, beaker.bottom - 2),
      Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.28),
    );
    canvas.drawRect(
      beaker,
      Paint()
        ..color = isDarkMode ? const Color(0xFFCBD5E1) : const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    // Elodea stem & leaves
    canvas.drawLine(Offset(beakerX, benchY - 12), Offset(beakerX, benchY - 62),
        Paint()..color = const Color(0xFF15803D)..strokeWidth = 3);
    for (var i = 0; i < 6; i++) {
      final ly = benchY - 20 - i * 8;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(beakerX - 10, ly), width: 14, height: 5),
        Paint()..color = const Color(0xFF16A34A),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(beakerX + 10, ly), width: 14, height: 5),
        Paint()..color = const Color(0xFF16A34A),
      );
    }

    // Live O₂ bubble stream proportional to bubblesPerMinute
    final bubbleCount = (photo.bubblesPerMinute / 6.0).round().clamp(1, 12);
    final speed = (0.4 + photo.bubblesPerMinute / 35.0).clamp(0.4, 2.6);
    for (var i = 0; i < bubbleCount; i++) {
      final p = (_animTime * speed + i / bubbleCount) % 1.0;
      final by = benchY - 62 - p * 34;
      final bx = beakerX + math.sin(p * 8 + i) * 4;
      canvas.drawCircle(Offset(bx, by), 2.8, Paint()..color = Colors.white);
    }
  }

  void _renderEnzyme(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final rate = enzyme.reactionRate;

    // 6-well porcelain spotting tile showing iodine-starch colour progression over time
    final tile = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.48), width: w * 0.78, height: 108),
      const Radius.circular(14),
    );
    canvas.drawRRect(tile, Paint()..color = isDarkMode ? const Color(0xFF1E293B) : Colors.white);
    canvas.drawRRect(
      tile,
      Paint()
        ..color = isDarkMode ? const Color(0xFF475569) : const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    drawCanvasLabel(
      canvas,
      'IODINE-STARCH SPOTTING TILE (30s intervals)',
      Offset(w * 0.50, tile.top + 16),
      fontSize: 9.5,
      fontWeight: FontWeight.w800,
      centered: true,
    );

    for (var i = 0; i < 6; i++) {
      final wx = tile.left + 32 + i * ((tile.width - 64) / 5);
      final wy = tile.center.dy + 12;
      final sampleTime = (i + 1) * 30.0;
      final digested = sampleTime >= enzyme.iodineClearTimeSec;
      final wellColor = digested
          ? const Color(0xFFD97706) // Amber iodine (starch digested!)
          : const Color(0xFF1E1B4B); // Blue-black starch-iodine complex
      canvas.drawCircle(Offset(wx, wy), 15, Paint()..color = wellColor);
      drawCanvasLabel(canvas, '${sampleTime.round()}s', Offset(wx, wy + 25),
          fontSize: 8.5, centered: true);
    }

    drawCanvasLabel(
      canvas,
      enzyme.isDenatured
          ? 'Denatured! Starch remains blue-black'
          : 'Relative Enzyme Activity: ${rate.toStringAsFixed(0)}%',
      Offset(w * 0.50, tile.bottom + 14),
      fontSize: 10.5,
      fontWeight: FontWeight.w700,
      color: enzyme.isDenatured ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
      centered: true,
    );
  }

  void _renderGenetics(Canvas canvas) {
    final w = size.x;
    final h = size.y;

    // Left: 2x2 Punnett Square
    final p1 = genetics.parent1.split('');
    final p2 = genetics.parent2.split('');
    const cell = 38.0;
    final startX = w * 0.14;
    final startY = h * 0.24;

    drawCanvasLabel(canvas, p1[0], Offset(startX + cell * 0.5, startY - 12), fontSize: 11, centered: true);
    drawCanvasLabel(canvas, p1[1], Offset(startX + cell * 1.5, startY - 12), fontSize: 11, centered: true);
    drawCanvasLabel(canvas, p2[0], Offset(startX - 14, startY + cell * 0.5), fontSize: 11, centered: true);
    drawCanvasLabel(canvas, p2[1], Offset(startX - 14, startY + cell * 1.5), fontSize: 11, centered: true);

    for (var r = 0; r < 2; r++) {
      for (var c = 0; c < 2; c++) {
        final a = p1[c];
        final b = p2[r];
        final geno = (a == 'T' || b == 'T')
            ? ((a == 'T' && b == 'T') ? 'TT' : 'Tt')
            : 'tt';
        final rect = Rect.fromLTWH(startX + c * cell, startY + r * cell, cell, cell);
        canvas.drawRect(
          rect,
          Paint()
            ..color = geno == 'tt'
                ? const Color(0xFFFEF3C7)
                : const Color(0xFFDCFCE7),
        );
        canvas.drawRect(
          rect,
          Paint()..color = const Color(0xFF64748B)..style = PaintingStyle.stroke..strokeWidth = 1.4,
        );
        drawCanvasLabel(
          canvas,
          geno,
          rect.center,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF0F172A),
          centered: true,
        );
      }
    }

    // Right: Observed Offspring Population Dots (capped at 100 visual dots)
    final gridLeft = w * 0.50;
    final gridTop = h * 0.22;
    const cols = 10;
    const rows = 5;
    final domDots = ((genetics.dominantPercent / 100.0) * (cols * rows)).round();
    for (var i = 0; i < cols * rows; i++) {
      final gx = gridLeft + (i % cols) * 14.0;
      final gy = gridTop + (i ~/ cols) * 16.0;
      final isDom = i < domDots;
      canvas.drawCircle(
        Offset(gx, gy),
        4.8,
        Paint()..color = isDom ? const Color(0xFF16A34A) : const Color(0xFFD97706),
      );
    }
    drawCanvasLabel(
      canvas,
      'Tall ${genetics.dominantPercent.toStringAsFixed(1)}%  |  Short ${(100 - genetics.dominantPercent).toStringAsFixed(1)}%',
      Offset(gridLeft + 65, gridTop + rows * 16 + 14),
      fontSize: 9.5,
      fontWeight: FontWeight.w700,
      centered: true,
    );
  }
}
