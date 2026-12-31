// lib/features/laboratory/engines/cs_lab_engine.dart
// Pure-Dart Computer Science simulation engines (zero Flutter/Flame deps).

import 'dart:math' as math;

/// 1. Digital Logic Gates & Half-Adder Engine
enum LogicGateType { and, or, nand, nor, xor, xnor, halfAdder }

class LogicGateSimulation {
  LogicGateType gateType;
  bool inputA;
  bool inputB;

  LogicGateSimulation({
    this.gateType = LogicGateType.xor,
    this.inputA = false,
    this.inputB = true,
  });

  bool get outputQ => switch (gateType) {
        LogicGateType.and => inputA && inputB,
        LogicGateType.or => inputA || inputB,
        LogicGateType.nand => !(inputA && inputB),
        LogicGateType.nor => !(inputA || inputB),
        LogicGateType.xor => inputA != inputB,
        LogicGateType.xnor => inputA == inputB,
        LogicGateType.halfAdder => inputA != inputB, // Sum bit
      };

  /// Secondary Carry-out bit (active for Half-Adder).
  bool get carryOut =>
      gateType == LogicGateType.halfAdder ? (inputA && inputB) : false;

  String get gateName => switch (gateType) {
        LogicGateType.and => 'AND',
        LogicGateType.or => 'OR',
        LogicGateType.nand => 'NAND',
        LogicGateType.nor => 'NOR',
        LogicGateType.xor => 'XOR',
        LogicGateType.xnor => 'XNOR',
        LogicGateType.halfAdder => 'HALF-ADDER',
      };

  String get booleanFormula => switch (gateType) {
        LogicGateType.and => 'Q = A · B',
        LogicGateType.or => 'Q = A + B',
        LogicGateType.nand => 'Q = ¬(A · B)',
        LogicGateType.nor => 'Q = ¬(A + B)',
        LogicGateType.xor => 'Q = A ⊕ B',
        LogicGateType.xnor => 'Q = ¬(A ⊕ B)',
        LogicGateType.halfAdder => 'S = A ⊕ B,  C = A · B',
      };

  Map<String, double> captureMeasurement() => {
        'inA': inputA ? 1.0 : 0.0,
        'inB': inputB ? 1.0 : 0.0,
        'outQ': outputQ ? 1.0 : 0.0,
        'carry': carryOut ? 1.0 : 0.0,
      };
}

/// 2. Sorting Algorithm Complexity & Step Visualizer Engine
enum SortAlgorithmType { bubble, insertion, selection, quick }

class SortStepSnapshot {
  final List<int> values;
  final int highlightA;
  final int highlightB;
  final int comparisons;
  final int swaps;

  const SortStepSnapshot({
    required this.values,
    this.highlightA = -1,
    this.highlightB = -1,
    required this.comparisons,
    required this.swaps,
  });
}

class SortingSimulation {
  SortAlgorithmType algorithm;
  int arraySize; // 6 .. 24
  List<SortStepSnapshot> steps = [];
  int currentStepIndex = 0;

  SortingSimulation({
    this.algorithm = SortAlgorithmType.bubble,
    this.arraySize = 12,
  }) {
    regenerate(seed: 17);
  }

  SortStepSnapshot get current =>
      steps.isEmpty
          ? const SortStepSnapshot(values: [], comparisons: 0, swaps: 0)
          : steps[currentStepIndex.clamp(0, steps.length - 1)];

  bool get isComplete => steps.isNotEmpty && currentStepIndex >= steps.length - 1;

  String get algorithmName => switch (algorithm) {
        SortAlgorithmType.bubble => 'Bubble Sort O(n²)',
        SortAlgorithmType.insertion => 'Insertion Sort O(n²)',
        SortAlgorithmType.selection => 'Selection Sort O(n²)',
        SortAlgorithmType.quick => 'Quick Sort O(n log n)',
      };

  void regenerate({int? seed}) {
    final rng = math.Random(seed ?? (arraySize * 31 + algorithm.index * 7));
    final arr = List<int>.generate(arraySize, (_) => 10 + rng.nextInt(85));
    steps = _buildSteps(arr);
    currentStepIndex = 0;
  }

  List<SortStepSnapshot> _buildSteps(List<int> input) {
    final a = List<int>.from(input);
    final out = <SortStepSnapshot>[
      SortStepSnapshot(values: List<int>.from(a), comparisons: 0, swaps: 0),
    ];
    int comps = 0;
    int swaps = 0;

    void record(int i, int j) {
      if (out.length < 400) {
        out.add(SortStepSnapshot(
          values: List<int>.from(a),
          highlightA: i,
          highlightB: j,
          comparisons: comps,
          swaps: swaps,
        ));
      }
    }

    switch (algorithm) {
      case SortAlgorithmType.bubble:
        for (var i = 0; i < a.length - 1; i++) {
          for (var j = 0; j < a.length - i - 1; j++) {
            comps++;
            if (a[j] > a[j + 1]) {
              final tmp = a[j];
              a[j] = a[j + 1];
              a[j + 1] = tmp;
              swaps++;
            }
            record(j, j + 1);
          }
        }
        break;
      case SortAlgorithmType.selection:
        for (var i = 0; i < a.length - 1; i++) {
          var minIdx = i;
          for (var j = i + 1; j < a.length; j++) {
            comps++;
            if (a[j] < a[minIdx]) minIdx = j;
            record(minIdx, j);
          }
          if (minIdx != i) {
            final tmp = a[i];
            a[i] = a[minIdx];
            a[minIdx] = tmp;
            swaps++;
            record(i, minIdx);
          }
        }
        break;
      case SortAlgorithmType.insertion:
        for (var i = 1; i < a.length; i++) {
          final key = a[i];
          var j = i - 1;
          while (j >= 0) {
            comps++;
            if (a[j] > key) {
              a[j + 1] = a[j];
              swaps++;
              record(j, j + 1);
              j--;
            } else {
              record(j, j + 1);
              break;
            }
          }
          a[j + 1] = key;
          record(j + 1, i);
        }
        break;
      case SortAlgorithmType.quick:
        void qs(int lo, int hi) {
          if (lo >= hi) return;
          final pivot = a[hi];
          var i = lo;
          for (var j = lo; j < hi; j++) {
            comps++;
            if (a[j] <= pivot) {
              final tmp = a[i];
              a[i] = a[j];
              a[j] = tmp;
              swaps++;
              record(i, j);
              i++;
            } else {
              record(j, hi);
            }
          }
          final tmp = a[i];
          a[i] = a[hi];
          a[hi] = tmp;
          swaps++;
          record(i, hi);
          qs(lo, i - 1);
          qs(i + 1, hi);
        }
        qs(0, a.length - 1);
        break;
    }

    out.add(SortStepSnapshot(
      values: List<int>.from(a),
      comparisons: comps,
      swaps: swaps,
    ));
    return out;
  }

  bool advanceStep() {
    if (currentStepIndex < steps.length - 1) {
      currentStepIndex++;
      return true;
    }
    return false;
  }

  Map<String, double> captureMeasurement() {
    final finalSnap = steps.isEmpty ? current : steps.last;
    return {
      'n': arraySize.toDouble(),
      'comparisons': finalSnap.comparisons.toDouble(),
      'swaps': finalSnap.swaps.toDouble(),
    };
  }
}

/// 3. Binary Search vs Linear Search Engine
class SearchAlgorithmSimulation {
  int arraySize; // 8 .. 64
  int targetIndex; // 0 .. arraySize - 1
  late List<int> sortedArray;

  int low = 0;
  int high = 0;
  int mid = 0;
  int binaryProbes = 0;
  int linearProbes = 0;
  bool found = false;

  SearchAlgorithmSimulation({
    this.arraySize = 16,
    this.targetIndex = 11,
  }) {
    reset();
  }

  int get targetValue =>
      sortedArray[targetIndex.clamp(0, sortedArray.length - 1)];

  double get theoreticalMaxBinary => (math.log(arraySize) / math.ln2).ceilToDouble();

  void reset() {
    sortedArray = List<int>.generate(arraySize, (i) => (i + 1) * 4);
    targetIndex = targetIndex.clamp(0, arraySize - 1);
    low = 0;
    high = arraySize - 1;
    mid = (low + high) ~/ 2;
    binaryProbes = 0;
    linearProbes = 0;
    found = false;
  }

  bool stepBinary() {
    if (found || low > high) return false;
    mid = (low + high) ~/ 2;
    binaryProbes++;
    if (sortedArray[mid] == targetValue) {
      found = true;
      linearProbes = targetIndex + 1;
      return false;
    } else if (sortedArray[mid] < targetValue) {
      low = mid + 1;
    } else {
      high = mid - 1;
    }
    return true;
  }

  void runToCompletion() {
    reset();
    while (stepBinary()) {}
  }

  Map<String, double> captureMeasurement() {
    if (!found) runToCompletion();
    return {
      'n': arraySize.toDouble(),
      'binaryProbes': binaryProbes.toDouble(),
      'linearProbes': linearProbes.toDouble(),
    };
  }
}

/// 4. Fetch-Decode-Execute CPU Simulator Engine
class CpuSimulatorEngine {
  // Mini instruction set: LDA addr, ADD addr, SUB addr, STA addr, HLT
  late List<String> ramInstructions;
  late List<int> ramData;

  int pc = 0;
  int mar = 0;
  String mdr = '—';
  String cir = '—';
  int acc = 0;
  int cyclePhase = 0; // 0=FETCH, 1=DECODE, 2=EXECUTE
  int totalCycles = 0;
  bool halted = false;
  int operandA;
  int operandB;

  CpuSimulatorEngine({
    this.operandA = 14,
    this.operandB = 28,
  }) {
    reset();
  }

  String get phaseName => switch (cyclePhase) {
        0 => 'FETCH',
        1 => 'DECODE',
        _ => 'EXECUTE',
      };

  void reset() {
    ramInstructions = [
      'LDA [4]',
      'ADD [5]',
      'STA [6]',
      'HLT',
    ];
    ramData = [operandA, operandB, 0];
    pc = 0;
    mar = 0;
    mdr = '—';
    cir = '—';
    acc = 0;
    cyclePhase = 0;
    totalCycles = 0;
    halted = false;
  }

  void stepCycle() {
    if (halted) return;
    if (cyclePhase == 0) {
      mar = pc;
      mdr = ramInstructions[pc.clamp(0, ramInstructions.length - 1)];
      cyclePhase = 1;
    } else if (cyclePhase == 1) {
      cir = mdr;
      pc++;
      cyclePhase = 2;
    } else {
      if (cir == 'LDA [4]') {
        acc = ramData[0];
      } else if (cir == 'ADD [5]') {
        acc = acc + ramData[1];
      } else if (cir == 'STA [6]') {
        ramData[2] = acc;
      } else if (cir == 'HLT') {
        halted = true;
      }
      totalCycles++;
      cyclePhase = 0;
    }
  }

  Map<String, double> captureMeasurement() => {
        'cycles': totalCycles.toDouble(),
        'acc': acc.toDouble(),
        'ramOut': ramData[2].toDouble(),
      };
}

/// 5. 8-Bit Binary, Hexadecimal & Bitwise ALU Engine
class BinaryAluSimulation {
  int valueA; // 0 .. 255
  int valueB; // 0 .. 255
  int opIndex; // 0=AND, 1=OR, 2=XOR, 3=ADD (mod 256)

  BinaryAluSimulation({
    this.valueA = 42,
    this.valueB = 15,
    this.opIndex = 2,
  });

  int get result => switch (opIndex) {
        0 => valueA & valueB,
        1 => valueA | valueB,
        2 => valueA ^ valueB,
        _ => (valueA + valueB) & 0xFF,
      };

  String get opName => switch (opIndex) {
        0 => 'AND (&)',
        1 => 'OR (|)',
        2 => 'XOR (^)',
        _ => 'ADD (+)',
      };

  String toBin8(int v) => (v & 0xFF).toRadixString(2).padLeft(8, '0');
  String toHex2(int v) =>
      '0x${(v & 0xFF).toRadixString(16).toUpperCase().padLeft(2, '0')}';

  void toggleBitA(int bitPositionFromRight) {
    valueA ^= (1 << bitPositionFromRight);
    valueA &= 0xFF;
  }

  void toggleBitB(int bitPositionFromRight) {
    valueB ^= (1 << bitPositionFromRight);
    valueB &= 0xFF;
  }

  Map<String, double> captureMeasurement() => {
        'decA': valueA.toDouble(),
        'decB': valueB.toDouble(),
        'decOut': result.toDouble(),
      };
}
