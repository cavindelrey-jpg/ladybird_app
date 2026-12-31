// lib/features/laboratory/flame/physics_bench_game.dart
// Reusable Flame Physics Workbench hosting the Flagship Simple Pendulum
// Reference Lab + 7 additional interactive Physics experiments.

import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../engines/physics_lab_engine.dart';
import '../models/lab_models.dart';
import 'lab_bench_game.dart';
import 'reusable_equipment.dart';

class PhysicsBenchGame extends LabBenchGame {
  // Experiment engines (only the active one is stepped)
  final PendulumSimulation pendulum = PendulumSimulation();
  final HookeSimulation hooke = HookeSimulation();
  final OhmCircuitSimulation ohm = OhmCircuitSimulation();
  final ProjectileSimulation projectile = ProjectileSimulation();
  final ThinLensSimulation lens = ThinLensSimulation();
  final SnellSimulation snell = SnellSimulation();
  final BoyleGasSimulation boyle = BoyleGasSimulation();
  final ArchimedesSimulation archimedes = ArchimedesSimulation();

  // Interactive Flame handles
  LabDraggableHandle? _primaryHandle;
  LabDraggableHandle? _secondaryHandle;
  LabTapPad? _benchActionPad;

  // Scene state
  bool _showVectors = true;
  bool _draggingBob = false;
  bool _draggingClamp = false;
  double _animTime = 0;

  // Kinetic gas particles for Boyle's Law (lightweight capped count = 24)
  final List<_GasParticle> _gasParticles = [];

  PhysicsBenchGame({
    required super.experimentId,
    required super.isDarkMode,
    super.onTelemetry,
    super.onParameterChangedByBench,
    super.onAutoTrialCaptured,
  });

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _initGasParticles();
    _mountHandlesForExperiment();
  }

  void _initGasParticles() {
    final rng = math.Random(11);
    _gasParticles.clear();
    for (var i = 0; i < 24; i++) {
      _gasParticles.add(_GasParticle(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        vx: (rng.nextDouble() - 0.5) * 1.4,
        vy: (rng.nextDouble() - 0.5) * 1.4,
      ));
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _syncHandlePositions();
  }

  void _mountHandlesForExperiment() {
    switch (experimentId) {
      case 'phys_pendulum':
        // Draggable pendulum bob (sets release angle directly)
        _primaryHandle = LabDraggableHandle(
          position: Vector2(180, 180),
          size: Vector2(44, 44),
          onDragBegin: () {
            _draggingBob = true;
            pendulum.omega = 0;
          },
          onMoved: (canvasPos, _) {
            final pivot = _pendulumPivot();
            final dx = canvasPos.x - pivot.dx;
            final dy = math.max(20.0, canvasPos.y - pivot.dy);
            final angle = math.atan2(dx, dy);
            pendulum.setAngleFromUser(angle);
            emitTelemetryNow();
          },
          onDragFinished: () {
            _draggingBob = false;
          },
        );
        // Draggable clamp on retort stand (sets string length L)
        _secondaryHandle = LabDraggableHandle(
          position: Vector2(72, 46),
          size: Vector2(44, 34),
          onDragBegin: () => _draggingClamp = true,
          onMoved: (canvasPos, _) {
            if (size.y <= 0) return;
            final topY = 26.0;
            final maxClampY = size.y * 0.48;
            final frac = ((canvasPos.y - topY) / (maxClampY - topY)).clamp(0.0, 1.0);
            // Higher clamp => longer string (up to 1.45 m), lower clamp => shorter (0.25 m)
            final newLength = (1.45 - frac * 1.20).clamp(0.25, 1.45);
            pendulum.lengthM = double.parse(newLength.toStringAsFixed(2));
            onParameterChangedByBench?.call('length', pendulum.lengthM);
            emitTelemetryNow();
          },
          onDragFinished: () => _draggingClamp = false,
        );
        // On-bench interactive Stopwatch Tap Pad
        _benchActionPad = LabTapPad(
          position: Vector2(size.x - 56, 54),
          size: Vector2(96, 62),
          onTapped: triggerPrimaryAction,
        );
        addAll([_primaryHandle!, _secondaryHandle!, _benchActionPad!]);
        break;

      case 'phys_hooke':
        _primaryHandle = LabDraggableHandle(
          position: Vector2(160, 140),
          size: Vector2(56, 56),
          onMoved: (_, delta) {
            hooke.massGrams = (hooke.massGrams + delta.y * 2.2).clamp(50.0, 500.0);
            hooke.massGrams = (hooke.massGrams / 10).round() * 10.0;
            onParameterChangedByBench?.call('massG', hooke.massGrams);
            emitTelemetryNow();
          },
        );
        add(_primaryHandle!);
        break;

      case 'phys_ohm':
        _benchActionPad = LabTapPad(
          position: Vector2(120, 210),
          size: Vector2(80, 44),
          onTapped: triggerPrimaryAction,
        );
        add(_benchActionPad!);
        break;

      case 'phys_projectile':
        _primaryHandle = LabDraggableHandle(
          position: Vector2(65, 180),
          size: Vector2(64, 64),
          onMoved: (canvasPos, _) {
            final origin = Offset(48, size.y - 36);
            final dx = math.max(10.0, canvasPos.x - origin.dx);
            final dy = math.max(10.0, origin.dy - canvasPos.y);
            final deg = (math.atan2(dy, dx) * 180.0 / math.pi).clamp(15.0, 80.0);
            projectile.launchAngleDeg = deg.roundToDouble();
            onParameterChangedByBench?.call('angle', projectile.launchAngleDeg);
            emitTelemetryNow();
          },
        );
        add(_primaryHandle!);
        break;

      case 'phys_lens':
        _primaryHandle = LabDraggableHandle(
          position: Vector2(100, 130),
          size: Vector2(44, 68),
          onMoved: (canvasPos, _) {
            final lensX = size.x * 0.50;
            final pxPerCm = (size.x * 0.42) / 60.0;
            final uCm = ((lensX - canvasPos.x) / pxPerCm).clamp(10.0, 55.0);
            lens.objectDistanceCm = double.parse(uCm.toStringAsFixed(1));
            onParameterChangedByBench?.call('u', lens.objectDistanceCm);
            emitTelemetryNow();
          },
        );
        add(_primaryHandle!);
        break;

      case 'phys_snell':
        _primaryHandle = LabDraggableHandle(
          position: Vector2(120, 60),
          size: Vector2(56, 56),
          onMoved: (canvasPos, _) {
            final center = Offset(size.x * 0.5, size.y * 0.50);
            final dx = (center.dx - canvasPos.x).clamp(6.0, 200.0);
            final dy = (center.dy - canvasPos.y).clamp(6.0, 200.0);
            final deg = (math.atan2(dx, dy) * 180.0 / math.pi).clamp(5.0, 80.0);
            snell.incidentAngleDeg = deg.roundToDouble();
            onParameterChangedByBench?.call('angleI', snell.incidentAngleDeg);
            emitTelemetryNow();
          },
        );
        add(_primaryHandle!);
        break;

      case 'phys_boyle':
        _primaryHandle = LabDraggableHandle(
          position: Vector2(180, 125),
          size: Vector2(44, 72),
          onMoved: (canvasPos, _) {
            final cylLeft = 42.0;
            final cylMaxW = (size.x - 130.0).clamp(100.0, 260.0);
            final frac = ((canvasPos.x - cylLeft) / cylMaxW).clamp(0.20, 1.0);
            final v = (12.0 + (frac - 0.20) / 0.80 * 43.0).clamp(12.0, 55.0);
            boyle.volumeCm3 = double.parse(v.toStringAsFixed(1));
            onParameterChangedByBench?.call('volume', boyle.volumeCm3);
            emitTelemetryNow();
          },
        );
        add(_primaryHandle!);
        break;

      case 'phys_archimedes':
        _primaryHandle = LabDraggableHandle(
          position: Vector2(150, 130),
          size: Vector2(56, 56),
          onMoved: (_, delta) {
            archimedes.immersionFraction =
                (archimedes.immersionFraction + delta.y / 85.0).clamp(0.0, 1.0);
            onParameterChangedByBench?.call(
              'immersion',
              (archimedes.immersionFraction * 100).roundToDouble(),
            );
            emitTelemetryNow();
          },
        );
        add(_primaryHandle!);
        break;
    }
    _syncHandlePositions();
  }

  Offset _pendulumPivot() {
    final w = size.x > 0 ? size.x : 340.0;
    final h = size.y > 0 ? size.y : 260.0;
    final topY = 26.0;
    final maxClampY = h * 0.44;
    // Higher clamp => longer string
    final frac = ((1.45 - pendulum.lengthM) / 1.20).clamp(0.0, 1.0);
    final clampY = topY + frac * (maxClampY - topY);
    return Offset(w * 0.50, clampY);
  }

  double _pendulumPixelLength() {
    final h = size.y > 0 ? size.y : 260.0;
    final pivot = _pendulumPivot();
    final available = (h - 48.0 - pivot.dy).clamp(55.0, 220.0);
    return (pendulum.lengthM / 1.45) * available + 26.0;
  }

  void _syncHandlePositions() {
    final w = size.x;
    final h = size.y;
    if (w <= 0 || h <= 0) return;

    switch (experimentId) {
      case 'phys_pendulum':
        final pivot = _pendulumPivot();
        final pxLen = _pendulumPixelLength();
        final bobX = pivot.dx + pxLen * math.sin(pendulum.theta);
        final bobY = pivot.dy + pxLen * math.cos(pendulum.theta);
        _primaryHandle?.position = Vector2(bobX, bobY);
        _secondaryHandle?.position = Vector2(w * 0.18, pivot.dy);
        _benchActionPad?.position = Vector2(w - 58, 48);
        break;
      case 'phys_hooke':
        final extPx = (hooke.currentExtensionM * 260.0).clamp(0.0, h * 0.48);
        _primaryHandle?.position = Vector2(w * 0.48, 72 + extPx);
        break;
      case 'phys_ohm':
        _benchActionPad?.position = Vector2(w * 0.50, h - 54);
        break;
      case 'phys_projectile':
        final origin = Offset(48, h - 36);
        final rad = projectile.angleRad;
        _primaryHandle?.position =
            Vector2(origin.dx + 44 * math.cos(rad), origin.dy - 44 * math.sin(rad));
        break;
      case 'phys_lens':
        final lensX = w * 0.50;
        final pxPerCm = (w * 0.42) / 60.0;
        _primaryHandle?.position =
            Vector2(lensX - lens.objectDistanceCm * pxPerCm, h * 0.50 - 18);
        break;
      case 'phys_snell':
        final center = Offset(w * 0.50, h * 0.50);
        final rad = snell.incidentAngleDeg * math.pi / 180.0;
        final r = math.min(w, h) * 0.36;
        _primaryHandle?.position =
            Vector2(center.dx - r * math.sin(rad), center.dy - r * math.cos(rad));
        break;
      case 'phys_boyle':
        final cylLeft = 42.0;
        final cylMaxW = (w - 130.0).clamp(100.0, 260.0);
        final frac = 0.20 + ((boyle.volumeCm3 - 12.0) / 43.0) * 0.80;
        _primaryHandle?.position = Vector2(cylLeft + cylMaxW * frac, h * 0.48);
        break;
      case 'phys_archimedes':
        final waterSurfaceY = h * 0.50;
        final blockY = waterSurfaceY - 30 + archimedes.immersionFraction * 58;
        _primaryHandle?.position = Vector2(w * 0.42, blockY);
        break;
    }
  }

  @override
  void setParameter(String key, double value) {
    switch (experimentId) {
      case 'phys_pendulum':
        if (key == 'length') pendulum.lengthM = value;
        if (key == 'mass') pendulum.massKg = value;
        if (key == 'gravity') pendulum.gravity = value;
        break;
      case 'phys_hooke':
        if (key == 'massG') hooke.massGrams = value;
        if (key == 'springK') hooke.springConstantK = value;
        break;
      case 'phys_ohm':
        if (key == 'voltage') ohm.voltageV = value;
        if (key == 'resistance') ohm.resistanceOhm = value;
        break;
      case 'phys_projectile':
        if (key == 'angle') projectile.launchAngleDeg = value;
        if (key == 'speed') projectile.initialSpeed = value;
        break;
      case 'phys_lens':
        if (key == 'u') lens.objectDistanceCm = value;
        if (key == 'f') lens.focalLengthCm = value;
        break;
      case 'phys_snell':
        if (key == 'angleI') snell.incidentAngleDeg = value;
        if (key == 'n2') {
          final idx = value.round();
          snell.refractiveIndexN2 = idx == 0 ? 1.33 : (idx == 1 ? 1.50 : 2.42);
        }
        break;
      case 'phys_boyle':
        if (key == 'volume') boyle.volumeCm3 = value;
        if (key == 'tempK') boyle.temperatureK = value;
        break;
      case 'phys_archimedes':
        if (key == 'immersion') archimedes.immersionFraction = (value / 100.0).clamp(0.0, 1.0);
        if (key == 'blockVolume') archimedes.blockVolumeCm3 = value;
        break;
    }
    _syncHandlePositions();
    emitTelemetryNow();
  }

  @override
  String get primaryActionLabel => switch (experimentId) {
        'phys_pendulum' => pendulum.stopwatchRunning ? 'Stop Timer' : 'Time 10 Swings',
        'phys_hooke' => 'Settle Spring',
        'phys_ohm' => ohm.switchClosed ? 'Open Switch' : 'Close Switch',
        'phys_projectile' => 'Launch',
        'phys_lens' => 'Focus Screen',
        'phys_snell' => 'Reset Ray',
        'phys_boyle' => 'Equalize Temp',
        'phys_archimedes' => archimedes.immersionFraction > 0.5 ? 'Lift Block' : 'Submerge',
        _ => 'Run',
      };

  @override
  String? get secondaryActionLabel =>
      experimentId == 'phys_pendulum' ? (_showVectors ? 'Hide Vectors' : 'Show Vectors') : null;

  @override
  void triggerSecondaryAction() {
    if (experimentId == 'phys_pendulum') {
      _showVectors = !_showVectors;
      emitTelemetryNow();
    }
  }

  @override
  void triggerPrimaryAction() {
    switch (experimentId) {
      case 'phys_pendulum':
        if (pendulum.stopwatchRunning) {
          pendulum.stopStopwatch();
        } else {
          if (pendulum.theta.abs() < 0.04 && pendulum.omega.abs() < 0.04) {
            pendulum.setAngleFromUser(12.0 * math.pi / 180.0);
          }
          pendulum.startStopwatch(resetCount: true);
        }
        break;
      case 'phys_hooke':
        hooke.currentExtensionM = hooke.equilibriumExtensionM;
        hooke.velocityM = 0;
        break;
      case 'phys_ohm':
        ohm.switchClosed = !ohm.switchClosed;
        break;
      case 'phys_projectile':
        projectile.launch();
        break;
      case 'phys_archimedes':
        archimedes.immersionFraction = archimedes.immersionFraction > 0.5 ? 0.0 : 1.0;
        onParameterChangedByBench?.call('immersion', archimedes.immersionFraction * 100);
        break;
      default:
        break;
    }
    emitTelemetryNow();
  }

  @override
  void resetSimulation() {
    switch (experimentId) {
      case 'phys_pendulum':
        pendulum.resetAll(angleDeg: 12.0);
        break;
      case 'phys_hooke':
        hooke.massGrams = 150.0;
        hooke.currentExtensionM = hooke.equilibriumExtensionM;
        hooke.velocityM = 0;
        break;
      case 'phys_ohm':
        ohm.switchClosed = true;
        break;
      case 'phys_projectile':
        projectile.reset();
        break;
      case 'phys_archimedes':
        archimedes.immersionFraction = 0.0;
        break;
      default:
        break;
    }
    _syncHandlePositions();
    emitTelemetryNow();
  }

  @override
  Map<String, double> captureMeasurement() => switch (experimentId) {
        'phys_pendulum' => pendulum.captureMeasurement(),
        'phys_hooke' => hooke.captureMeasurement(),
        'phys_ohm' => ohm.captureMeasurement(),
        'phys_projectile' => projectile.captureMeasurement(),
        'phys_lens' => lens.captureMeasurement(),
        'phys_snell' => snell.captureMeasurement(),
        'phys_boyle' => boyle.captureMeasurement(),
        'phys_archimedes' => archimedes.captureMeasurement(),
        _ => const {},
      };

  @override
  LabTelemetry buildTelemetry() {
    switch (experimentId) {
      case 'phys_pendulum':
        return LabTelemetry(
          metrics: [
            ('L', '${pendulum.lengthM.toStringAsFixed(2)} m'),
            ('θ', '${pendulum.angleDegrees.toStringAsFixed(1)}°'),
            ('Swings', '${pendulum.completedOscillations}/${pendulum.targetOscillations}'),
            ('t', '${pendulum.stopwatchSeconds.toStringAsFixed(2)} s'),
          ],
          statusText: pendulum.lastAutoPeriod != null
              ? 'Measured T = ${pendulum.lastAutoPeriod!.toStringAsFixed(3)} s (T² = ${(pendulum.lastAutoPeriod! * pendulum.lastAutoPeriod!).toStringAsFixed(3)} s²)'
              : 'Est. T = ${pendulum.exactPeriod.toStringAsFixed(3)} s • Drag bob or clamp',
          isRunning: pendulum.stopwatchRunning,
        );
      case 'phys_hooke':
        return LabTelemetry(
          metrics: [
            ('Mass', '${hooke.massGrams.toStringAsFixed(0)} g'),
            ('Force', '${hooke.forceN.toStringAsFixed(2)} N'),
            ('Ext e', '${hooke.equilibriumExtensionCm.toStringAsFixed(2)} cm'),
            ('E_p', '${hooke.elasticPotentialEnergyJ.toStringAsFixed(3)} J'),
          ],
          statusText: 'Pointer reading: ${hooke.totalLengthCm.toStringAsFixed(1)} cm (L₀ = 20.0 cm)',
        );
      case 'phys_ohm':
        return LabTelemetry(
          metrics: [
            ('V', '${(ohm.switchClosed ? ohm.voltageV : 0.0).toStringAsFixed(1)} V'),
            ('I', '${ohm.currentA.toStringAsFixed(2)} A'),
            ('R', '${ohm.resistanceOhm.toStringAsFixed(1)} Ω'),
            ('P', '${ohm.powerW.toStringAsFixed(2)} W'),
          ],
          statusText: ohm.switchClosed ? 'Circuit CLOSED — current flowing' : 'Circuit OPEN — tap switch to close',
          isRunning: ohm.switchClosed,
        );
      case 'phys_projectile':
        return LabTelemetry(
          metrics: [
            ('θ', '${projectile.launchAngleDeg.toStringAsFixed(0)}°'),
            ('Range', '${(projectile.landed ? projectile.x : projectile.theoreticalRange).toStringAsFixed(1)} m'),
            ('Hmax', '${projectile.theoreticalMaxHeight.toStringAsFixed(1)} m'),
            ('t', '${(projectile.launched ? projectile.flightTime : projectile.theoreticalFlightTime).toStringAsFixed(2)} s'),
          ],
          statusText: projectile.landed
              ? 'Landed at ${projectile.x.toStringAsFixed(2)} m — Record Trial!'
              : 'Drag launcher barrel to aim, then tap Launch',
          isRunning: projectile.launched && !projectile.landed,
        );
      case 'phys_lens':
        return LabTelemetry(
          metrics: [
            ('u', '${lens.objectDistanceCm.toStringAsFixed(1)} cm'),
            ('v', lens.isVirtual ? '${lens.imageDistanceCm.toStringAsFixed(1)} cm' : '${lens.imageDistanceCm.toStringAsFixed(1)} cm'),
            ('f', '${lens.focalLengthCm.toStringAsFixed(1)} cm'),
            ('Mag', '${lens.magnification.toStringAsFixed(2)}×'),
          ],
          statusText: lens.isVirtual
              ? 'Virtual, upright magnified image (u < f)'
              : 'Real, inverted image on screen (u > f)',
        );
      case 'phys_snell':
        return LabTelemetry(
          metrics: [
            ('i', '${snell.incidentAngleDeg.toStringAsFixed(1)}°'),
            ('r', '${snell.refractedAngleDeg.toStringAsFixed(1)}°'),
            ('sin i', snell.sinI.toStringAsFixed(3)),
            ('sin r', snell.sinR.toStringAsFixed(3)),
          ],
          statusText: 'Medium n₂ = ${snell.refractiveIndexN2.toStringAsFixed(2)} • Drag laser pointer',
        );
      case 'phys_boyle':
        return LabTelemetry(
          metrics: [
            ('V', '${boyle.volumeCm3.toStringAsFixed(1)} cm³'),
            ('P', '${boyle.pressureKpa.toStringAsFixed(1)} kPa'),
            ('T', '${boyle.temperatureK.toStringAsFixed(0)} K'),
            ('PV', boyle.pvProduct.toStringAsFixed(0)),
          ],
          statusText: 'Drag syringe piston left/right to test P ∝ 1/V',
        );
      case 'phys_archimedes':
        return LabTelemetry(
          metrics: [
            ('W_air', '${archimedes.weightInAirN.toStringAsFixed(2)} N'),
            ('W_app', '${archimedes.apparentWeightN.toStringAsFixed(2)} N'),
            ('Upthrust', '${archimedes.upthrustN.toStringAsFixed(2)} N'),
            ('V_disp', '${archimedes.displacedVolumeCm3.toStringAsFixed(0)} cm³'),
          ],
          statusText: 'Immersion ${(archimedes.immersionFraction * 100).round()}% • Drag block vertically',
        );
      default:
        return const LabTelemetry(metrics: []);
    }
  }

  @override
  void update(double dt) {
    final safeDt = dt.clamp(0.0, 0.05);
    _animTime += safeDt;

    switch (experimentId) {
      case 'phys_pendulum':
        if (!_draggingBob) {
          final doneTen = pendulum.step(safeDt);
          if (doneTen) {
            onAutoTrialCaptured?.call(
              pendulum.captureMeasurement(),
              'Timed 10 swings at L = ${pendulum.lengthM.toStringAsFixed(2)} m',
            );
          }
        }
        break;
      case 'phys_hooke':
        hooke.step(safeDt);
        break;
      case 'phys_projectile':
        projectile.step(safeDt);
        break;
      case 'phys_boyle':
        final speedScale = math.sqrt(boyle.temperatureK / 300.0) *
            (30.0 / boyle.volumeCm3).clamp(0.6, 2.2);
        for (final p in _gasParticles) {
          p.x += p.vx * safeDt * speedScale;
          p.y += p.vy * safeDt * speedScale;
          if (p.x < 0.05) {
            p.x = 0.05;
            p.vx = p.vx.abs();
          } else if (p.x > 0.95) {
            p.x = 0.95;
            p.vx = -p.vx.abs();
          }
          if (p.y < 0.08) {
            p.y = 0.08;
            p.vy = p.vy.abs();
          } else if (p.y > 0.92) {
            p.y = 0.92;
            p.vy = -p.vy.abs();
          }
        }
        break;
      default:
        break;
    }

    _syncHandlePositions();
    super.update(safeDt);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.x <= 0 || size.y <= 0) return;

    switch (experimentId) {
      case 'phys_pendulum':
        _renderPendulum(canvas);
        break;
      case 'phys_hooke':
        _renderHooke(canvas);
        break;
      case 'phys_ohm':
        _renderOhm(canvas);
        break;
      case 'phys_projectile':
        _renderProjectile(canvas);
        break;
      case 'phys_lens':
        _renderLens(canvas);
        break;
      case 'phys_snell':
        _renderSnell(canvas);
        break;
      case 'phys_boyle':
        _renderBoyle(canvas);
        break;
      case 'phys_archimedes':
        _renderArchimedes(canvas);
        break;
    }
  }

  // ── 1. FLAGSHIP REFERENCE: Simple Pendulum Workbench ──────────────────────
  void _renderPendulum(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final benchY = h - 22.0;
    final standX = w * 0.18;
    final pivot = _pendulumPivot();
    final pxLen = _pendulumPixelLength();
    final bobCenter = Offset(
      pivot.dx + pxLen * math.sin(pendulum.theta),
      pivot.dy + pxLen * math.cos(pendulum.theta),
    );

    // Retort stand & draggable clamp
    LabEquipmentArt.drawRetortStand(
      canvas,
      baseCenterX: standX,
      benchY: benchY,
      rodTopY: 16,
      clampY: pivot.dy,
      armEndX: pivot.dx,
      isDark: isDarkMode,
      clampActive: _draggingClamp,
    );

    // Vertical equilibrium fiducial dashed line
    final eqPaint = Paint()
      ..color = isDarkMode
          ? const Color(0xFF475569)
          : const Color(0xFF94A3B8)
      ..strokeWidth = 1.2;
    for (double y = pivot.dy + 6; y < benchY - 12; y += 8) {
      canvas.drawLine(Offset(pivot.dx, y), Offset(pivot.dx, y + 4), eqPaint);
    }

    // Protractor arc around pivot
    const arcR = 38.0;
    canvas.drawArc(
      Rect.fromCircle(center: pivot, radius: arcR),
      math.pi * 0.18,
      math.pi * 0.64,
      false,
      Paint()
        ..color = const Color(0xFF1A56DB).withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    // Shaded angle sector
    canvas.drawArc(
      Rect.fromCircle(center: pivot, radius: arcR),
      math.pi / 2 - pendulum.theta,
      pendulum.theta,
      true,
      Paint()..color = const Color(0xFF1A56DB).withValues(alpha: 0.14),
    );

    // Swept oscillation arc path
    canvas.drawArc(
      Rect.fromCircle(center: pivot, radius: pxLen),
      math.pi / 2 - pendulum.initialAngleRad.abs(),
      pendulum.initialAngleRad.abs() * 2,
      false,
      Paint()
        ..color = const Color(0xFFC9A227).withValues(alpha: 0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Pendulum string
    canvas.drawLine(
      pivot,
      bobCenter,
      Paint()
        ..color = isDarkMode ? const Color(0xFFE2E8F0) : const Color(0xFF1E293B)
        ..strokeWidth = 2.0,
    );
    // Split-cork suspension point
    canvas.drawCircle(pivot, 5, Paint()..color = const Color(0xFFC9A227));

    // Metallic brass pendulum bob (radius scales slightly with mass)
    final bobRadius = 11.0 + (pendulum.massKg * 14.0);
    final bobGradient = RadialGradient(
      center: const Alignment(-0.35, -0.35),
      colors: _draggingBob
          ? [const Color(0xFF60A5FA), const Color(0xFF1A56DB)]
          : [const Color(0xFFFDE68A), const Color(0xFFC9A227), const Color(0xFF854D0E)],
    );
    canvas.drawCircle(
      bobCenter,
      bobRadius,
      Paint()
        ..shader = bobGradient.createShader(
          Rect.fromCircle(center: bobCenter, radius: bobRadius),
        ),
    );
    canvas.drawCircle(
      bobCenter,
      bobRadius,
      Paint()
        ..color = _draggingBob ? const Color(0xFF1A56DB) : const Color(0xFF713F12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Optional live Physics force/velocity vectors
    if (_showVectors) {
      // Gravity mg downward (red)
      LabEquipmentArt.drawVectorArrow(
        canvas,
        bobCenter,
        Offset(bobCenter.dx, bobCenter.dy + 28 + pendulum.massKg * 26),
        color: const Color(0xFFDC2626),
      );
      // Tangential velocity vector (blue)
      final vMag = (pendulum.omega * pendulum.lengthM * 18.0).clamp(-44.0, 44.0);
      final tx = math.cos(pendulum.theta) * vMag;
      final ty = -math.sin(pendulum.theta) * vMag;
      LabEquipmentArt.drawVectorArrow(
        canvas,
        bobCenter,
        Offset(bobCenter.dx + tx, bobCenter.dy + ty),
        color: const Color(0xFF1A56DB),
      );
    }

    // On-bench interactive Digital Stopwatch card (top right)
    final swRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w - 58, 48), width: 96, height: 60),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      swRect,
      Paint()
        ..color = isDarkMode ? const Color(0xFF1E293B) : Colors.white,
    );
    canvas.drawRRect(
      swRect,
      Paint()
        ..color = pendulum.stopwatchRunning
            ? const Color(0xFF16A34A)
            : const Color(0xFF1A56DB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    drawCanvasLabel(
      canvas,
      pendulum.stopwatchRunning ? 'TIMING ${pendulum.completedOscillations}/10' : 'STOPWATCH',
      Offset(w - 58, 30),
      fontSize: 8.5,
      fontWeight: FontWeight.w800,
      color: pendulum.stopwatchRunning
          ? const Color(0xFF16A34A)
          : const Color(0xFF1A56DB),
      centered: true,
    );
    drawCanvasLabel(
      canvas,
      '${pendulum.stopwatchSeconds.toStringAsFixed(2)} s',
      Offset(w - 58, 47),
      fontSize: 13,
      fontWeight: FontWeight.w800,
      centered: true,
    );
    drawCanvasLabel(
      canvas,
      pendulum.stopwatchRunning ? 'Tap to stop' : 'Tap to start',
      Offset(w - 58, 64),
      fontSize: 8.5,
      color: isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
      centered: true,
    );

    // Length & angle annotations
    drawCanvasLabel(
      canvas,
      'L = ${pendulum.lengthM.toStringAsFixed(2)} m',
      Offset(standX + 10, pivot.dy - 16),
      fontSize: 10,
      fontWeight: FontWeight.w700,
      color: const Color(0xFF1A56DB),
    );
    drawCanvasLabel(
      canvas,
      'θ = ${pendulum.angleDegrees.toStringAsFixed(1)}°',
      Offset(pivot.dx + 14, pivot.dy + 16),
      fontSize: 10,
      color: isDarkMode ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
    );
  }

  // ── 2. Hooke's Law & Helical Spring ───────────────────────────────────────
  void _renderHooke(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final benchY = h - 22.0;
    final springX = w * 0.48;
    const topY = 30.0;
    final extPx = (hooke.currentExtensionM * 260.0).clamp(0.0, h * 0.48);
    final bottomY = 74.0 + extPx;

    LabEquipmentArt.drawRetortStand(
      canvas,
      baseCenterX: w * 0.22,
      benchY: benchY,
      rodTopY: 16,
      clampY: topY,
      armEndX: springX,
      isDark: isDarkMode,
    );

    LabEquipmentArt.drawVerticalRuler(
      canvas,
      x: w * 0.66,
      topY: 46,
      bottomY: benchY - 10,
      majorTicks: 5,
      isDark: isDarkMode,
      tickLabel: (i) => '${20 + i * 6} cm',
    );

    // Draw helical steel spring coils
    final springPath = Path()..moveTo(springX, topY);
    const coils = 12;
    final coilSpan = (bottomY - topY - 12) / coils;
    for (var i = 0; i < coils; i++) {
      final y1 = topY + 6 + i * coilSpan + coilSpan * 0.25;
      final y2 = topY + 6 + i * coilSpan + coilSpan * 0.75;
      springPath.lineTo(springX - 11, y1);
      springPath.lineTo(springX + 11, y2);
    }
    springPath.lineTo(springX, bottomY);
    canvas.drawPath(
      springPath,
      Paint()
        ..color = isDarkMode ? const Color(0xFFCBD5E1) : const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.1,
    );

    // Horizontal optical pointer pointing toward metre rule
    canvas.drawLine(
      Offset(springX, bottomY),
      Offset(w * 0.66, bottomY),
      Paint()
        ..color = const Color(0xFFDC2626)
        ..strokeWidth = 1.6,
    );

    // Slotted brass mass hanger
    final blocks = (hooke.massGrams / 100.0).ceil().clamp(1, 5);
    for (var i = 0; i < blocks; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(springX, bottomY + 12 + i * 11),
            width: 34,
            height: 9,
          ),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFFC9A227),
      );
    }
    drawCanvasLabel(
      canvas,
      '${hooke.massGrams.round()} g (${hooke.forceN.toStringAsFixed(2)} N)',
      Offset(springX, bottomY + 18 + blocks * 11),
      fontSize: 10,
      fontWeight: FontWeight.w700,
      centered: true,
    );
  }

  // ── 3. Ohm's Law & DC Circuit ─────────────────────────────────────────────
  void _renderOhm(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final loop = Rect.fromLTRB(w * 0.16, 40, w * 0.84, h - 54);
    final wirePaint = Paint()
      ..color = ohm.switchClosed
          ? const Color(0xFF1A56DB)
          : (isDarkMode ? const Color(0xFF475569) : const Color(0xFF94A3B8))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8;
    canvas.drawRect(loop, wirePaint);

    // Animated current charge dots moving along wire when closed
    if (ohm.switchClosed && ohm.currentA > 0) {
      final perimeter = 2 * (loop.width + loop.height);
      final speed = (ohm.currentA * 60.0).clamp(18.0, 220.0);
      const count = 14;
      for (var i = 0; i < count; i++) {
        final d = ((_animTime * speed) + (i * perimeter / count)) % perimeter;
        Offset pt;
        if (d < loop.width) {
          pt = Offset(loop.left + d, loop.top);
        } else if (d < loop.width + loop.height) {
          pt = Offset(loop.right, loop.top + (d - loop.width));
        } else if (d < 2 * loop.width + loop.height) {
          pt = Offset(loop.right - (d - loop.width - loop.height), loop.bottom);
        } else {
          pt = Offset(loop.left, loop.bottom - (d - 2 * loop.width - loop.height));
        }
        canvas.drawCircle(pt, 3.3, Paint()..color = const Color(0xFFFACC15));
      }
    }

    // DC Battery symbol on left
    final batY = loop.center.dy;
    canvas.drawRect(
      Rect.fromCenter(center: Offset(loop.left, batY), width: 22, height: 34),
      Paint()..color = backgroundColor(),
    );
    canvas.drawLine(Offset(loop.left - 12, batY - 8), Offset(loop.left + 12, batY - 8),
        Paint()..color = const Color(0xFFDC2626)..strokeWidth = 3);
    canvas.drawLine(Offset(loop.left - 7, batY + 8), Offset(loop.left + 7, batY + 8),
        Paint()..color = const Color(0xFF1E293B)..strokeWidth = 4);
    drawCanvasLabel(
      canvas,
      '${ohm.voltageV.toStringAsFixed(1)} V',
      Offset(loop.left - 34, batY - 6),
      fontSize: 10,
      fontWeight: FontWeight.w700,
    );

    // Resistor & glowing indicator bulb at top centre
    final topMid = Offset(loop.center.dx, loop.top);
    if (ohm.switchClosed) {
      canvas.drawCircle(
        topMid,
        14 + ohm.bulbBrightness * 14,
        Paint()..color = const Color(0xFFFACC15).withValues(alpha: 0.25 + ohm.bulbBrightness * 0.45),
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: topMid, width: 58, height: 22),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFFD97706),
    );
    drawCanvasLabel(
      canvas,
      '${ohm.resistanceOhm.toStringAsFixed(0)} Ω',
      topMid,
      fontSize: 10,
      fontWeight: FontWeight.w800,
      color: Colors.white,
      centered: true,
    );

    // Ammeter (right side) & Voltmeter (centre parallel)
    LabEquipmentArt.drawAnalogMeter(
      canvas,
      center: Offset(loop.right, loop.center.dy),
      radius: 24,
      symbol: 'A',
      readingText: '${ohm.currentA.toStringAsFixed(2)} A',
      fraction: (ohm.currentA / 2.5).clamp(0.0, 1.0),
      accent: const Color(0xFF16A34A),
      isDark: isDarkMode,
    );
    LabEquipmentArt.drawAnalogMeter(
      canvas,
      center: Offset(loop.center.dx, loop.center.dy + 4),
      radius: 24,
      symbol: 'V',
      readingText: '${(ohm.switchClosed ? ohm.voltageV : 0).toStringAsFixed(1)} V',
      fraction: ((ohm.switchClosed ? ohm.voltageV : 0) / 12.0).clamp(0.0, 1.0),
      accent: const Color(0xFF1A56DB),
      isDark: isDarkMode,
    );

    // Interactive Switch along bottom wire
    final swCenter = Offset(loop.center.dx, loop.bottom);
    canvas.drawRect(
      Rect.fromCenter(center: swCenter, width: 54, height: 18),
      Paint()..color = backgroundColor(),
    );
    canvas.drawCircle(Offset(swCenter.dx - 20, swCenter.dy), 4, Paint()..color = const Color(0xFF1A56DB));
    canvas.drawCircle(Offset(swCenter.dx + 20, swCenter.dy), 4, Paint()..color = const Color(0xFF1A56DB));
    canvas.drawLine(
      Offset(swCenter.dx - 20, swCenter.dy),
      ohm.switchClosed ? Offset(swCenter.dx + 20, swCenter.dy) : Offset(swCenter.dx + 14, swCenter.dy - 18),
      Paint()
        ..color = ohm.switchClosed ? const Color(0xFF16A34A) : const Color(0xFFDC2626)
        ..strokeWidth = 3.0,
    );
    drawCanvasLabel(
      canvas,
      ohm.switchClosed ? 'SWITCH ON (Tap)' : 'SWITCH OFF (Tap)',
      Offset(swCenter.dx, swCenter.dy + 16),
      fontSize: 9.5,
      fontWeight: FontWeight.w700,
      centered: true,
    );
  }

  // ── 4. Projectile Motion Bench ────────────────────────────────────────────
  void _renderProjectile(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final origin = Offset(42, h - 32);
    final maxRangeM = math.max(50.0, projectile.theoreticalRange * 1.15);
    final scaleX = (w - 68) / maxRangeM;
    final scaleY = (h - 70) / math.max(25.0, projectile.theoreticalMaxHeight * 1.35);
    final scale = math.min(scaleX, scaleY);

    // Cannon barrel
    final rad = projectile.angleRad;
    final tip = Offset(origin.dx + 36 * math.cos(rad), origin.dy - 36 * math.sin(rad));
    canvas.drawLine(
      origin,
      tip,
      Paint()
        ..color = const Color(0xFF1A56DB)
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(origin, 10, Paint()..color = const Color(0xFF334155));

    // Theoretical dotted parabola preview
    for (double frac = 0.05; frac <= 1.0; frac += 0.05) {
      final t = projectile.theoreticalFlightTime * frac;
      final px = origin.dx + projectile.initialSpeed * math.cos(rad) * t * scale;
      final py = origin.dy -
          (projectile.initialSpeed * math.sin(rad) * t - 0.5 * projectile.gravity * t * t) *
              scale;
      canvas.drawCircle(
        Offset(px, py),
        2.0,
        Paint()..color = const Color(0xFF94A3B8).withValues(alpha: 0.6),
      );
    }

    // Active launched trajectory trail
    if (projectile.trail.length > 1) {
      final path = Path();
      for (var i = 0; i < projectile.trail.length; i++) {
        final pt = projectile.trail[i];
        final px = origin.dx + pt.$1 * scale;
        final py = origin.dy - pt.$2 * scale;
        if (i == 0) {
          path.moveTo(px, py);
        } else {
          path.lineTo(px, py);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFFEA580C)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
    }

    // Projectile steel sphere
    final ballPos = projectile.launched
        ? Offset(origin.dx + projectile.x * scale, origin.dy - projectile.y * scale)
        : tip;
    canvas.drawCircle(ballPos, 6.5, Paint()..color = const Color(0xFFDC2626));

    // Ground distance ticks
    for (double m = 0; m <= maxRangeM; m += 20) {
      final gx = origin.dx + m * scale;
      if (gx > w - 16) break;
      canvas.drawLine(Offset(gx, origin.dy), Offset(gx, origin.dy + 6),
          Paint()..color = const Color(0xFF64748B));
      drawCanvasLabel(canvas, '${m.round()}m', Offset(gx, origin.dy + 13),
          fontSize: 8.5, centered: true);
    }
  }

  // ── 5. Thin Convex Lens Optics Bench ──────────────────────────────────────
  void _renderLens(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final axisY = h * 0.52;
    final lensX = w * 0.50;
    final pxPerCm = (w * 0.42) / 60.0;

    // Principal optical axis
    canvas.drawLine(
      Offset(12, axisY),
      Offset(w - 12, axisY),
      Paint()
        ..color = isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8)
        ..strokeWidth = 1.4,
    );

    // Focal points F and 2F
    for (final mult in [-2, -1, 1, 2]) {
      final fx = lensX + mult * lens.focalLengthCm * pxPerCm;
      if (fx > 16 && fx < w - 16) {
        canvas.drawCircle(Offset(fx, axisY), 3.5, Paint()..color = const Color(0xFFC9A227));
        drawCanvasLabel(
          canvas,
          mult.abs() == 1 ? 'F' : '2F',
          Offset(fx, axisY + 12),
          fontSize: 9,
          centered: true,
        );
      }
    }

    // Biconvex glass lens
    final lensPath = Path()
      ..moveTo(lensX, axisY - 62)
      ..quadraticBezierTo(lensX + 16, axisY, lensX, axisY + 62)
      ..quadraticBezierTo(lensX - 16, axisY, lensX, axisY - 62);
    canvas.drawPath(lensPath, Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.28));
    canvas.drawPath(
      lensPath,
      Paint()
        ..color = const Color(0xFF0284C7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Object arrow (draggable)
    final objX = (lensX - lens.objectDistanceCm * pxPerCm).clamp(18.0, lensX - 14);
    const objH = 38.0;
    final objTip = Offset(objX, axisY - objH);
    LabEquipmentArt.drawVectorArrow(
      canvas,
      Offset(objX, axisY),
      objTip,
      color: const Color(0xFF16A34A),
      strokeWidth: 3.0,
    );
    drawCanvasLabel(canvas, 'Object', Offset(objX, axisY + 18), fontSize: 9.5, centered: true);

    // Image arrow
    final rawImgX = lensX + lens.imageDistanceCm * pxPerCm;
    final imgX = rawImgX.clamp(18.0, w - 18.0);
    final imgH = (objH * lens.magnification).clamp(-76.0, 76.0);
    final imgTip = Offset(imgX, axisY - imgH);
    LabEquipmentArt.drawVectorArrow(
      canvas,
      Offset(imgX, axisY),
      imgTip,
      color: lens.isVirtual ? const Color(0xFF7C3AED) : const Color(0xFFDC2626),
      strokeWidth: 2.8,
    );
    drawCanvasLabel(
      canvas,
      lens.isVirtual ? 'Virtual Image' : 'Real Image',
      Offset(imgX, axisY + (imgH < 0 ? -imgH + 14 : 18)),
      fontSize: 9.5,
      centered: true,
    );

    // Principal Rays (1: parallel -> F, 2: through optical centre)
    final rayPaint = Paint()
      ..color = const Color(0xFFF59E0B).withValues(alpha: 0.85)
      ..strokeWidth = 1.6;
    canvas.drawLine(objTip, Offset(lensX, objTip.dy), rayPaint);
    canvas.drawLine(Offset(lensX, objTip.dy), imgTip, rayPaint);
    canvas.drawLine(objTip, Offset(lensX, axisY), rayPaint);
    canvas.drawLine(Offset(lensX, axisY), imgTip, rayPaint);
  }

  // ── 6. Snell's Law & Refraction Bench ─────────────────────────────────────
  void _renderSnell(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final cx = w * 0.50;
    final cy = h * 0.50;
    final r = math.min(w, h) * 0.38;

    // Lower denser medium block
    final mediumColor = snell.refractiveIndexN2 > 2.0
        ? const Color(0xFF7C3AED)
        : (snell.refractiveIndexN2 > 1.4 ? const Color(0xFF0284C7) : const Color(0xFF0EA5E9));
    canvas.drawRect(
      Rect.fromLTRB(0, cy, w, h - 22),
      Paint()..color = mediumColor.withValues(alpha: 0.16),
    );
    canvas.drawLine(
      Offset(0, cy),
      Offset(w, cy),
      Paint()..color = mediumColor..strokeWidth = 1.8,
    );

    // Normal line & protractor circle
    for (double y = cy - r - 10; y < cy + r + 10; y += 8) {
      canvas.drawLine(Offset(cx, y), Offset(cx, y + 4),
          Paint()..color = const Color(0xFF94A3B8)..strokeWidth = 1.2);
    }
    canvas.drawCircle(
      Offset(cx, cy),
      r,
      Paint()
        ..color = const Color(0xFF94A3B8).withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Incident ray
    final radI = snell.incidentAngleDeg * math.pi / 180.0;
    final src = Offset(cx - r * math.sin(radI), cy - r * math.cos(radI));
    LabEquipmentArt.drawVectorArrow(canvas, src, Offset(cx, cy),
        color: const Color(0xFFDC2626), strokeWidth: 2.8);
    canvas.drawCircle(src, 8, Paint()..color = const Color(0xFF1E293B));
    canvas.drawCircle(src, 4, Paint()..color = const Color(0xFFDC2626));

    // Weak reflected ray
    final refl = Offset(cx + r * math.sin(radI), cy - r * math.cos(radI));
    canvas.drawLine(
      Offset(cx, cy),
      refl,
      Paint()..color = const Color(0xFFDC2626).withValues(alpha: 0.30)..strokeWidth = 1.5,
    );

    // Refracted ray
    final radR = snell.refractedAngleDeg * math.pi / 180.0;
    final refr = Offset(cx + r * math.sin(radR), cy + r * math.cos(radR));
    LabEquipmentArt.drawVectorArrow(canvas, Offset(cx, cy), refr,
        color: const Color(0xFFEA580C), strokeWidth: 2.8);

    drawCanvasLabel(canvas, 'Air (n₁ = 1.00)', Offset(14, 16), fontSize: 10);
    drawCanvasLabel(
      canvas,
      'Medium (n₂ = ${snell.refractiveIndexN2.toStringAsFixed(2)})',
      Offset(14, cy + 12),
      fontSize: 10,
      color: mediumColor,
    );
  }

  // ── 7. Boyle's Law Gas Syringe & Kinetic Particles ────────────────────────
  void _renderBoyle(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    const cylLeft = 42.0;
    final cylMaxW = (w - 130.0).clamp(100.0, 260.0);
    final cylTop = h * 0.28;
    const cylH = 88.0;
    final frac = 0.20 + ((boyle.volumeCm3 - 12.0) / 43.0) * 0.80;
    final pistonX = cylLeft + cylMaxW * frac;

    // Glass syringe barrel
    final barrel = Rect.fromLTWH(cylLeft, cylTop, cylMaxW + 10, cylH);
    canvas.drawRect(
      barrel,
      Paint()..color = isDarkMode ? const Color(0xFF1E293B) : Colors.white,
    );
    // Compressed gas tint
    canvas.drawRect(
      Rect.fromLTRB(cylLeft, cylTop, pistonX, cylTop + cylH),
      Paint()..color = const Color(0xFF1A56DB).withValues(alpha: 0.10 + (1.0 - frac) * 0.22),
    );

    // Animated kinetic gas molecules
    for (final p in _gasParticles) {
      final px = cylLeft + 6 + p.x * (pistonX - cylLeft - 12);
      final py = cylTop + 6 + p.y * (cylH - 12);
      canvas.drawCircle(Offset(px, py), 3.2, Paint()..color = const Color(0xFF1A56DB));
    }

    canvas.drawRect(
      barrel,
      Paint()
        ..color = isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    // Draggable rubber piston head + plunger shaft
    canvas.drawRect(
      Rect.fromLTWH(pistonX - 6, cylTop + 2, 12, cylH - 4),
      Paint()..color = const Color(0xFF334155),
    );
    canvas.drawLine(
      Offset(pistonX + 6, cylTop + cylH / 2),
      Offset(pistonX + 38, cylTop + cylH / 2),
      Paint()..color = const Color(0xFF64748B)..strokeWidth = 6,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(pistonX + 42, cylTop + cylH / 2), width: 10, height: 42),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF1A56DB),
    );

    // Pressure gauge on right
    LabEquipmentArt.drawAnalogMeter(
      canvas,
      center: Offset(w - 44, h * 0.44),
      radius: 26,
      symbol: 'P',
      readingText: '${boyle.pressureKpa.toStringAsFixed(0)} kPa',
      fraction: (boyle.pressureKpa / 260.0).clamp(0.0, 1.0),
      accent: const Color(0xFFEA580C),
      isDark: isDarkMode,
    );
  }

  // ── 8. Archimedes' Principle & Eureka Overflow Can ────────────────────────
  void _renderArchimedes(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final benchY = h - 22.0;
    final canX = w * 0.42;
    final waterTop = h * 0.50;

    // Eureka overflow can
    final canRect = Rect.fromLTRB(canX - 42, waterTop - 16, canX + 42, benchY);
    canvas.drawRect(
      Rect.fromLTRB(canRect.left + 2, waterTop, canRect.right - 2, benchY - 2),
      Paint()..color = const Color(0xFF0EA5E9).withValues(alpha: 0.35),
    );
    canvas.drawRect(
      canRect,
      Paint()
        ..color = isDarkMode ? const Color(0xFFCBD5E1) : const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    // Overflow spout
    canvas.drawLine(
      Offset(canRect.right, waterTop),
      Offset(canRect.right + 28, waterTop + 14),
      Paint()..color = const Color(0xFF64748B)..strokeWidth = 4,
    );

    // Catch measuring cylinder showing displaced volume
    final cylX = canRect.right + 44;
    final cylRect = Rect.fromLTRB(cylX - 18, waterTop + 18, cylX + 18, benchY);
    final fillH = (cylRect.height - 6) * (archimedes.displacedVolumeCm3 / 120.0).clamp(0.0, 0.95);
    if (fillH > 1) {
      canvas.drawRect(
        Rect.fromLTRB(cylRect.left + 2, benchY - fillH, cylRect.right - 2, benchY - 2),
        Paint()..color = const Color(0xFF0284C7).withValues(alpha: 0.55),
      );
    }
    canvas.drawRect(
      cylRect,
      Paint()
        ..color = isDarkMode ? const Color(0xFFCBD5E1) : const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    drawCanvasLabel(
      canvas,
      '${archimedes.displacedVolumeCm3.round()} cm³',
      Offset(cylX, waterTop + 6),
      fontSize: 9.5,
      centered: true,
    );

    // Spring balance at top + suspended draggable metal block
    final blockY = waterTop - 30 + archimedes.immersionFraction * 58;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(canX, 34), width: 68, height: 32),
        const Radius.circular(8),
      ),
      Paint()..color = isDarkMode ? const Color(0xFF1E293B) : Colors.white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(canX, 34), width: 68, height: 32),
        const Radius.circular(8),
      ),
      Paint()
        ..color = const Color(0xFF1A56DB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    drawCanvasLabel(
      canvas,
      '${archimedes.apparentWeightN.toStringAsFixed(2)} N',
      Offset(canX, 34),
      fontSize: 11,
      fontWeight: FontWeight.w800,
      color: const Color(0xFF1A56DB),
      centered: true,
    );
    canvas.drawLine(
      Offset(canX, 50),
      Offset(canX, blockY - 18),
      Paint()..color = const Color(0xFF64748B)..strokeWidth = 1.8,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(canX, blockY), width: 38, height: 36),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF64748B),
    );
    drawCanvasLabel(
      canvas,
      'Al',
      Offset(canX, blockY),
      fontSize: 11,
      fontWeight: FontWeight.w800,
      color: Colors.white,
      centered: true,
    );
  }
}

class _GasParticle {
  double x, y, vx, vy;
  _GasParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
  });
}
