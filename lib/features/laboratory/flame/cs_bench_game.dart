// lib/features/laboratory/flame/cs_bench_game.dart
// Reusable Flame Computer Science Workbench hosting 5 interactive offline labs:
// Digital Logic Gates & Half-Adder, Sorting Visualizer, Binary Search,
// Fetch-Decode-Execute CPU, and 8-Bit Binary/ALU.

import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../engines/cs_lab_engine.dart';
import '../models/lab_models.dart';
import 'lab_bench_game.dart';
import 'reusable_equipment.dart';

class CsBenchGame extends LabBenchGame {
  final LogicGateSimulation logic = LogicGateSimulation();
  final SortingSimulation sorting = SortingSimulation();
  final SearchAlgorithmSimulation search = SearchAlgorithmSimulation();
  final CpuSimulatorEngine cpu = CpuSimulatorEngine();
  final BinaryAluSimulation alu = BinaryAluSimulation();

  final List<LabTapPad> _pads = [];
  bool _sortPlaying = false;
  double _sortStepAccum = 0;
  double _animTime = 0;

  CsBenchGame({
    required super.experimentId,
    required super.isDarkMode,
    super.onTelemetry,
    super.onParameterChangedByBench,
    super.onAutoTrialCaptured,
  });

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _rebuildInteractivePads();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _syncPadPositions();
  }

  void _rebuildInteractivePads() {
    for (final p in _pads) {
      p.removeFromParent();
    }
    _pads.clear();

    if (experimentId == 'cs_logic_gates') {
      // Switch A and Switch B
      _pads.add(LabTapPad(
        position: Vector2(60, 80),
        size: Vector2(56, 44),
        onTapped: () {
          logic.inputA = !logic.inputA;
          emitTelemetryNow();
        },
      ));
      _pads.add(LabTapPad(
        position: Vector2(60, 150),
        size: Vector2(56, 44),
        onTapped: () {
          logic.inputB = !logic.inputB;
          emitTelemetryNow();
        },
      ));
    } else if (experimentId == 'cs_binary_alu') {
      // 8 tappable bit LEDs for Register A + 8 for Register B
      for (var bit = 7; bit >= 0; bit--) {
        final b = bit;
        _pads.add(LabTapPad(
          position: Vector2.zero(),
          size: Vector2(30, 32),
          onTapped: () {
            alu.toggleBitA(b);
            onParameterChangedByBench?.call('valA', alu.valueA.toDouble());
            emitTelemetryNow();
          },
        ));
      }
      for (var bit = 7; bit >= 0; bit--) {
        final b = bit;
        _pads.add(LabTapPad(
          position: Vector2.zero(),
          size: Vector2(30, 32),
          onTapped: () {
            alu.toggleBitB(b);
            onParameterChangedByBench?.call('valB', alu.valueB.toDouble());
            emitTelemetryNow();
          },
        ));
      }
    } else {
      // Tap anywhere on bench triggers primary step/play action
      _pads.add(LabTapPad(
        position: Vector2(160, 110),
        size: Vector2(260, 180),
        onTapped: triggerPrimaryAction,
      ));
    }
    addAll(_pads);
    _syncPadPositions();
  }

  void _syncPadPositions() {
    final w = size.x;
    final h = size.y;
    if (w <= 0 || h <= 0 || _pads.isEmpty) return;

    if (experimentId == 'cs_logic_gates' && _pads.length >= 2) {
      _pads[0].position = Vector2(w * 0.16, h * 0.34);
      _pads[1].position = Vector2(w * 0.16, h * 0.62);
    } else if (experimentId == 'cs_binary_alu' && _pads.length >= 16) {
      final startX = w * 0.15;
      final stepX = (w * 0.72) / 7.0;
      for (var i = 0; i < 8; i++) {
        _pads[i].position = Vector2(startX + i * stepX, h * 0.30);
        _pads[8 + i].position = Vector2(startX + i * stepX, h * 0.52);
      }
    } else {
      _pads.first.position = Vector2(w * 0.50, h * 0.48);
    }
  }

  @override
  void setParameter(String key, double value) {
    switch (experimentId) {
      case 'cs_logic_gates':
        if (key == 'gate') {
          logic.gateType = LogicGateType.values[
              value.round().clamp(0, LogicGateType.values.length - 1)];
        }
        break;
      case 'cs_sorting':
        if (key == 'algo') {
          sorting.algorithm = SortAlgorithmType.values[
              value.round().clamp(0, SortAlgorithmType.values.length - 1)];
          _sortPlaying = false;
          sorting.regenerate();
        }
        if (key == 'size') {
          sorting.arraySize = value.round();
          _sortPlaying = false;
          sorting.regenerate();
        }
        break;
      case 'cs_search':
        if (key == 'size') {
          search.arraySize = value.round();
          search.reset();
        }
        if (key == 'targetPct') {
          search.targetIndex = ((value / 100.0) * (search.arraySize - 1)).round();
          search.reset();
        }
        break;
      case 'cs_cpu_cycle':
        if (key == 'opA') {
          cpu.operandA = value.round();
          cpu.reset();
        }
        if (key == 'opB') {
          cpu.operandB = value.round();
          cpu.reset();
        }
        break;
      case 'cs_binary_alu':
        if (key == 'aluOp') alu.opIndex = value.round();
        if (key == 'valA') alu.valueA = value.round() & 0xFF;
        if (key == 'valB') alu.valueB = value.round() & 0xFF;
        break;
    }
    emitTelemetryNow();
  }

  @override
  String get primaryActionLabel => switch (experimentId) {
        'cs_logic_gates' => 'Cycle Inputs',
        'cs_sorting' => _sortPlaying ? 'Pause Sort' : 'Run Sort',
        'cs_search' => search.found ? 'Restart Search' : 'Step Probe',
        'cs_cpu_cycle' => cpu.halted ? 'Restart CPU' : 'Step ${cpu.phaseName}',
        'cs_binary_alu' => 'Cycle ALU Op',
        _ => 'Run',
      };

  @override
  void triggerPrimaryAction() {
    switch (experimentId) {
      case 'cs_logic_gates':
        final state = (logic.inputA ? 2 : 0) + (logic.inputB ? 1 : 0);
        final next = (state + 1) % 4;
        logic.inputA = (next & 2) != 0;
        logic.inputB = (next & 1) != 0;
        break;
      case 'cs_sorting':
        if (sorting.isComplete) {
          sorting.currentStepIndex = 0;
          _sortPlaying = true;
        } else {
          _sortPlaying = !_sortPlaying;
        }
        break;
      case 'cs_search':
        if (search.found) {
          search.reset();
        } else {
          search.stepBinary();
        }
        break;
      case 'cs_cpu_cycle':
        if (cpu.halted) {
          cpu.reset();
        } else {
          cpu.stepCycle();
        }
        break;
      case 'cs_binary_alu':
        alu.opIndex = (alu.opIndex + 1) % 4;
        onParameterChangedByBench?.call('aluOp', alu.opIndex.toDouble());
        break;
    }
    emitTelemetryNow();
  }

  @override
  void resetSimulation() {
    _sortPlaying = false;
    sorting.regenerate();
    search.reset();
    cpu.reset();
    logic.inputA = false;
    logic.inputB = false;
    emitTelemetryNow();
  }

  @override
  Map<String, double> captureMeasurement() => switch (experimentId) {
        'cs_logic_gates' => logic.captureMeasurement(),
        'cs_sorting' => sorting.captureMeasurement(),
        'cs_search' => search.captureMeasurement(),
        'cs_cpu_cycle' => cpu.captureMeasurement(),
        'cs_binary_alu' => alu.captureMeasurement(),
        _ => const {},
      };

  @override
  LabTelemetry buildTelemetry() {
    switch (experimentId) {
      case 'cs_logic_gates':
        return LabTelemetry(
          metrics: [
            ('A', logic.inputA ? '1' : '0'),
            ('B', logic.inputB ? '1' : '0'),
            ('Q', logic.outputQ ? '1' : '0'),
            if (logic.gateType == LogicGateType.halfAdder)
              ('Carry', logic.carryOut ? '1' : '0'),
          ],
          statusText: '${logic.gateName}: ${logic.booleanFormula} • Tap A or B on board',
        );
      case 'cs_sorting':
        final cur = sorting.current;
        return LabTelemetry(
          metrics: [
            ('N', '${sorting.arraySize}'),
            ('Comps', '${cur.comparisons}'),
            ('Swaps', '${cur.swaps}'),
          ],
          statusText: sorting.isComplete
              ? '${sorting.algorithmName} COMPLETE — Record Trial!'
              : sorting.algorithmName,
          isRunning: _sortPlaying,
        );
      case 'cs_search':
        return LabTelemetry(
          metrics: [
            ('Target', '${search.targetValue}'),
            ('Probes', '${search.binaryProbes}'),
            ('Max', '${search.theoreticalMaxBinary.round()}'),
          ],
          statusText: search.found
              ? 'Found at index ${search.mid} in ${search.binaryProbes} probes (Linear: ${search.linearProbes})'
              : 'Range [${search.low} .. ${search.high}] • Mid = ${search.mid}',
        );
      case 'cs_cpu_cycle':
        return LabTelemetry(
          metrics: [
            ('Phase', cpu.halted ? 'HALTED' : cpu.phaseName),
            ('PC', '${cpu.pc}'),
            ('CIR', cpu.cir),
            ('ACC', '${cpu.acc}'),
          ],
          statusText: 'RAM[6] Output = ${cpu.ramData[2]} • Tap Step to trace bus',
        );
      case 'cs_binary_alu':
        return LabTelemetry(
          metrics: [
            ('A', '${alu.valueA} (${alu.toHex2(alu.valueA)})'),
            ('B', '${alu.valueB} (${alu.toHex2(alu.valueB)})'),
            ('Out', '${alu.result} (${alu.toHex2(alu.result)})'),
          ],
          statusText: '${alu.opName} • Tap any bit LED directly to flip 0 ↔ 1',
        );
      default:
        return const LabTelemetry(metrics: []);
    }
  }

  @override
  void update(double dt) {
    final safeDt = dt.clamp(0.0, 0.05);
    _animTime += safeDt;
    if (experimentId == 'cs_sorting' && _sortPlaying) {
      _sortStepAccum += safeDt;
      if (_sortStepAccum >= 0.08) {
        _sortStepAccum = 0;
        if (!sorting.advanceStep()) {
          _sortPlaying = false;
        }
      }
    }
    super.update(safeDt);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.x <= 0 || size.y <= 0) return;
    switch (experimentId) {
      case 'cs_logic_gates':
        _renderLogicGates(canvas);
        break;
      case 'cs_sorting':
        _renderSorting(canvas);
        break;
      case 'cs_search':
        _renderSearch(canvas);
        break;
      case 'cs_cpu_cycle':
        _renderCpu(canvas);
        break;
      case 'cs_binary_alu':
        _renderBinaryAlu(canvas);
        break;
    }
  }

  void _renderLogicGates(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final aPos = Offset(w * 0.16, h * 0.34);
    final bPos = Offset(w * 0.16, h * 0.62);
    final gateCenter = Offset(w * 0.50, h * 0.48);
    final outPos = Offset(w * 0.84, logic.gateType == LogicGateType.halfAdder ? h * 0.38 : h * 0.48);

    void drawWire(Offset p1, Offset p2, bool high) {
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = high ? const Color(0xFF16A34A) : const Color(0xFF64748B)
          ..strokeWidth = high ? 3.2 : 2.0,
      );
      if (high) {
        final pulse = (_animTime * 1.4) % 1.0;
        final px = p1.dx + (p2.dx - p1.dx) * pulse;
        final py = p1.dy + (p2.dy - p1.dy) * pulse;
        canvas.drawCircle(Offset(px, py), 4.0, Paint()..color = const Color(0xFF4ADE80));
      }
    }

    drawWire(aPos, Offset(gateCenter.dx - 38, aPos.dy), logic.inputA);
    drawWire(bPos, Offset(gateCenter.dx - 38, bPos.dy), logic.inputB);
    drawWire(Offset(gateCenter.dx + 38, outPos.dy), outPos, logic.outputQ);

    if (logic.gateType == LogicGateType.halfAdder) {
      final carryPos = Offset(w * 0.84, h * 0.60);
      drawWire(Offset(gateCenter.dx + 38, carryPos.dy), carryPos, logic.carryOut);
      _drawLed(canvas, carryPos, logic.carryOut, 'C');
    }

    // Input Toggle Switches
    _drawSwitch(canvas, aPos, 'A', logic.inputA);
    _drawSwitch(canvas, bPos, 'B', logic.inputB);

    // Central Logic IC Gate Housing
    final gateRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: gateCenter, width: 84, height: 80),
      const Radius.circular(14),
    );
    canvas.drawRRect(gateRect, Paint()..color = isDarkMode ? const Color(0xFF1E293B) : Colors.white);
    canvas.drawRRect(
      gateRect,
      Paint()..color = const Color(0xFF1A56DB)..style = PaintingStyle.stroke..strokeWidth = 2.2,
    );
    drawCanvasLabel(
      canvas,
      logic.gateName,
      gateCenter,
      fontSize: 12,
      fontWeight: FontWeight.w800,
      color: const Color(0xFF1A56DB),
      centered: true,
    );

    _drawLed(canvas, outPos, logic.outputQ,
        logic.gateType == LogicGateType.halfAdder ? 'S' : 'Q');
  }

  void _drawSwitch(Canvas canvas, Offset center, String name, bool on) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: 48, height: 34),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      rect,
      Paint()..color = on ? const Color(0xFF16A34A) : const Color(0xFF334155),
    );
    drawCanvasLabel(
      canvas,
      '$name=${on ? 1 : 0}',
      center,
      fontSize: 11.5,
      fontWeight: FontWeight.w800,
      color: Colors.white,
      centered: true,
    );
  }

  void _drawLed(Canvas canvas, Offset center, bool on, String label) {
    if (on) {
      canvas.drawCircle(
        center,
        22,
        Paint()..color = const Color(0xFF22C55E).withValues(alpha: 0.25),
      );
    }
    canvas.drawCircle(
      center,
      14,
      Paint()..color = on ? const Color(0xFF22C55E) : const Color(0xFF475569),
    );
    drawCanvasLabel(
      canvas,
      '$label=${on ? 1 : 0}',
      Offset(center.dx, center.dy + 22),
      fontSize: 10,
      fontWeight: FontWeight.w800,
      centered: true,
    );
  }

  void _renderSorting(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final benchY = h - 26.0;
    final snap = sorting.current;
    final vals = snap.values;
    if (vals.isEmpty) return;

    const padX = 16.0;
    final barGap = 4.0;
    final barW = ((w - padX * 2 - barGap * (vals.length - 1)) / vals.length).clamp(4.0, 28.0);
    final maxBarH = h - 68.0;

    for (var i = 0; i < vals.length; i++) {
      final bh = (vals[i] / 100.0) * maxBarH;
      final bx = padX + i * (barW + barGap);
      Color color = const Color(0xFF1A56DB);
      if (sorting.isComplete) {
        color = const Color(0xFF16A34A);
      } else if (i == snap.highlightA || i == snap.highlightB) {
        color = const Color(0xFFEA580C);
      }
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(bx, benchY - bh, barW, bh),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        ),
        Paint()..color = color,
      );
    }
  }

  void _renderSearch(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final n = search.sortedArray.length;
    final cols = n <= 16 ? n : 16;
    final cellW = ((w - 28) / cols).clamp(14.0, 36.0);
    const cellH = 26.0;
    final startX = (w - cols * cellW) / 2;
    final startY = h * 0.24;

    for (var i = 0; i < n; i++) {
      final r = i ~/ cols;
      final c = i % cols;
      final rect = Rect.fromLTWH(startX + c * cellW + 1, startY + r * (cellH + 8), cellW - 2, cellH);
      final inRange = i >= search.low && i <= search.high;
      Color bg = inRange
          ? (isDarkMode ? const Color(0xFF1E293B) : Colors.white)
          : (isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFE2E8F0));
      if (i == search.mid && search.binaryProbes > 0) {
        bg = search.found ? const Color(0xFF16A34A) : const Color(0xFFEA580C);
      } else if (i == search.targetIndex) {
        bg = const Color(0xFF1A56DB).withValues(alpha: 0.22);
      }
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(4)), Paint()..color = bg);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        Paint()
          ..color = i == search.targetIndex
              ? const Color(0xFF1A56DB)
              : const Color(0xFF64748B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = i == search.targetIndex ? 1.8 : 0.9,
      );
      if (cellW >= 18) {
        drawCanvasLabel(
          canvas,
          '${search.sortedArray[i]}',
          rect.center,
          fontSize: 8.5,
          color: (i == search.mid && search.binaryProbes > 0) ? Colors.white : null,
          centered: true,
        );
      }
    }
  }

  void _renderCpu(Canvas canvas) {
    final w = size.x;
    final h = size.y;

    // CPU Box (left) + RAM Box (right)
    final cpuRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(16, 20, w * 0.46, h - 54),
      const Radius.circular(12),
    );
    final ramRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.62, 20, w * 0.34, h - 54),
      const Radius.circular(12),
    );
    canvas.drawRRect(cpuRect, Paint()..color = isDarkMode ? const Color(0xFF1E293B) : Colors.white);
    canvas.drawRRect(cpuRect, Paint()..color = const Color(0xFF1A56DB)..style = PaintingStyle.stroke..strokeWidth = 1.8);
    canvas.drawRRect(ramRect, Paint()..color = isDarkMode ? const Color(0xFF1E293B) : Colors.white);
    canvas.drawRRect(ramRect, Paint()..color = const Color(0xFF7C3AED)..style = PaintingStyle.stroke..strokeWidth = 1.8);

    // Animated Data/Address Bus connecting CPU <-> RAM
    final busY = h * 0.46;
    canvas.drawLine(
      Offset(cpuRect.right, busY),
      Offset(ramRect.left, busY),
      Paint()..color = const Color(0xFF16A34A)..strokeWidth = 3.0,
    );
    final bx = cpuRect.right + ((_animTime * 1.2) % 1.0) * (ramRect.left - cpuRect.right);
    canvas.drawCircle(Offset(bx, busY), 4.5, Paint()..color = const Color(0xFF22C55E));

    drawCanvasLabel(canvas, 'CPU REGISTERS', Offset(cpuRect.center.dx, 32),
        fontSize: 9.5, fontWeight: FontWeight.w800, color: const Color(0xFF1A56DB), centered: true);
    final regs = [
      ('PC', '${cpu.pc}'),
      ('MAR', '${cpu.mar}'),
      ('MDR', cpu.mdr),
      ('CIR', cpu.cir),
      ('ACC', '${cpu.acc}'),
    ];
    for (var i = 0; i < regs.length; i++) {
      final ry = 54.0 + i * 26.0;
      drawCanvasLabel(canvas, '${regs[i].$1}:', Offset(cpuRect.left + 12, ry), fontSize: 10.5, fontWeight: FontWeight.w700);
      drawCanvasLabel(canvas, regs[i].$2, Offset(cpuRect.left + 58, ry), fontSize: 10.5, color: const Color(0xFF1A56DB));
    }

    drawCanvasLabel(canvas, 'MAIN RAM', Offset(ramRect.center.dx, 32),
        fontSize: 9.5, fontWeight: FontWeight.w800, color: const Color(0xFF7C3AED), centered: true);
    for (var i = 0; i < cpu.ramInstructions.length; i++) {
      drawCanvasLabel(
        canvas,
        '[$i] ${cpu.ramInstructions[i]}',
        Offset(ramRect.left + 10, 50.0 + i * 20.0),
        fontSize: 9.5,
        color: i == cpu.mar ? const Color(0xFF16A34A) : null,
      );
    }
    for (var i = 0; i < cpu.ramData.length; i++) {
      drawCanvasLabel(
        canvas,
        '[${4 + i}] ${cpu.ramData[i]}',
        Offset(ramRect.left + 10, 134.0 + i * 18.0),
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
      );
    }
  }

  void _renderBinaryAlu(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final startX = w * 0.15;
    final stepX = (w * 0.72) / 7.0;

    void drawBitRow(String tag, int value, double y, Color activeColor) {
      drawCanvasLabel(canvas, tag, Offset(12, y - 6), fontSize: 10.5, fontWeight: FontWeight.w800);
      for (var i = 0; i < 8; i++) {
        final bitPos = 7 - i;
        final isOne = ((value >> bitPos) & 1) == 1;
        final cx = startX + i * stepX;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(cx, y), width: 24, height: 24),
            const Radius.circular(6),
          ),
          Paint()
            ..color = isOne
                ? activeColor
                : (isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0)),
        );
        drawCanvasLabel(
          canvas,
          isOne ? '1' : '0',
          Offset(cx, y),
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: isOne ? Colors.white : null,
          centered: true,
        );
      }
      drawCanvasLabel(
        canvas,
        '$value',
        Offset(w - 22, y),
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
        centered: true,
      );
    }

    // Bit weights header
    for (var i = 0; i < 8; i++) {
      final weight = 1 << (7 - i);
      drawCanvasLabel(canvas, '$weight', Offset(startX + i * stepX, h * 0.15),
          fontSize: 8.5, centered: true);
    }
    drawBitRow('A', alu.valueA, h * 0.30, const Color(0xFF1A56DB));
    drawBitRow('B', alu.valueB, h * 0.52, const Color(0xFF7C3AED));
    drawCanvasLabel(canvas, alu.opName, Offset(w * 0.50, h * 0.65),
        fontSize: 10, fontWeight: FontWeight.w800, color: const Color(0xFF16A34A), centered: true);
    drawBitRow('=', alu.result, h * 0.78, const Color(0xFF16A34A));
  }
}
