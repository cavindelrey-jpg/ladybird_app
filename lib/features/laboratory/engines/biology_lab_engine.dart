// lib/features/laboratory/engines/biology_lab_engine.dart
// Pure-Dart Biology simulation engines (zero Flutter/Flame dependencies).

import 'dart:math' as math;

/// 1. Compound Light Microscope Optics Engine
class MicroscopeSimulation {
  int specimenIndex; // 0=Onion Epidermis, 1=Human Cheek, 2=Elodea Leaf, 3=Red Blood Cells
  int objectiveIndex; // 0=4x, 1=10x, 2=40x, 3=100x (eyepiece = 10x)
  double focusPosition; // 0.0 .. 100.0 (sharp plane varies by objective)
  double illumination; // 0.2 .. 1.0
  double stageOffsetX = 0; // -1.0 .. 1.0
  double stageOffsetY = 0; // -1.0 .. 1.0

  static const List<int> objectivePowers = [4, 10, 40, 100];
  static const List<double> idealFocusByObjective = [42.0, 50.0, 62.0, 74.0];
  static const List<String> specimenNames = [
    'Onion Epidermis (Plant)',
    'Human Cheek Epithelium',
    'Elodea Leaf Chloroplasts',
    'Human Blood Smear (RBC/WBC)',
  ];

  MicroscopeSimulation({
    this.specimenIndex = 0,
    this.objectiveIndex = 1,
    this.focusPosition = 50.0,
    this.illumination = 0.85,
  });

  int get objectivePower => objectivePowers[objectiveIndex.clamp(0, 3)];
  int get totalMagnification => objectivePower * 10; // 10x ocular eyepiece
  double get idealFocus => idealFocusByObjective[objectiveIndex.clamp(0, 3)];

  /// Optical blur radius (0.0 = crystal sharp, up to 12.0 = badly out of focus).
  double get blurSigma {
    final depthFactor = 0.22 + objectiveIndex * 0.14;
    return ((focusPosition - idealFocus).abs() * depthFactor).clamp(0.0, 12.0);
  }

  /// Field of view diameter in micrometres (µm): inversely proportional to magnification.
  double get fieldOfViewUm => 180000.0 / totalMagnification;

  /// Typical cell length in µm for the chosen specimen.
  double get cellDiameterUm => switch (specimenIndex) {
        0 => 220.0, // Onion epidermal cell
        1 => 60.0, // Cheek cell
        2 => 85.0, // Elodea cell
        _ => 7.5, // Erythrocyte
      };

  Map<String, double> captureMeasurement() => {
        'magnification': totalMagnification.toDouble(),
        'fovUm': fieldOfViewUm,
        'cellUm': cellDiameterUm,
        'sharpness': (100.0 - blurSigma * 8.0).clamp(0.0, 100.0),
      };
}

/// 2. Osmosis & Plasmolysis in Plant Tissue Engine
class OsmosisSimulation {
  double sucroseMolarity; // 0.00 .. 1.00 mol/dm³
  double isotonicMolarity; // ~0.38 mol/dm³ for potato tissue
  double initialMassG; // 2.50 g

  OsmosisSimulation({
    this.sucroseMolarity = 0.0,
    this.isotonicMolarity = 0.38,
    this.initialMassG = 2.50,
  });

  /// Percentage mass change follows osmotic gradient with saturation at full turgor/plasmolysis.
  double get percentMassChange {
    final delta = isotonicMolarity - sucroseMolarity;
    final x = delta * 2.6;
    final e2x = math.exp(2.0 * x);
    final tanhVal = (e2x - 1.0) / (e2x + 1.0);
    return 24.0 * tanhVal;
  }

  double get finalMassG => initialMassG * (1.0 + percentMassChange / 100.0);

  /// Vacuole volume relative to cell wall (0.45 = plasmolysed, 1.0 = fully turgid).
  double get vacuoleFillRatio =>
      (0.75 + percentMassChange / 80.0).clamp(0.42, 0.98);

  String get cellState {
    if (percentMassChange > 4.0) return 'Turgid (Hypotonic)';
    if (percentMassChange < -4.0) return 'Plasmolysed (Hypertonic)';
    return 'Incipient Plasmolysis (Isotonic)';
  }

  Map<String, double> captureMeasurement() => {
        'molarity': sucroseMolarity,
        'initialG': initialMassG,
        'finalG': finalMassG,
        'pctChange': percentMassChange,
      };
}

/// 3. Photosynthesis Rate Engine (Elodea Pondweed — Inverse-Square Light Law)
class PhotosynthesisSimulation {
  double lampDistanceCm; // 10 .. 80 cm
  double co2Percent; // 0.02 .. 0.40 % NaHCO₃
  double temperatureC; // 10 .. 50 °C

  PhotosynthesisSimulation({
    this.lampDistanceCm = 20.0,
    this.co2Percent = 0.15,
    this.temperatureC = 25.0,
  });

  /// Relative light intensity I = 1000 / d² (arbitrary units).
  double get lightIntensity => 1000.0 / (lampDistanceCm * lampDistanceCm);

  /// O₂ bubbles per minute using Blackman limiting-factor & thermal envelope.
  double get bubblesPerMinute {
    final lightFactor = lightIntensity / (lightIntensity + 1.8);
    final co2Factor = co2Percent / (co2Percent + 0.06);
    final tempFactor = temperatureC >= 48.0
        ? 0.04
        : math.exp(-math.pow((temperatureC - 30.0) / 14.0, 2));
    return (72.0 * lightFactor * co2Factor * tempFactor).clamp(0.0, 75.0);
  }

  Map<String, double> captureMeasurement() => {
        'distance': lampDistanceCm,
        'intensity': lightIntensity,
        'bubbles': bubblesPerMinute,
      };
}

/// 4. Enzyme Kinetics Engine (Amylase / Catalase Activity vs Temperature & pH)
class EnzymeKineticsSimulation {
  double temperatureC; // 5 .. 75 °C (optimum ~37 °C)
  double pH; // 2.0 .. 12.0 (optimum ~7.0)
  double substrateConc; // 0.1 .. 2.0 arbitrary units

  EnzymeKineticsSimulation({
    this.temperatureC = 37.0,
    this.pH = 7.0,
    this.substrateConc = 1.0,
  });

  /// Michaelis-Menten saturation * thermal bell/denaturation * pH bell curve.
  double get reactionRate {
    final mm = (substrateConc) / (0.35 + substrateConc);
    double tempCurve;
    if (temperatureC <= 37.0) {
      tempCurve = math.exp(-math.pow((37.0 - temperatureC) / 18.0, 2));
    } else {
      // Sharp denaturation above 42°C
      tempCurve = math.exp(-math.pow((temperatureC - 37.0) / 8.5, 2));
    }
    final phCurve = math.exp(-math.pow((pH - 7.0) / 2.1, 2));
    return (100.0 * mm * tempCurve * phCurve).clamp(0.0, 100.0);
  }

  /// Time (seconds) until starch clears iodine test (inversely related to rate).
  double get iodineClearTimeSec =>
      reactionRate < 1.5 ? 300.0 : (1800.0 / reactionRate).clamp(15.0, 300.0);

  bool get isDenatured => temperatureC > 55.0 || pH < 3.0 || pH > 11.0;

  Map<String, double> captureMeasurement() => {
        'tempC': temperatureC,
        'pH': pH,
        'rate': reactionRate,
        'clearSec': iodineClearTimeSec,
      };
}

/// 5. Mendelian Genetics & Chi-Square Population Engine
class GeneticsSimulation {
  int parent1Index; // 0=TT, 1=Tt, 2=tt
  int parent2Index; // 0=TT, 1=Tt, 2=tt
  int sampleSize; // 20 .. 400 offspring

  int countTT = 0;
  int countTt = 0;
  int counttt = 0;

  static const List<String> genotypes = ['TT', 'Tt', 'tt'];

  GeneticsSimulation({
    this.parent1Index = 1,
    this.parent2Index = 1,
    this.sampleSize = 100,
  }) {
    runCross(seed: 42);
  }

  String get parent1 => genotypes[parent1Index.clamp(0, 2)];
  String get parent2 => genotypes[parent2Index.clamp(0, 2)];

  /// Theoretical probabilities (P(TT), P(Tt), P(tt)).
  (double, double, double) get expectedRatios {
    final a1 = parent1.split('');
    final a2 = parent2.split('');
    int ttDom = 0, het = 0, ttRec = 0;
    for (final x in a1) {
      for (final y in a2) {
        if (x == 'T' && y == 'T') {
          ttDom++;
        } else if (x == 't' && y == 't') {
          ttRec++;
        } else {
          het++;
        }
      }
    }
    return (ttDom / 4.0, het / 4.0, ttRec / 4.0);
  }

  int get dominantCount => countTT + countTt;
  int get recessiveCount => counttt;

  double get dominantPercent =>
      sampleSize > 0 ? (dominantCount / sampleSize) * 100.0 : 0.0;

  /// Chi-square statistic against Mendelian dominant:recessive expectation.
  double get chiSquare {
    final (pTT, pTt, ptt) = expectedRatios;
    final expDom = sampleSize * (pTT + pTt);
    final expRec = sampleSize * ptt;
    double chi = 0;
    if (expDom > 0) {
      chi += math.pow(dominantCount - expDom, 2) / expDom;
    }
    if (expRec > 0) {
      chi += math.pow(recessiveCount - expRec, 2) / expRec;
    }
    return chi;
  }

  void runCross({int? seed}) {
    final rng = math.Random(seed ?? DateTime.now().microsecondsSinceEpoch);
    final (pTT, pTt, _) = expectedRatios;
    countTT = 0;
    countTt = 0;
    counttt = 0;
    for (var i = 0; i < sampleSize; i++) {
      final r = rng.nextDouble();
      if (r < pTT) {
        countTT++;
      } else if (r < pTT + pTt) {
        countTt++;
      } else {
        counttt++;
      }
    }
  }

  Map<String, double> captureMeasurement() => {
        'sampleN': sampleSize.toDouble(),
        'dominantPct': dominantPercent,
        'recessivePct': 100.0 - dominantPercent,
        'chiSq': chiSquare,
      };
}
