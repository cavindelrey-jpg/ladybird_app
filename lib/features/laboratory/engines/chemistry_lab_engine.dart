// lib/features/laboratory/engines/chemistry_lab_engine.dart
// Pure-Dart Chemistry simulation engines (zero Flutter/Flame dependencies).

import 'dart:math' as math;

/// 1. Acid-Base Titration Engine (Strong Acid HCl titrated with Strong Base NaOH)
class TitrationSimulation {
  final double acidVolumeMl; // e.g., 25.0 mL
  double acidMolarity; // e.g., 0.10 M HCl
  double baseMolarity; // e.g., 0.10 M NaOH
  double baseAddedMl; // 0.0 .. 50.0 mL
  int indicatorIndex; // 0 = Phenolphthalein, 1 = Methyl Orange, 2 = Bromothymol Blue

  TitrationSimulation({
    this.acidVolumeMl = 25.0,
    this.acidMolarity = 0.10,
    this.baseMolarity = 0.10,
    this.baseAddedMl = 0.0,
    this.indicatorIndex = 0,
  });

  double get equivalenceVolumeMl => (acidMolarity * acidVolumeMl) / baseMolarity;

  /// Exact pH from charge balance for strong monoprotic acid + strong base.
  double get pH {
    final nAcid = acidMolarity * (acidVolumeMl / 1000.0);
    final nBase = baseMolarity * (baseAddedMl / 1000.0);
    final totalL = (acidVolumeMl + baseAddedMl) / 1000.0;
    final diff = nAcid - nBase;
    if (diff.abs() < 1e-9) return 7.0;
    if (diff > 0) {
      final hConc = diff / totalL;
      return (-math.log(hConc) / math.ln10).clamp(0.5, 7.0);
    } else {
      final ohConc = (-diff) / totalL;
      final pOH = (-math.log(ohConc) / math.ln10).clamp(0.5, 7.0);
      return (14.0 - pOH).clamp(7.0, 13.8);
    }
  }

  /// Indicator name & transition status.
  String get indicatorName => switch (indicatorIndex) {
        0 => 'Phenolphthalein',
        1 => 'Methyl Orange',
        _ => 'Bromothymol Blue',
      };

  /// Returns an RGB hex integer representing authentic solution tint at current pH.
  int get solutionColorHex {
    final val = pH;
    switch (indicatorIndex) {
      case 0: // Phenolphthalein: colourless (<8.2) -> pale pink -> magenta (>10)
        if (val < 8.2) return 0x44E2F1FF;
        if (val < 9.0) return 0x88F9A8D4;
        return 0xCCDB2777;
      case 1: // Methyl Orange: red (<3.1) -> orange (3.1-4.4) -> yellow (>4.4)
        if (val < 3.1) return 0xCCEF4444;
        if (val < 4.4) return 0xCCF97316;
        return 0xCCFACC15;
      default: // Bromothymol Blue: yellow (<6.0) -> green (6.0-7.6) -> blue (>7.6)
        if (val < 6.0) return 0xCCFACC15;
        if (val < 7.6) return 0xCC22C55E;
        return 0xCC2563EB;
    }
  }

  void addVolume(double ml) {
    baseAddedMl = (baseAddedMl + ml).clamp(0.0, 50.0);
  }

  void reset() {
    baseAddedMl = 0.0;
  }

  Map<String, double> captureMeasurement() => {
        'volBase': baseAddedMl,
        'pH': pH,
        'eqVol': equivalenceVolumeMl,
      };
}

/// 2. Flame Test & Qualitative Cation Emission Spectra Engine
class FlameSaltSample {
  final String cation;
  final String formula;
  final String flameName;
  final int flameColorHex;
  final double wavelengthNm;

  const FlameSaltSample({
    required this.cation,
    required this.formula,
    required this.flameName,
    required this.flameColorHex,
    required this.wavelengthNm,
  });
}

class FlameTestSimulation {
  static const List<FlameSaltSample> samples = [
    FlameSaltSample(
      cation: 'Sodium (Na⁺)',
      formula: 'NaCl',
      flameName: 'Intense Golden-Yellow',
      flameColorHex: 0xFFFFB703,
      wavelengthNm: 589.3,
    ),
    FlameSaltSample(
      cation: 'Potassium (K⁺)',
      formula: 'KCl',
      flameName: 'Lilac / Violet',
      flameColorHex: 0xFFC084FC,
      wavelengthNm: 404.4,
    ),
    FlameSaltSample(
      cation: 'Copper(II) (Cu²⁺)',
      formula: 'CuCl₂',
      flameName: 'Blue-Green',
      flameColorHex: 0xFF10B981,
      wavelengthNm: 510.5,
    ),
    FlameSaltSample(
      cation: 'Calcium (Ca²⁺)',
      formula: 'CaCl₂',
      flameName: 'Brick-Red',
      flameColorHex: 0xFFEA580C,
      wavelengthNm: 622.0,
    ),
    FlameSaltSample(
      cation: 'Lithium (Li⁺)',
      formula: 'LiCl',
      flameName: 'Crimson Red',
      flameColorHex: 0xFFE11D48,
      wavelengthNm: 670.8,
    ),
    FlameSaltSample(
      cation: 'Barium (Ba²⁺)',
      formula: 'BaCl₂',
      flameName: 'Apple-Green',
      flameColorHex: 0xFF84CC16,
      wavelengthNm: 524.2,
    ),
  ];

  int selectedSampleIndex;
  bool inFlame;

  FlameTestSimulation({
    this.selectedSampleIndex = 0,
    this.inFlame = true,
  });

  FlameSaltSample get currentSample =>
      samples[selectedSampleIndex.clamp(0, samples.length - 1)];

  /// Photon energy in eV: E = hc / λ = 1239.84 / λ(nm).
  double get photonEnergyEv => 1239.84 / currentSample.wavelengthNm;

  Map<String, double> captureMeasurement() => {
        'sampleIdx': (selectedSampleIndex + 1).toDouble(),
        'wavelength': currentSample.wavelengthNm,
        'energyEv': photonEnergyEv,
      };
}

/// 3. Rates of Reaction (Collision Theory: CaCO₃ + 2HCl -> CaCl₂ + H₂O + CO₂)
class ReactionRateSimulation {
  double acidConcM; // 0.5 .. 2.5 M
  double tempC; // 15 .. 65 °C
  double surfaceFactor; // 1.0 (Large Chips), 2.0 (Small Chips), 3.5 (Powder)
  double elapsedSec = 0;
  bool running = false;

  ReactionRateSimulation({
    this.acidConcM = 1.0,
    this.tempC = 25.0,
    this.surfaceFactor = 1.0,
  });

  /// Arrhenius-inspired effective rate constant k(T, [HCl], surface).
  double get rateConstant {
    final tempFactor = math.pow(2.0, (tempC - 25.0) / 10.0);
    return 0.045 * acidConcM * surfaceFactor * tempFactor;
  }

  /// Max CO₂ gas volume produced (cm³) limited by CaCO₃ sample.
  double get maxGasVolumeCm3 => 60.0;

  /// First-order asymptotic gas evolution V(t) = Vmax * (1 - e^(-kt)).
  double gasVolumeAt(double tSec) =>
      maxGasVolumeCm3 * (1.0 - math.exp(-rateConstant * tSec));

  double get currentGasVolumeCm3 => gasVolumeAt(elapsedSec);
  double get initialRateCm3PerSec => maxGasVolumeCm3 * rateConstant;

  void step(double dt) {
    if (!running) return;
    elapsedSec = (elapsedSec + dt.clamp(0.0, 0.05)).clamp(0.0, 120.0);
  }

  void reset() {
    elapsedSec = 0;
    running = false;
  }

  Map<String, double> captureMeasurement() => {
        'tempC': tempC,
        'conc': acidConcM,
        'gasVol': currentGasVolumeCm3,
        'initRate': initialRateCm3PerSec,
      };
}

/// 4. Electrolysis & Faraday's Law Engine (CuSO₄ aqueous with copper electrodes)
class ElectrolysisSimulation {
  double currentA; // 0.2 .. 3.0 A
  double durationMin; // 1 .. 30 min
  bool powerOn;
  double elapsedSec = 0;

  ElectrolysisSimulation({
    this.currentA = 1.0,
    this.durationMin = 10.0,
    this.powerOn = true,
  });

  /// Charge Q = I * t (Coulombs).
  double get chargeCoulombs => currentA * (durationMin * 60.0);

  /// Copper deposited: m = (M * Q) / (n * F), M(Cu)=63.55 g/mol, n=2, F=96485 C/mol.
  double get copperMassGrams => (63.55 * chargeCoulombs) / (2.0 * 96485.0);

  /// Electrochemical equivalent Z = M / (nF) ≈ 3.293e-4 g/C.
  double get copperMassMg => copperMassGrams * 1000.0;

  Map<String, double> captureMeasurement() => {
        'current': currentA,
        'charge': chargeCoulombs,
        'massMg': copperMassMg,
      };
}

/// 5. Thermochemistry & Calorimetry Engine (ΔH = -m c ΔT / n)
class CalorimetrySimulation {
  double reagentMoles; // 0.02 .. 0.15 mol (e.g., HCl + NaOH neutralization)
  double waterMassG; // 50 .. 200 g
  double initialTempC; // 22.0 °C
  int reactionType; // 0 = Exothermic Neutralization (-57.3 kJ/mol), 1 = Endothermic NH₄NO₃ (+25.7 kJ/mol)

  CalorimetrySimulation({
    this.reagentMoles = 0.05,
    this.waterMassG = 100.0,
    this.initialTempC = 22.0,
    this.reactionType = 0,
  });

  double get trueEnthalpyKjPerMol => reactionType == 0 ? -57.3 : 25.7;

  /// Heat absorbed by solution q = -n * ΔH (in Joules).
  double get heatJoules => -reagentMoles * trueEnthalpyKjPerMol * 1000.0;

  /// Temperature change ΔT = q / (m * c), c = 4.184 J/(g·°C).
  double get deltaTempC => heatJoules / (waterMassG * 4.184);
  double get finalTempC => initialTempC + deltaTempC;

  Map<String, double> captureMeasurement() => {
        'moles': reagentMoles,
        'deltaT': deltaTempC,
        'finalT': finalTempC,
        'heatKj': heatJoules / 1000.0,
      };
}

/// 6. pH Scale, Universal Indicator & Dilution Engine
class PhDilutionSimulation {
  double initialPh; // 1.0 .. 13.0
  double dilutionFactor; // 1x .. 1000x (10^0 .. 10^3)

  PhDilutionSimulation({
    this.initialPh = 2.0,
    this.dilutionFactor = 1.0,
  });

  /// Dilution pushes pH toward neutral (7.0) by log10(dilutionFactor).
  double get effectivePh {
    final shift = math.log(dilutionFactor.clamp(1.0, 10000.0)) / math.ln10;
    if (initialPh < 7.0) {
      return (initialPh + shift).clamp(0.5, 6.99);
    } else if (initialPh > 7.0) {
      return (initialPh - shift).clamp(7.01, 13.8);
    }
    return 7.0;
  }

  double get hIonConc => math.pow(10.0, -effectivePh).toDouble();

  String get classification {
    final p = effectivePh;
    if (p < 3.5) return 'Strong Acid';
    if (p < 6.5) return 'Weak Acid';
    if (p <= 7.5) return 'Neutral';
    if (p < 10.5) return 'Weak Alkali';
    return 'Strong Alkali';
  }

  int get universalIndicatorHex {
    final p = effectivePh;
    if (p < 2.5) return 0xFFDC2626;
    if (p < 4.5) return 0xFFEA580C;
    if (p < 6.2) return 0xFFEAB308;
    if (p < 7.8) return 0xFF16A34A;
    if (p < 9.5) return 0xFF0D9488;
    if (p < 11.5) return 0xFF2563EB;
    return 0xFF7C3AED;
  }

  Map<String, double> captureMeasurement() => {
        'dilution': dilutionFactor,
        'logDilution': math.log(dilutionFactor.clamp(1.0, 10000.0)) / math.ln10,
        'pH': effectivePh,
      };
}
