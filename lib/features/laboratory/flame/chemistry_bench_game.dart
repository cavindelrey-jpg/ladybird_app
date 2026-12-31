// lib/features/laboratory/flame/chemistry_bench_game.dart
// Reusable Flame Chemistry Workbench hosting 6 interactive offline experiments:
// Acid-Base Titration, Flame Test, Reaction Rates, Electrolysis, Calorimetry,
// and pH Serial Dilution.

import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../engines/chemistry_lab_engine.dart';
import '../models/lab_models.dart';
import 'lab_bench_game.dart';
import 'reusable_equipment.dart';

class ChemistryBenchGame extends LabBenchGame {
  final TitrationSimulation titration = TitrationSimulation();
  final FlameTestSimulation flameTest = FlameTestSimulation();
  final ReactionRateSimulation rates = ReactionRateSimulation();
  final ElectrolysisSimulation electrolysis = ElectrolysisSimulation();
  final CalorimetrySimulation calorimetry = CalorimetrySimulation();
  final PhDilutionSimulation phDilution = PhDilutionSimulation();

  LabTapPad? _tapPad;
  LabDraggableHandle? _wireHandle;
  double _animTime = 0;
  double _dropAnim = 0;
  bool _dispensingDrop = false;
  Offset _wireTipOffset = const Offset(0, 0);

  ChemistryBenchGame({
    required super.experimentId,
    required super.isDarkMode,
    super.onTelemetry,
    super.onParameterChangedByBench,
    super.onAutoTrialCaptured,
  });

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    if (experimentId == 'chem_titration' ||
        experimentId == 'chem_rates' ||
        experimentId == 'chem_electrolysis') {
      _tapPad = LabTapPad(
        position: Vector2(160, 140),
        size: Vector2(90, 64),
        onTapped: triggerPrimaryAction,
      );
      add(_tapPad!);
    } else if (experimentId == 'chem_flame_test') {
      _wireHandle = LabDraggableHandle(
        position: Vector2(180, 120),
        size: Vector2(64, 52),
        onMoved: (canvasPos, _) {
          final burnerX = size.x * 0.42;
          final flameY = size.y - 108;
          _wireTipOffset = Offset(canvasPos.x - burnerX, canvasPos.y - flameY);
          final dist = math.sqrt(
              _wireTipOffset.dx * _wireTipOffset.dx + _wireTipOffset.dy * _wireTipOffset.dy);
          flameTest.inFlame = dist < 56;
          emitTelemetryNow();
        },
      );
      add(_wireHandle!);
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
    if (experimentId == 'chem_titration') {
      _tapPad?.position = Vector2(size.x * 0.48, size.y * 0.50);
    } else if (experimentId == 'chem_rates') {
      _tapPad?.position = Vector2(size.x * 0.34, size.y * 0.62);
    } else if (experimentId == 'chem_electrolysis') {
      _tapPad?.position = Vector2(size.x * 0.50, 42);
    } else if (experimentId == 'chem_flame_test') {
      _wireHandle?.position = Vector2(
        (size.x * 0.42 + _wireTipOffset.dx).clamp(36.0, size.x - 36.0),
        (size.y - 108 + _wireTipOffset.dy).clamp(36.0, size.y - 44.0),
      );
    }
  }

  @override
  void setParameter(String key, double value) {
    switch (experimentId) {
      case 'chem_titration':
        if (key == 'volBase') titration.baseAddedMl = value;
        if (key == 'indicator') titration.indicatorIndex = value.round();
        break;
      case 'chem_flame_test':
        if (key == 'sample') flameTest.selectedSampleIndex = value.round();
        break;
      case 'chem_rates':
        if (key == 'tempC') rates.tempC = value;
        if (key == 'conc') rates.acidConcM = value;
        if (key == 'surface') {
          final i = value.round();
          rates.surfaceFactor = i == 0 ? 1.0 : (i == 1 ? 2.0 : 3.5);
        }
        break;
      case 'chem_electrolysis':
        if (key == 'current') electrolysis.currentA = value;
        if (key == 'duration') electrolysis.durationMin = value;
        break;
      case 'chem_calorimetry':
        if (key == 'moles') calorimetry.reagentMoles = value;
        if (key == 'reaction') calorimetry.reactionType = value.round();
        break;
      case 'chem_ph_dilution':
        if (key == 'initPh') phDilution.initialPh = value;
        if (key == 'logDil') {
          phDilution.dilutionFactor = math.pow(10.0, value.round()).toDouble();
        }
        break;
    }
    emitTelemetryNow();
  }

  @override
  String get primaryActionLabel => switch (experimentId) {
        'chem_titration' => 'Add +1.0 mL NaOH',
        'chem_flame_test' => flameTest.inFlame ? 'Remove Loop' : 'Insert in Flame',
        'chem_rates' => rates.running ? 'Pause Reaction' : 'Start Reaction',
        'chem_electrolysis' => electrolysis.powerOn ? 'Power OFF' : 'Power ON',
        'chem_calorimetry' => 'Stir Solution',
        'chem_ph_dilution' => 'Dilute 10×',
        _ => 'Run',
      };

  @override
  String? get secondaryActionLabel =>
      experimentId == 'chem_titration' ? 'Drop +0.2 mL' : null;

  @override
  void triggerSecondaryAction() {
    if (experimentId == 'chem_titration') {
      titration.addVolume(0.2);
      _dispensingDrop = true;
      _dropAnim = 0;
      onParameterChangedByBench?.call('volBase', titration.baseAddedMl);
      emitTelemetryNow();
    }
  }

  @override
  void triggerPrimaryAction() {
    switch (experimentId) {
      case 'chem_titration':
        titration.addVolume(1.0);
        _dispensingDrop = true;
        _dropAnim = 0;
        onParameterChangedByBench?.call('volBase', titration.baseAddedMl);
        break;
      case 'chem_flame_test':
        flameTest.inFlame = !flameTest.inFlame;
        _wireTipOffset = flameTest.inFlame ? Offset.zero : const Offset(75, -10);
        _syncHandles();
        break;
      case 'chem_rates':
        rates.running = !rates.running;
        break;
      case 'chem_electrolysis':
        electrolysis.powerOn = !electrolysis.powerOn;
        break;
      case 'chem_ph_dilution':
        final nextPow =
            ((math.log(phDilution.dilutionFactor) / math.ln10).round() + 1) % 4;
        phDilution.dilutionFactor = math.pow(10.0, nextPow).toDouble();
        onParameterChangedByBench?.call('logDil', nextPow.toDouble());
        break;
      default:
        break;
    }
    emitTelemetryNow();
  }

  @override
  void resetSimulation() {
    titration.reset();
    rates.reset();
    _wireTipOffset = Offset.zero;
    flameTest.inFlame = true;
    onParameterChangedByBench?.call('volBase', 0);
    _syncHandles();
    emitTelemetryNow();
  }

  @override
  Map<String, double> captureMeasurement() => switch (experimentId) {
        'chem_titration' => titration.captureMeasurement(),
        'chem_flame_test' => flameTest.captureMeasurement(),
        'chem_rates' => rates.captureMeasurement(),
        'chem_electrolysis' => electrolysis.captureMeasurement(),
        'chem_calorimetry' => calorimetry.captureMeasurement(),
        'chem_ph_dilution' => phDilution.captureMeasurement(),
        _ => const {},
      };

  @override
  LabTelemetry buildTelemetry() {
    switch (experimentId) {
      case 'chem_titration':
        return LabTelemetry(
          metrics: [
            ('NaOH', '${titration.baseAddedMl.toStringAsFixed(1)} mL'),
            ('pH', titration.pH.toStringAsFixed(2)),
            ('V_eq', '${titration.equivalenceVolumeMl.toStringAsFixed(1)} mL'),
          ],
          statusText: '${titration.indicatorName} • Tap burette stopcock to add drops',
        );
      case 'chem_flame_test':
        final s = flameTest.currentSample;
        return LabTelemetry(
          metrics: [
            ('Salt', s.formula),
            ('λ', '${s.wavelengthNm.toStringAsFixed(1)} nm'),
            ('Energy', '${flameTest.photonEnergyEv.toStringAsFixed(2)} eV'),
          ],
          statusText: flameTest.inFlame
              ? '${s.cation}: ${s.flameName} emission'
              : 'Drag nichrome wire loop into the blue Bunsen flame',
        );
      case 'chem_rates':
        return LabTelemetry(
          metrics: [
            ('Time', '${rates.elapsedSec.toStringAsFixed(1)} s'),
            ('CO₂', '${rates.currentGasVolumeCm3.toStringAsFixed(1)} cm³'),
            ('Rate', '${rates.initialRateCm3PerSec.toStringAsFixed(2)} cm³/s'),
          ],
          statusText: rates.running
              ? 'Effervescence active — CO₂ pushing gas syringe'
              : 'Tap Start Reaction to drop CaCO₃ chips into HCl',
          isRunning: rates.running,
        );
      case 'chem_electrolysis':
        return LabTelemetry(
          metrics: [
            ('I', '${electrolysis.currentA.toStringAsFixed(1)} A'),
            ('Q', '${electrolysis.chargeCoulombs.toStringAsFixed(0)} C'),
            ('Cu', '${electrolysis.copperMassMg.toStringAsFixed(1)} mg'),
          ],
          statusText: electrolysis.powerOn
              ? 'Cu²⁺ migrating to cathode (−) — copper electroplating'
              : 'DC supply OFF — tap power unit to energize',
          isRunning: electrolysis.powerOn,
        );
      case 'chem_calorimetry':
        return LabTelemetry(
          metrics: [
            ('T₀', '${calorimetry.initialTempC.toStringAsFixed(1)} °C'),
            ('T₁', '${calorimetry.finalTempC.toStringAsFixed(1)} °C'),
            ('ΔT', '${calorimetry.deltaTempC >= 0 ? '+' : ''}${calorimetry.deltaTempC.toStringAsFixed(2)} °C'),
            ('q', '${(calorimetry.heatJoules / 1000).toStringAsFixed(2)} kJ'),
          ],
          statusText: calorimetry.reactionType == 0
              ? 'Exothermic neutralization (ΔH = -57.3 kJ/mol)'
              : 'Endothermic NH₄NO₃ dissolution (ΔH = +25.7 kJ/mol)',
        );
      case 'chem_ph_dilution':
        return LabTelemetry(
          metrics: [
            ('Dilution', '${phDilution.dilutionFactor.round()}×'),
            ('pH', phDilution.effectivePh.toStringAsFixed(2)),
            ('Class', phDilution.classification),
          ],
          statusText: 'Every 10× dilution shifts strong acid/alkali pH by 1 unit toward 7.0',
        );
      default:
        return const LabTelemetry(metrics: []);
    }
  }

  @override
  void update(double dt) {
    final safeDt = dt.clamp(0.0, 0.05);
    _animTime += safeDt;
    if (_dispensingDrop) {
      _dropAnim += safeDt * 3.8;
      if (_dropAnim >= 1.0) _dispensingDrop = false;
    }
    if (experimentId == 'chem_rates') {
      rates.step(safeDt);
    }
    super.update(safeDt);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.x <= 0 || size.y <= 0) return;
    switch (experimentId) {
      case 'chem_titration':
        _renderTitration(canvas);
        break;
      case 'chem_flame_test':
        _renderFlameTest(canvas);
        break;
      case 'chem_rates':
        _renderReactionRates(canvas);
        break;
      case 'chem_electrolysis':
        _renderElectrolysis(canvas);
        break;
      case 'chem_calorimetry':
        _renderCalorimetry(canvas);
        break;
      case 'chem_ph_dilution':
        _renderPhDilution(canvas);
        break;
    }
  }

  void _renderTitration(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final benchY = h - 22.0;
    final cx = w * 0.48;

    LabEquipmentArt.drawRetortStand(
      canvas,
      baseCenterX: w * 0.24,
      benchY: benchY,
      rodTopY: 16,
      clampY: 64,
      armEndX: cx,
      isDark: isDarkMode,
    );

    // 50 mL graduated Burette
    final buretteRect = Rect.fromLTRB(cx - 8, 16, cx + 8, h * 0.48);
    final remainingFrac = (1.0 - titration.baseAddedMl / 50.0).clamp(0.05, 1.0);
    final liqTop = buretteRect.bottom - buretteRect.height * remainingFrac;
    canvas.drawRect(
      Rect.fromLTRB(buretteRect.left + 1, liqTop, buretteRect.right - 1, buretteRect.bottom),
      Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.35),
    );
    canvas.drawRect(
      buretteRect,
      Paint()
        ..color = isDarkMode ? const Color(0xFFCBD5E1) : const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Interactive Stopcock tap
    final tapY = h * 0.50;
    canvas.drawLine(Offset(cx, buretteRect.bottom), Offset(cx, tapY + 14),
        Paint()..color = const Color(0xFF64748B)..strokeWidth = 3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx + 8, tapY), width: 28, height: 10),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF1A56DB),
    );

    // Falling NaOH droplet animation
    if (_dispensingDrop) {
      final dy = tapY + 16 + _dropAnim * (benchY - 82 - tapY);
      canvas.drawCircle(Offset(cx, dy), 3.6, Paint()..color = const Color(0xFF38BDF8));
    }

    // White porcelain tile under conical flask
    canvas.drawRect(
      Rect.fromLTWH(cx - 46, benchY - 6, 92, 6),
      Paint()..color = Colors.white,
    );

    // Conical flask with authentic indicator colour
    LabEquipmentArt.drawConicalFlask(
      canvas,
      baseCenter: Offset(cx, benchY - 6),
      height: 82,
      baseRadius: 38,
      fillFraction: (0.35 + titration.baseAddedMl / 90.0).clamp(0.35, 0.85),
      liquidColor: Color(titration.solutionColorHex),
      isDark: isDarkMode,
    );

    // Digital pH Meter readout card (right side)
    final card = RRect.fromRectAndRadius(
      Rect.fromLTWH(w - 96, 30, 82, 58),
      const Radius.circular(10),
    );
    canvas.drawRRect(card, Paint()..color = isDarkMode ? const Color(0xFF1E293B) : Colors.white);
    canvas.drawRRect(
      card,
      Paint()..color = const Color(0xFF1A56DB)..style = PaintingStyle.stroke..strokeWidth = 1.5,
    );
    drawCanvasLabel(canvas, 'pH METER', Offset(w - 55, 44),
        fontSize: 8.5, fontWeight: FontWeight.w800, color: const Color(0xFF1A56DB), centered: true);
    drawCanvasLabel(canvas, titration.pH.toStringAsFixed(2), Offset(w - 55, 65),
        fontSize: 16, fontWeight: FontWeight.w800, centered: true);
  }

  void _renderFlameTest(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final benchY = h - 22.0;
    final burnerX = w * 0.42;
    final sample = flameTest.currentSample;

    LabEquipmentArt.drawBunsenBurner(
      canvas,
      baseCenter: Offset(burnerX, benchY),
      timeSec: _animTime,
      outerFlameColor: flameTest.inFlame
          ? Color(sample.flameColorHex)
          : const Color(0xFF60A5FA),
      isDark: isDarkMode,
      flameScale: flameTest.inFlame ? 1.25 : 0.95,
    );

    // Draggable nichrome wire loop
    final tip = Offset(
      (burnerX + _wireTipOffset.dx).clamp(36.0, w - 36.0),
      (h - 108 + _wireTipOffset.dy).clamp(36.0, h - 44.0),
    );
    canvas.drawLine(
      Offset(tip.dx + 68, tip.dy + 18),
      tip,
      Paint()..color = const Color(0xFF94A3B8)..strokeWidth = 2.4,
    );
    canvas.drawCircle(
      tip,
      6,
      Paint()
        ..color = flameTest.inFlame ? Color(sample.flameColorHex) : const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    // Insulated wooden handle
    canvas.drawLine(
      Offset(tip.dx + 68, tip.dy + 18),
      Offset(tip.dx + 105, tip.dy + 28),
      Paint()..color = const Color(0xFF92400E)..strokeWidth = 8..strokeCap = StrokeCap.round,
    );

    // Emission spectrum strip at top right
    final specRect = Rect.fromLTWH(w - 132, 22, 118, 36);
    canvas.drawRRect(
      RRect.fromRectAndRadius(specRect, const Radius.circular(6)),
      Paint()..color = const Color(0xFF0F172A),
    );
    final norm = ((sample.wavelengthNm - 380.0) / 320.0).clamp(0.05, 0.95);
    final lineX = specRect.left + specRect.width * norm;
    canvas.drawLine(
      Offset(lineX, specRect.top + 4),
      Offset(lineX, specRect.bottom - 4),
      Paint()..color = Color(sample.flameColorHex)..strokeWidth = 3.2,
    );
    drawCanvasLabel(
      canvas,
      '${sample.formula} • ${sample.wavelengthNm.round()} nm',
      Offset(specRect.center.dx, specRect.bottom + 11),
      fontSize: 9.5,
      fontWeight: FontWeight.w700,
      centered: true,
    );
  }

  void _renderReactionRates(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final benchY = h - 22.0;
    final flaskX = w * 0.30;

    LabEquipmentArt.drawConicalFlask(
      canvas,
      baseCenter: Offset(flaskX, benchY),
      height: 102,
      baseRadius: 46,
      fillFraction: 0.48,
      liquidColor: const Color(0xFF38BDF8).withValues(alpha: 0.32),
      isDark: isDarkMode,
    );

    // Rising CO₂ effervescence bubbles
    if (rates.running && rates.currentGasVolumeCm3 < rates.maxGasVolumeCm3 - 0.5) {
      final count = (rates.initialRateCm3PerSec * 2.5).round().clamp(4, 16);
      for (var i = 0; i < count; i++) {
        final phase = (_animTime * (1.2 + (i % 3) * 0.4) + i * 0.31) % 1.0;
        final bx = flaskX + math.sin(i * 2.3 + _animTime * 4) * 18;
        final by = benchY - 12 - phase * 65;
        canvas.drawCircle(
          Offset(bx, by),
          2.6,
          Paint()..color = Colors.white.withValues(alpha: 0.8),
        );
      }
    }

    // Delivery tube from flask bung to horizontal Gas Syringe
    final syrLeft = w * 0.54;
    final syrY = h * 0.38;
    final tube = Path()
      ..moveTo(flaskX, benchY - 102)
      ..lineTo(flaskX, syrY)
      ..lineTo(syrLeft, syrY);
    canvas.drawPath(
      tube,
      Paint()
        ..color = isDarkMode ? const Color(0xFFCBD5E1) : const Color(0xFF475569)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );

    // Gas syringe & sliding plunger
    final syrW = (w - syrLeft - 24).clamp(80.0, 150.0);
    final syrRect = Rect.fromLTWH(syrLeft, syrY - 18, syrW, 36);
    final fillFrac = (rates.currentGasVolumeCm3 / rates.maxGasVolumeCm3).clamp(0.0, 1.0);
    final plungerX = syrLeft + 10 + fillFrac * (syrW - 22);
    canvas.drawRect(
      Rect.fromLTRB(syrLeft, syrY - 17, plungerX, syrY + 17),
      Paint()..color = const Color(0xFF22C55E).withValues(alpha: 0.28),
    );
    canvas.drawRect(
      syrRect,
      Paint()
        ..color = isDarkMode ? const Color(0xFFCBD5E1) : const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.drawRect(
      Rect.fromLTWH(plungerX - 4, syrY - 16, 8, 32),
      Paint()..color = const Color(0xFF1A56DB),
    );
    drawCanvasLabel(
      canvas,
      'CO₂: ${rates.currentGasVolumeCm3.toStringAsFixed(1)} / 60 cm³',
      Offset(syrRect.center.dx, syrRect.bottom + 14),
      fontSize: 10,
      fontWeight: FontWeight.w700,
      centered: true,
    );
  }

  void _renderElectrolysis(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final benchY = h - 22.0;
    final beaker = Rect.fromLTRB(w * 0.20, h * 0.36, w * 0.80, benchY);

    // Aqueous blue CuSO₄ electrolyte
    canvas.drawRect(
      Rect.fromLTRB(beaker.left + 2, beaker.top + 14, beaker.right - 2, beaker.bottom - 2),
      Paint()..color = const Color(0xFF0284C7).withValues(alpha: 0.30),
    );
    canvas.drawRect(
      beaker,
      Paint()
        ..color = isDarkMode ? const Color(0xFFCBD5E1) : const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Anode (+) left, Cathode (-) right with thickness growing by deposited copper
    final anodeX = beaker.left + 44;
    final cathodeX = beaker.right - 44;
    final plateExtra = (electrolysis.copperMassMg / 300.0).clamp(0.0, 9.0);
    canvas.drawRect(
      Rect.fromLTRB(anodeX - 6, beaker.top - 12, anodeX + 6, beaker.bottom - 18),
      Paint()..color = const Color(0xFFB45309),
    );
    canvas.drawRect(
      Rect.fromLTRB(
        cathodeX - 6 - plateExtra / 2,
        beaker.top - 12,
        cathodeX + 6 + plateExtra / 2,
        beaker.bottom - 18,
      ),
      Paint()..color = const Color(0xFFD97706),
    );
    drawCanvasLabel(canvas, 'Anode (+)', Offset(anodeX, beaker.bottom - 9), fontSize: 9, centered: true);
    drawCanvasLabel(canvas, 'Cathode (−)', Offset(cathodeX, beaker.bottom - 9), fontSize: 9, centered: true);

    // Migrating Cu²⁺ ions toward cathode when power is ON
    if (electrolysis.powerOn) {
      for (var i = 0; i < 8; i++) {
        final t = (_animTime * 0.35 * electrolysis.currentA + i * 0.14) % 1.0;
        final ix = anodeX + 12 + t * (cathodeX - anodeX - 24);
        final iy = beaker.top + 28 + (i % 4) * 20;
        canvas.drawCircle(Offset(ix, iy), 5.5, Paint()..color = const Color(0xFF2563EB));
        drawCanvasLabel(canvas, '+', Offset(ix, iy),
            fontSize: 8, color: Colors.white, centered: true);
      }
    }

    // DC Power Pack at top
    final pack = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.50, 36), width: 112, height: 32),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      pack,
      Paint()..color = electrolysis.powerOn ? const Color(0xFF1A56DB) : const Color(0xFF64748B),
    );
    drawCanvasLabel(
      canvas,
      electrolysis.powerOn
          ? 'DC ${electrolysis.currentA.toStringAsFixed(1)} A  ON'
          : 'DC SUPPLY OFF',
      Offset(w * 0.50, 36),
      fontSize: 10,
      fontWeight: FontWeight.w800,
      color: Colors.white,
      centered: true,
    );
  }

  void _renderCalorimetry(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final benchY = h - 22.0;
    final cx = w * 0.45;

    // Polystyrene insulated cup
    final cupPath = Path()
      ..moveTo(cx - 48, benchY - 96)
      ..lineTo(cx - 38, benchY)
      ..lineTo(cx + 38, benchY)
      ..lineTo(cx + 48, benchY - 96)
      ..close();
    canvas.drawPath(
      cupPath,
      Paint()..color = isDarkMode ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
    );
    canvas.drawPath(
      cupPath,
      Paint()
        ..color = isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Insulated lid
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - 52, benchY - 104, 104, 10),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF64748B),
    );

    // Thermometer rising out of cup
    final thermTop = 24.0;
    final thermRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(cx - 6, thermTop, cx + 6, benchY - 26),
      const Radius.circular(6),
    );
    canvas.drawRRect(thermRect, Paint()..color = Colors.white);
    final tempFrac = ((calorimetry.finalTempC - 5.0) / 45.0).clamp(0.05, 0.96);
    final mercTop = (benchY - 30) - (benchY - 30 - thermTop) * tempFrac;
    final mercColor = calorimetry.deltaTempC >= 0
        ? const Color(0xFFDC2626)
        : const Color(0xFF0284C7);
    canvas.drawRect(
      Rect.fromLTRB(cx - 3, mercTop, cx + 3, benchY - 28),
      Paint()..color = mercColor,
    );
    canvas.drawCircle(Offset(cx, benchY - 24), 8, Paint()..color = mercColor);
    canvas.drawRRect(
      thermRect,
      Paint()..color = const Color(0xFF334155)..style = PaintingStyle.stroke..strokeWidth = 1.4,
    );

    drawCanvasLabel(
      canvas,
      '${calorimetry.finalTempC.toStringAsFixed(1)} °C',
      Offset(cx + 54, mercTop),
      fontSize: 13,
      fontWeight: FontWeight.w800,
      color: mercColor,
      centered: true,
    );
  }

  void _renderPhDilution(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final benchY = h - 22.0;
    final dilutions = [1.0, 10.0, 100.0, 1000.0];
    final activeIdx =
        (math.log(phDilution.dilutionFactor.clamp(1.0, 1000.0)) / math.ln10).round();

    for (var i = 0; i < dilutions.length; i++) {
      final tx = w * (0.20 + i * 0.20);
      final sim = PhDilutionSimulation(
        initialPh: phDilution.initialPh,
        dilutionFactor: dilutions[i],
      );
      final tube = RRect.fromRectAndCorners(
        Rect.fromLTRB(tx - 15, 42, tx + 15, benchY - 12),
        bottomLeft: const Radius.circular(15),
        bottomRight: const Radius.circular(15),
      );
      // Liquid fill
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(tx - 13, 86, tx + 13, benchY - 14),
          bottomLeft: const Radius.circular(13),
          bottomRight: const Radius.circular(13),
        ),
        Paint()..color = Color(sim.universalIndicatorHex).withValues(alpha: 0.85),
      );
      canvas.drawRRect(
        tube,
        Paint()
          ..color = i == activeIdx
              ? const Color(0xFF1A56DB)
              : (isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF475569))
          ..style = PaintingStyle.stroke
          ..strokeWidth = i == activeIdx ? 2.8 : 1.6,
      );
      drawCanvasLabel(
        canvas,
        'pH ${sim.effectivePh.toStringAsFixed(1)}',
        Offset(tx, 26),
        fontSize: 9.5,
        fontWeight: i == activeIdx ? FontWeight.w800 : FontWeight.w600,
        centered: true,
      );
      drawCanvasLabel(
        canvas,
        '${dilutions[i].round()}×',
        Offset(tx, benchY - 3),
        fontSize: 9,
        centered: true,
      );
    }
  }
}
