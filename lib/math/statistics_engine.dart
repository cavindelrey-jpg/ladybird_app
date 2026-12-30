// lib/math/statistics_engine.dart
// Offline Descriptive Statistics, Probability Distributions, and Regression.

import 'dart:math' as math;

class StatsSummary {
  final int count;
  final double sum;
  final double mean;
  final double median;
  final List<double> modes;
  final double sampleVariance;
  final double sampleStdDev;
  final double popStdDev;
  final double q1;
  final double q3;
  final double iqr;
  final double min;
  final double max;

  const StatsSummary({
    required this.count,
    required this.sum,
    required this.mean,
    required this.median,
    required this.modes,
    required this.sampleVariance,
    required this.sampleStdDev,
    required this.popStdDev,
    required this.q1,
    required this.q3,
    required this.iqr,
    required this.min,
    required this.max,
  });
}

class StatisticsEngine {
  StatisticsEngine._();

  static List<double> parseSeries(String raw) {
    final nums = raw
        .split(RegExp(r'[\s,;]+'))
        .where((s) => s.trim().isNotEmpty)
        .map(double.parse)
        .toList();
    if (nums.isEmpty) throw const FormatException('Enter at least one number');
    return nums;
  }

  static StatsSummary summarize(List<double> data) {
    final sorted = List<double>.from(data)..sort();
    final n = sorted.length;
    final sum = sorted.fold(0.0, (a, b) => a + b);
    final mean = sum / n;
    final median = _median(sorted);

    final freq = <double, int>{};
    for (final v in sorted) {
      freq[v] = (freq[v] ?? 0) + 1;
    }
    final maxFreq = freq.values.reduce(math.max);
    final modes = maxFreq > 1
        ? freq.entries.where((e) => e.value == maxFreq).map((e) => e.key).toList()
        : <double>[];

    final sqDiff = sorted.fold(0.0, (a, b) => a + (b - mean) * (b - mean));
    final popVar = sqDiff / n;
    final sampVar = n > 1 ? sqDiff / (n - 1) : 0.0;

    final lowerHalf = sorted.sublist(0, n ~/ 2);
    final upperHalf = sorted.sublist(n.isOdd ? (n ~/ 2) + 1 : n ~/ 2);
    final q1 = lowerHalf.isEmpty ? sorted.first : _median(lowerHalf);
    final q3 = upperHalf.isEmpty ? sorted.last : _median(upperHalf);

    return StatsSummary(
      count: n,
      sum: sum,
      mean: mean,
      median: median,
      modes: modes,
      sampleVariance: sampVar,
      sampleStdDev: math.sqrt(sampVar),
      popStdDev: math.sqrt(popVar),
      q1: q1,
      q3: q3,
      iqr: q3 - q1,
      min: sorted.first,
      max: sorted.last,
    );
  }

  static double _median(List<double> sorted) {
    final n = sorted.length;
    return n.isOdd
        ? sorted[n ~/ 2]
        : (sorted[n ~/ 2 - 1] + sorted[n ~/ 2]) / 2.0;
  }

  static double nCr(int n, int r) {
    if (r < 0 || r > n) return 0;
    var res = 1.0;
    for (var i = 1; i <= math.min(r, n - r); i++) {
      res = res * (n - i + 1) / i;
    }
    return res;
  }

  static double binomialPmf(int n, int k, double p) =>
      nCr(n, k) * math.pow(p, k) * math.pow(1 - p, n - k);

  static double normalPdf(double x, {double mu = 0, double sigma = 1}) {
    final z = (x - mu) / sigma;
    return math.exp(-0.5 * z * z) / (sigma * math.sqrt(2 * math.pi));
  }

  /// Abramowitz & Stegun approximation for Normal CDF (error < 7.5e-8).
  static double normalCdf(double x, {double mu = 0, double sigma = 1}) {
    final z = (x - mu) / (sigma * math.sqrt(2));
    final t = 1.0 / (1.0 + 0.3275911 * z.abs());
    const a1 = 0.254829592, a2 = -0.284496736, a3 = 1.421413741;
    const a4 = -1.453152027, a5 = 1.061405429;
    final erf = 1.0 -
        (((((a5 * t + a4) * t) + a3) * t + a2) * t + a1) *
            t *
            math.exp(-z * z);
    return 0.5 * (1.0 + (z < 0 ? -erf : erf));
  }

  static ({double slope, double intercept, double r}) linearRegression(
      List<double> xs, List<double> ys) {
    if (xs.length != ys.length || xs.length < 2) {
      throw const FormatException('Provide equal-length X and Y series (n ≥ 2)');
    }
    final n = xs.length;
    final mx = xs.reduce((a, b) => a + b) / n;
    final my = ys.reduce((a, b) => a + b) / n;
    var num = 0.0, dx2 = 0.0, dy2 = 0.0;
    for (var i = 0; i < n; i++) {
      final dx = xs[i] - mx;
      final dy = ys[i] - my;
      num += dx * dy;
      dx2 += dx * dx;
      dy2 += dy * dy;
    }
    final slope = dx2 == 0 ? 0.0 : num / dx2;
    final intercept = my - slope * mx;
    final r = (dx2 == 0 || dy2 == 0) ? 0.0 : num / math.sqrt(dx2 * dy2);
    return (slope: slope, intercept: intercept, r: r);
  }
}
