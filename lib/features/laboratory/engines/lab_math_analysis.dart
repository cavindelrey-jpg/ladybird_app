// lib/features/laboratory/engines/lab_math_analysis.dart
// Pure-Dart scientific statistical and regression engine (zero UI/Flame deps).

import 'dart:math' as math;
import '../models/lab_models.dart';

class LabMathAnalysis {
  LabMathAnalysis._();

  /// Computes Ordinary Least Squares (OLS) linear regression `y = slope*x + intercept`,
  /// coefficient of determination `R²`, and optional derived physical constant.
  static LabRegressionResult? linearRegression({
    required List<LabTrialRow> trials,
    required LabGraphSpec graphSpec,
  }) {
    final pts = <(double x, double y)>[];
    for (final row in trials) {
      final x = row.values[graphSpec.xKey];
      final y = row.values[graphSpec.yKey];
      if (x != null && y != null && x.isFinite && y.isFinite) {
        pts.add((x, y));
      }
    }
    if (pts.length < 2) return null;

    final n = pts.length;
    double sumX = 0;
    double sumY = 0;
    for (final p in pts) {
      sumX += p.$1;
      sumY += p.$2;
    }
    final meanX = sumX / n;
    final meanY = sumY / n;

    double sxx = 0;
    double sxy = 0;
    double syy = 0;
    for (final p in pts) {
      final dx = p.$1 - meanX;
      final dy = p.$2 - meanY;
      sxx += dx * dx;
      sxy += dx * dy;
      syy += dy * dy;
    }

    if (sxx.abs() < 1e-12) return null;

    final slope = sxy / sxx;
    final intercept = meanY - slope * meanX;

    double ssRes = 0;
    for (final p in pts) {
      final pred = slope * p.$1 + intercept;
      final err = p.$2 - pred;
      ssRes += err * err;
    }
    final rSquared = syy.abs() < 1e-12
        ? 1.0
        : (1.0 - (ssRes / syy)).clamp(0.0, 1.0);

    final derived = _deriveConstant(slope, intercept, graphSpec.slopeFormulaId);
    double? pctError;
    if (derived != null &&
        graphSpec.theoreticalConstant != null &&
        graphSpec.theoreticalConstant!.abs() > 1e-9) {
      pctError = ((derived - graphSpec.theoreticalConstant!).abs() /
              graphSpec.theoreticalConstant!.abs()) *
          100.0;
    }

    return LabRegressionResult(
      sampleCount: n,
      slope: slope,
      intercept: intercept,
      rSquared: rSquared,
      derivedConstant: derived,
      percentError: pctError,
    );
  }

  static double? _deriveConstant(
    double slope,
    double intercept,
    String? formulaId,
  ) {
    if (formulaId == null) return null;
    switch (formulaId) {
      case 'pendulum_g':
        // T² = (4π²/g) L  =>  g = 4π² / slope
        if (slope.abs() < 1e-9) return null;
        return (4.0 * math.pi * math.pi) / slope;
      case 'hooke_k':
        // F = k * e (in metres)  =>  k = slope
        return slope;
      case 'ohm_r':
        // V = R * I  =>  R = slope
        return slope;
      case 'snell_n':
        // sin(i) = n * sin(r)  =>  n = slope
        return slope;
      case 'lens_f':
        // 1/v = -1/u + 1/f  =>  f = 1 / intercept
        if (intercept.abs() < 1e-9) return null;
        return 1.0 / intercept;
      case 'boyle_pv':
        // P = (PV) * (1/V)  =>  k = slope
        return slope;
      case 'archimedes_rho':
        // Upthrust = ρ g V  =>  ρ = slope / 9.81
        return slope / 9.81;
      case 'faraday_z':
        // m = Z * Q  =>  electrochemical equivalent Z = slope
        return slope;
      default:
        return slope;
    }
  }

  /// Arithmetic mean of a list of measurements.
  static double mean(List<double> values) {
    if (values.isEmpty) return 0;
    return values.reduce((a, b) => a + b) / values.length;
  }

  /// Sample standard deviation (Bessel-corrected) for uncertainty analysis.
  static double sampleStdDev(List<double> values) {
    if (values.length < 2) return 0;
    final m = mean(values);
    double sumSq = 0;
    for (final v in values) {
      final d = v - m;
      sumSq += d * d;
    }
    return math.sqrt(sumSq / (values.length - 1));
  }
}
