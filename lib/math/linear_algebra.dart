// lib/math/linear_algebra.dart
// Offline Matrix, Vector & Linear System Solver (Gauss-Jordan, RREF, Det, Rank, Eigen).

import 'dart:math' as math;

class LinearAlgebraEngine {
  LinearAlgebraEngine._();

  static List<List<double>> parseMatrix(String raw) {
    final rows = raw
        .trim()
        .split(';')
        .map((r) => r.trim())
        .where((r) => r.isNotEmpty)
        .map((r) => r
            .split(RegExp(r'[\s,]+'))
            .where((x) => x.isNotEmpty)
            .map(double.parse)
            .toList())
        .toList();
    if (rows.isEmpty) throw const FormatException('Empty matrix');
    final cols = rows.first.length;
    if (rows.any((r) => r.length != cols)) {
      throw const FormatException('Inconsistent row lengths');
    }
    return rows;
  }

  static List<List<double>> add(List<List<double>> a, List<List<double>> b) {
    if (a.length != b.length || a[0].length != b[0].length) {
      throw const FormatException('Matrix dimensions must match for addition');
    }
    return List.generate(
        a.length, (i) => List.generate(a[0].length, (j) => a[i][j] + b[i][j]));
  }

  static List<List<double>> multiply(
      List<List<double>> a, List<List<double>> b) {
    if (a[0].length != b.length) {
      throw const FormatException('Columns of A must equal rows of B');
    }
    return List.generate(
      a.length,
      (i) => List.generate(b[0].length, (j) {
        var sum = 0.0;
        for (var k = 0; k < a[0].length; k++) {
          sum += a[i][k] * b[k][j];
        }
        return sum;
      }),
    );
  }

  static List<List<double>> transpose(List<List<double>> a) => List.generate(
      a[0].length, (j) => List.generate(a.length, (i) => a[i][j]));

  static double determinant(List<List<double>> m) {
    final n = m.length;
    if (n != m[0].length) throw const FormatException('Matrix must be square');
    final a = m.map((r) => List<double>.from(r)).toList();
    var det = 1.0;
    for (var i = 0; i < n; i++) {
      var pivot = i;
      for (var r = i + 1; r < n; r++) {
        if (a[r][i].abs() > a[pivot][i].abs()) pivot = r;
      }
      if (a[pivot][i].abs() < 1e-12) return 0.0;
      if (pivot != i) {
        final tmp = a[i];
        a[i] = a[pivot];
        a[pivot] = tmp;
        det = -det;
      }
      det *= a[i][i];
      for (var r = i + 1; r < n; r++) {
        final factor = a[r][i] / a[i][i];
        for (var c = i; c < n; c++) {
          a[r][c] -= factor * a[i][c];
        }
      }
    }
    return det;
  }

  static List<List<double>> rref(List<List<double>> m) {
    final a = m.map((r) => List<double>.from(r)).toList();
    final rows = a.length;
    final cols = a[0].length;
    var lead = 0;
    for (var r = 0; r < rows; r++) {
      if (lead >= cols) break;
      var i = r;
      while (a[i][lead].abs() < 1e-11) {
        i++;
        if (i == rows) {
          i = r;
          lead++;
          if (lead == cols) return a;
        }
      }
      final tmp = a[i];
      a[i] = a[r];
      a[r] = tmp;
      final lv = a[r][lead];
      for (var c = 0; c < cols; c++) {
        a[r][c] /= lv;
      }
      for (var k = 0; k < rows; k++) {
        if (k != r) {
          final factor = a[k][lead];
          for (var c = 0; c < cols; c++) {
            a[k][c] -= factor * a[r][c];
          }
        }
      }
      lead++;
    }
    return a;
  }

  static int rank(List<List<double>> m) {
    final r = rref(m);
    return r.where((row) => row.any((v) => v.abs() > 1e-9)).length;
  }

  static List<List<double>> inverse(List<List<double>> m) {
    final n = m.length;
    if (n != m[0].length) throw const FormatException('Matrix must be square');
    final aug = List.generate(
      n,
      (i) => [...m[i], ...List.generate(n, (j) => i == j ? 1.0 : 0.0)],
    );
    final red = rref(aug);
    for (var i = 0; i < n; i++) {
      if ((red[i][i] - 1.0).abs() > 1e-8) {
        throw const FormatException('Matrix is singular (non-invertible)');
      }
    }
    return red.map((r) => r.sublist(n)).toList();
  }

  static List<String> eigenvalues2x2(List<List<double>> m) {
    if (m.length != 2 || m[0].length != 2) {
      throw const FormatException('Eigenvalue solver supports 2×2 matrices');
    }
    final tr = m[0][0] + m[1][1];
    final det = determinant(m);
    final disc = tr * tr - 4 * det;
    if (disc >= 0) {
      final s = math.sqrt(disc);
      return [
        _fmt((tr + s) / 2),
        _fmt((tr - s) / 2),
      ];
    }
    final im = math.sqrt(-disc) / 2;
    final re = tr / 2;
    return ['${_fmt(re)} + ${_fmt(im)}i', '${_fmt(re)} - ${_fmt(im)}i'];
  }

  static String formatMatrix(List<List<double>> m) =>
      m.map((r) => '[ ${r.map(_fmt).join('  ')} ]').join('\n');

  static String _fmt(double v) {
    if (v.abs() < 1e-10) return '0';
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    return v.toStringAsFixed(4).replaceFirst(RegExp(r'\.?0+$'), '');
  }
}
