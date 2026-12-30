// lib/math/cas_topics_engine.dart
// 100% offline chalkboard CAS solvers for high-school & university math:
//   - Simultaneous linear equations (2x2 & 3x3)
//   - Arithmetic Progression (AP) & Geometric Progression (GP + S_∞)
//   - Sigma Series Summation (∑)
//   - Binomial Expansion
//   - Completing the Square & Turning Point
//   - Cubic / Polynomial Factorisation & Roots (Factor Theorem)
//   - Partial Fractions (linear factors)
//   - Vectors (2D/3D magnitude, dot product, angle, cross product)
//   - Complex Numbers (modulus, argument, polar form, De Moivre's theorem)
//   - Permutations & Combinations (nPr, nCr)
//   - Logarithms (change of base) & Linear Inequalities
//
// Every solver returns full Given -> Unknown -> Step 1, Step 2, ... ->
// Boxed Final Answer working with zero network dependencies.

import 'dart:math' as math;
import 'math_engine.dart';

class CasTopicsEngine {
  CasTopicsEngine._();

  /// Attempts to route extended CAS commands; returns null if [trimmed] is
  /// not one of these topic commands so [MathEngine] handles it normally.
  static MathEvalResult? tryEvaluate(
    String trimmed, {
    required bool degrees,
    required int precision,
  }) {
    final lower = trimmed.toLowerCase();
    if (lower.startsWith('simul(') && trimmed.endsWith(')')) {
      return _handleSimultaneous(trimmed, precision: precision);
    }
    if (lower.startsWith('ap(') && trimmed.endsWith(')')) {
      return _handleAP(trimmed, precision: precision);
    }
    if (lower.startsWith('gp(') && trimmed.endsWith(')')) {
      return _handleGP(trimmed, precision: precision);
    }
    if (lower.startsWith('series(') && trimmed.endsWith(')')) {
      return _handleSeries(trimmed, precision: precision);
    }
    if (lower.startsWith('binomial(') && trimmed.endsWith(')')) {
      return _handleBinomial(trimmed);
    }
    if (lower.startsWith('complete_square(') && trimmed.endsWith(')')) {
      return _handleCompleteSquare(trimmed, precision: precision);
    }
    if (lower.startsWith('poly_roots(') && trimmed.endsWith(')')) {
      return _handlePolyRoots(trimmed, precision: precision);
    }
    if (lower.startsWith('partial(') && trimmed.endsWith(')')) {
      return _handlePartialFractions(trimmed, precision: precision);
    }
    if (lower.startsWith('vec(') && trimmed.endsWith(')')) {
      return _handleVectors(trimmed, degrees: degrees, precision: precision);
    }
    if (lower.startsWith('complex(') && trimmed.endsWith(')')) {
      return _handleComplexPolar(trimmed, degrees: degrees, precision: precision);
    }
    if (lower.startsWith('comb(') && trimmed.endsWith(')')) {
      return _handleCombPerm(trimmed, isComb: true);
    }
    if (lower.startsWith('perm(') && trimmed.endsWith(')')) {
      return _handleCombPerm(trimmed, isComb: false);
    }
    if (lower.startsWith('logbase(') && trimmed.endsWith(')')) {
      return _handleLogBase(trimmed, precision: precision);
    }
    if (lower.startsWith('ineq(') && trimmed.endsWith(')')) {
      return _handleInequality(trimmed, precision: precision);
    }
    // Also detect bare simultaneous equations separated by `;` (e.g. `2x + y = 7; x - y = 2`)
    if (trimmed.contains(';') && trimmed.contains('=')) {
      return _handleSimultaneous('simul($trimmed)', precision: precision);
    }
    // Also detect bare linear inequality (`3x - 5 > 10`)
    if (!trimmed.contains('(') &&
        RegExp(r'(<=|>=|<|>)').hasMatch(trimmed) &&
        RegExp(r'[a-zA-Z]').hasMatch(trimmed)) {
      return _handleInequality('ineq($trimmed)', precision: precision);
    }
    return null;
  }

  static String _fmt(double v, {int precision = 6}) =>
      Complex(v).format(precision: precision);

  static String _signedTerm(double coeff, String sym, {bool first = false}) {
    if (coeff.abs() < 1e-11) return '';
    final absC = coeff.abs();
    final cStr = (absC - 1).abs() < 1e-11 && sym.isNotEmpty ? '' : _fmt(absC);
    if (first) {
      return coeff < 0 ? '-$cStr$sym' : '$cStr$sym';
    }
    return coeff < 0 ? ' - $cStr$sym' : ' + $cStr$sym';
  }

  static List<String> _splitArgs(String s) {
    final out = <String>[];
    var depth = 0;
    var start = 0;
    for (var i = 0; i < s.length; i++) {
      if (s[i] == '(') depth++;
      if (s[i] == ')') depth--;
      if (s[i] == ',' && depth == 0) {
        out.add(s.substring(start, i).trim());
        start = i + 1;
      }
    }
    out.add(s.substring(start).trim());
    return out;
  }

  static double _evalConst(String expr) =>
      MathParser(expr).parse().eval({}, degrees: false).re;

  // ── 1. Simultaneous Linear Equations (2x2 & 3x3) ─────────────────────────

  static MathEvalResult _handleSimultaneous(String cmd, {required int precision}) {
    final inner = cmd.substring(6, cmd.length - 1).trim();
    final eqList = inner
        .split(';')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (eqList.length < 2 || eqList.length > 3) {
      return MathEvalResult(
        input: cmd,
        method: 'Simultaneous Equations',
        exactResult: 'Provide 2 or 3 equations separated by ;',
        numericResult: 'Error',
        error: 'Enter 2 or 3 linear equations separated by semicolons, e.g. simul(2x + y = 7; x - y = 2).',
      );
    }

    final vars = eqList.length == 2 ? ['x', 'y'] : ['x', 'y', 'z'];
    final n = vars.length;
    final matA = <List<double>>[];
    final vecB = <double>[];

    for (final eq in eqList) {
      final sides = eq.split('=');
      if (sides.length != 2) {
        return MathEvalResult(
          input: cmd,
          method: 'Simultaneous Equations',
          exactResult: 'Missing "="',
          numericResult: 'Error',
          error: 'Each equation must contain "=". Example: 2x + y = 7; x - y = 2',
        );
      }
      final diffAst = MathParser('(${sides[0]}) - (${sides[1]})').parse();
      double evalAt(Map<String, Complex> m) =>
          diffAst.eval(m, degrees: false).re;
      final zeroMap = {for (final v in vars) v: Complex.zero};
      final c0 = evalAt(zeroMap);
      final row = <double>[];
      for (final v in vars) {
        final unitMap = {...zeroMap, v: Complex.one};
        row.add(evalAt(unitMap) - c0);
      }
      // Verify linearity at (1, 1, ...)
      final onesMap = {for (final v in vars) v: Complex.one};
      final expected = c0 + row.fold(0.0, (s, x) => s + x);
      if ((evalAt(onesMap) - expected).abs() > 1e-6) {
        return MathEvalResult(
          input: cmd,
          method: 'Simultaneous Equations',
          exactResult: 'Non-linear equation',
          numericResult: 'Error',
          error: 'Simultaneous solver supports linear equations in ${vars.join(', ')}.',
        );
      }
      matA.add(row);
      vecB.add(-c0);
    }

    final givenLines = <String>[
      for (var i = 0; i < eqList.length; i++) '(${i + 1})  ${eqList[i]}',
    ];
    final unknownLine =
        n == 2 ? 'Find x and y' : 'Find x, y, and z';

    if (n == 2) {
      final a1 = matA[0][0], b1 = matA[0][1], c1 = vecB[0];
      final a2 = matA[1][0], b2 = matA[1][1], c2 = vecB[1];
      final det = a1 * b2 - a2 * b1;
      final dx = c1 * b2 - c2 * b1;
      final dy = a1 * c2 - a2 * c1;

      if (det.abs() < 1e-10) {
        final infinite = dx.abs() < 1e-10 && dy.abs() < 1e-10;
        final msg = infinite
            ? 'Infinitely many solutions (dependent equations)'
            : 'No solution (parallel lines)';
        return MathEvalResult(
          input: cmd,
          method: 'Simultaneous Linear Equations (2×2)',
          givenLines: givenLines,
          unknownLine: unknownLine,
          workSteps: [
            MathWorkStep(
              title: 'Compute the coefficient determinant D.',
              lines: [
                'D = (${_fmt(a1)})(${_fmt(b2)}) - (${_fmt(a2)})(${_fmt(b1)}) = 0',
              ],
            ),
            MathWorkStep(
              title: 'Interpret the zero determinant.',
              lines: [msg],
            ),
          ],
          exactResult: msg,
          numericResult: infinite ? 'Infinite' : 'None',
        );
      }

      final xVal = dx / det;
      final yVal = dy / det;
      final xStr = _fmt(xVal, precision: precision);
      final yStr = _fmt(yVal, precision: precision);

      return MathEvalResult(
        input: cmd,
        method: 'Simultaneous Linear Equations (2×2)',
        givenLines: givenLines,
        unknownLine: unknownLine,
        workSteps: [
          MathWorkStep(
            title: 'Identify the coefficients of x and y in standard form.',
            lines: [
              'a_1 = ${_fmt(a1)},  b_1 = ${_fmt(b1)},  c_1 = ${_fmt(c1)}',
              'a_2 = ${_fmt(a2)},  b_2 = ${_fmt(b2)},  c_2 = ${_fmt(c2)}',
            ],
          ),
          MathWorkStep(
            title: 'Find the determinant D of the coefficient matrix.',
            lines: [
              'D = a_1 b_2 - a_2 b_1',
              'D = (${_fmt(a1)})(${_fmt(b2)}) - (${_fmt(a2)})(${_fmt(b1)})',
              'D = ${_fmt(det)}',
            ],
          ),
          MathWorkStep(
            title: 'Compute D_x and solve for x.',
            lines: [
              'D_x = c_1 b_2 - c_2 b_1',
              'D_x = (${_fmt(c1)})(${_fmt(b2)}) - (${_fmt(c2)})(${_fmt(b1)}) = ${_fmt(dx)}',
              'x = D_x / D = ${_fmt(dx)} / ${_fmt(det)} = $xStr',
            ],
          ),
          MathWorkStep(
            title: 'Compute D_y and solve for y.',
            lines: [
              'D_y = a_1 c_2 - a_2 c_1',
              'D_y = (${_fmt(a1)})(${_fmt(c2)}) - (${_fmt(a2)})(${_fmt(c1)}) = ${_fmt(dy)}',
              'y = D_y / D = ${_fmt(dy)} / ${_fmt(det)} = $yStr',
            ],
          ),
        ],
        exactResult: 'x = $xStr,  y = $yStr',
        numericResult: '$xStr, $yStr',
        isSymbolic: true,
      );
    }

    // 3x3 Gaussian elimination with partial pivoting
    final aug = List.generate(3, (i) => [...matA[i], vecB[i]]);
    final elimLines = <String>[];
    for (var col = 0; col < 3; col++) {
      var pivot = col;
      for (var r = col + 1; r < 3; r++) {
        if (aug[r][col].abs() > aug[pivot][col].abs()) pivot = r;
      }
      if (aug[pivot][col].abs() < 1e-10) {
        return MathEvalResult(
          input: cmd,
          method: 'Simultaneous Linear Equations (3×3)',
          givenLines: givenLines,
          unknownLine: unknownLine,
          exactResult: 'No unique solution (singular system)',
          numericResult: 'None',
        );
      }
      if (pivot != col) {
        final tmp = aug[col];
        aug[col] = aug[pivot];
        aug[pivot] = tmp;
      }
      for (var r = col + 1; r < 3; r++) {
        final factor = aug[r][col] / aug[col][col];
        if (factor.abs() < 1e-12) continue;
        for (var c = col; c < 4; c++) {
          aug[r][c] -= factor * aug[col][c];
        }
        elimLines.add(
            'R_${r + 1} ← R_${r + 1} - (${_fmt(factor)})R_${col + 1}');
      }
    }
    final z = aug[2][3] / aug[2][2];
    final y = (aug[1][3] - aug[1][2] * z) / aug[1][1];
    final x = (aug[0][3] - aug[0][1] * y - aug[0][2] * z) / aug[0][0];
    final xStr = _fmt(x, precision: precision);
    final yStr = _fmt(y, precision: precision);
    final zStr = _fmt(z, precision: precision);

    return MathEvalResult(
      input: cmd,
      method: 'Simultaneous Linear Equations (3×3)',
      givenLines: givenLines,
      unknownLine: unknownLine,
      workSteps: [
        MathWorkStep(
          title: 'Eliminate variables to obtain an upper-triangular system.',
          lines: elimLines.isNotEmpty
              ? elimLines
              : ['System is already in upper-triangular form.'],
        ),
        MathWorkStep(
          title: 'Solve from the bottom equation upward by back-substitution.',
          lines: [
            'z = ${_fmt(aug[2][3])} / ${_fmt(aug[2][2])} = $zStr',
            'y = (${_fmt(aug[1][3])} - (${_fmt(aug[1][2])})($zStr)) / ${_fmt(aug[1][1])} = $yStr',
            'x = (${_fmt(aug[0][3])} - (${_fmt(aug[0][1])})($yStr) - (${_fmt(aug[0][2])})($zStr)) / ${_fmt(aug[0][0])} = $xStr',
          ],
        ),
      ],
      exactResult: 'x = $xStr,  y = $yStr,  z = $zStr',
      numericResult: '$xStr, $yStr, $zStr',
      isSymbolic: true,
    );
  }

  // ── 2. Arithmetic Progression (AP) ───────────────────────────────────────

  static MathEvalResult _handleAP(String cmd, {required int precision}) {
    final parts = _splitArgs(cmd.substring(3, cmd.length - 1));
    if (parts.length < 3) {
      return MathEvalResult(
        input: cmd,
        method: 'Arithmetic Progression (AP)',
        exactResult: 'Use ap(a, d, n)',
        numericResult: 'Error',
        error: 'Provide first term a, common difference d, and term count n: ap(3, 4, 10).',
      );
    }
    final a = _evalConst(parts[0]);
    final d = _evalConst(parts[1]);
    final n = _evalConst(parts[2]).round();
    if (n < 1) {
      return MathEvalResult(
        input: cmd,
        method: 'Arithmetic Progression (AP)',
        exactResult: 'n must be ≥ 1',
        numericResult: 'Error',
        error: 'Number of terms n must be a positive integer.',
      );
    }

    final tn = a + (n - 1) * d;
    final sn = (n / 2.0) * (2 * a + (n - 1) * d);
    final preview = List.generate(math.min(n, 5), (i) => _fmt(a + i * d)).join(', ');
    final aStr = _fmt(a);
    final dStr = _fmt(d);
    final tnStr = _fmt(tn, precision: precision);
    final snStr = _fmt(sn, precision: precision);

    return MathEvalResult(
      input: cmd,
      method: 'Arithmetic Progression (AP)',
      givenLines: [
        'First term: a = $aStr',
        'Common difference: d = $dStr',
        'Number of terms: n = $n',
      ],
      unknownLine: 'Find T_$n (nth term) and S_$n (sum of first $n terms)',
      workSteps: [
        MathWorkStep(
          title: 'Write out the first terms of the arithmetic sequence.',
          lines: ['Sequence: $preview${n > 5 ? ', ...' : ''}'],
        ),
        MathWorkStep(
          title: 'Find the ${n}th term using the AP general term formula.',
          lines: [
            'T_n = a + (n - 1)d',
            'T_$n = $aStr + ($n - 1)($dStr)',
            'T_$n = $aStr + ${_fmt((n - 1) * d)}',
            'T_$n = $tnStr',
          ],
        ),
        MathWorkStep(
          title: 'Calculate the sum of the first $n terms.',
          lines: [
            'S_n = (n / 2)(2a + (n - 1)d)',
            'S_$n = ($n / 2)(2($aStr) + (${n - 1})($dStr))',
            'S_$n = ${_fmt(n / 2.0)} × ${_fmt(2 * a + (n - 1) * d)}',
            'S_$n = $snStr',
          ],
        ),
      ],
      exactResult: 'T_$n = $tnStr,   S_$n = $snStr',
      numericResult: '$tnStr, $snStr',
      isSymbolic: true,
    );
  }

  // ── 3. Geometric Progression (GP) ────────────────────────────────────────

  static MathEvalResult _handleGP(String cmd, {required int precision}) {
    final parts = _splitArgs(cmd.substring(3, cmd.length - 1));
    if (parts.length < 3) {
      return MathEvalResult(
        input: cmd,
        method: 'Geometric Progression (GP)',
        exactResult: 'Use gp(a, r, n)',
        numericResult: 'Error',
        error: 'Provide first term a, common ratio r, and term count n: gp(2, 3, 6).',
      );
    }
    final a = _evalConst(parts[0]);
    final r = _evalConst(parts[1]);
    final n = _evalConst(parts[2]).round();
    if (n < 1) {
      return MathEvalResult(
        input: cmd,
        method: 'Geometric Progression (GP)',
        exactResult: 'n must be ≥ 1',
        numericResult: 'Error',
        error: 'Number of terms n must be a positive integer.',
      );
    }

    final tn = a * math.pow(r, n - 1).toDouble();
    final sn = (r - 1).abs() < 1e-11
        ? a * n
        : a * (math.pow(r, n).toDouble() - 1) / (r - 1);
    final hasInf = r.abs() < 1;
    final sInf = hasInf ? a / (1 - r) : null;

    final aStr = _fmt(a);
    final rStr = _fmt(r);
    final tnStr = _fmt(tn, precision: precision);
    final snStr = _fmt(sn, precision: precision);
    final preview = List.generate(
      math.min(n, 5),
      (i) => _fmt(a * math.pow(r, i).toDouble()),
    ).join(', ');

    final workSteps = <MathWorkStep>[
      MathWorkStep(
        title: 'Write out the first terms of the geometric sequence.',
        lines: ['Sequence: $preview${n > 5 ? ', ...' : ''}'],
      ),
      MathWorkStep(
        title: 'Find the ${n}th term using the GP general term formula.',
        lines: [
          'T_n = a r^(n - 1)',
          'T_$n = ($aStr)($rStr)^(${n - 1})',
          'T_$n = $tnStr',
        ],
      ),
      MathWorkStep(
        title: 'Calculate the sum of the first $n terms.',
        lines: (r - 1).abs() < 1e-11
            ? ['Since r = 1,  S_n = na', 'S_$n = $n × $aStr = $snStr']
            : [
                'S_n = a(r^n - 1) / (r - 1)',
                'S_$n = $aStr(($rStr)^$n - 1) / ($rStr - 1)',
                'S_$n = $snStr',
              ],
      ),
    ];

    if (hasInf && sInf != null) {
      final sInfStr = _fmt(sInf, precision: precision);
      workSteps.add(
        MathWorkStep(
          title: 'Since |r| < 1, calculate the sum to infinity S_∞.',
          lines: [
            'S_∞ = a / (1 - r)',
            'S_∞ = $aStr / (1 - $rStr)',
            'S_∞ = $sInfStr',
          ],
        ),
      );
    }

    final finalStr = hasInf && sInf != null
        ? 'T_$n = $tnStr,   S_$n = $snStr,   S_∞ = ${_fmt(sInf, precision: precision)}'
        : 'T_$n = $tnStr,   S_$n = $snStr';

    return MathEvalResult(
      input: cmd,
      method: 'Geometric Progression (GP)',
      givenLines: [
        'First term: a = $aStr',
        'Common ratio: r = $rStr',
        'Number of terms: n = $n',
      ],
      unknownLine: hasInf
          ? 'Find T_$n, S_$n, and S_∞'
          : 'Find T_$n and S_$n',
      workSteps: workSteps,
      exactResult: finalStr,
      numericResult: '$tnStr, $snStr',
      isSymbolic: true,
    );
  }

  // ── 4. Sigma Series Summation: series(expr, k, start, end) ──────────────

  static MathEvalResult _handleSeries(String cmd, {required int precision}) {
    final parts = _splitArgs(cmd.substring(7, cmd.length - 1));
    if (parts.length < 4) {
      return MathEvalResult(
        input: cmd,
        method: 'Series Summation',
        exactResult: 'Use series(expr, k, start, end)',
        numericResult: 'Error',
        error: 'Provide term expression, index variable, start, and end: series(k^2 + 1, k, 1, 5).',
      );
    }
    final expr = parts[0];
    final v = parts[1].trim();
    final start = _evalConst(parts[2]).round();
    final end = _evalConst(parts[3]).round();
    if (end < start || (end - start) > 200) {
      return MathEvalResult(
        input: cmd,
        method: 'Series Summation',
        exactResult: 'Invalid bounds',
        numericResult: 'Error',
        error: 'Ensure start ≤ end and at most 200 terms.',
      );
    }

    final ast = MathParser(expr).parse().simplify();
    final vals = <double>[];
    final termLines = <String>[];
    var total = 0.0;
    for (var k = start; k <= end; k++) {
      final y = ast.eval({v: Complex(k.toDouble())}, degrees: false).re;
      vals.add(y);
      total += y;
      if (termLines.length < 6) {
        termLines.add('$v = $k:   a_$k = ${_fmt(y, precision: precision)}');
      }
    }
    if (vals.length > 6) {
      termLines.add('... (${vals.length - 6} more terms up to $v = $end)');
    }
    final totalStr = _fmt(total, precision: precision);
    final expanded = vals.length <= 6
        ? vals.map((e) => _fmt(e, precision: precision)).join(' + ')
        : '${_fmt(vals.first)} + ${_fmt(vals[1])} + ... + ${_fmt(vals.last)}';

    return MathEvalResult(
      input: cmd,
      method: 'Series Summation (Σ)',
      givenLines: [
        'General term: a_$v = ${ast.toExprString()}',
        'Limits: $v = $start to $end',
      ],
      unknownLine: 'Find S = Σ a_$v from $v = $start to $end',
      workSteps: [
        MathWorkStep(
          title: 'Evaluate each term by substituting $v = $start, ${start + 1}, ..., $end.',
          lines: termLines,
        ),
        MathWorkStep(
          title: 'Sum all terms.',
          lines: [
            'S = $expanded',
            'S = $totalStr',
          ],
        ),
      ],
      answerLabel: 'S',
      exactResult: totalStr,
      numericResult: totalStr,
      isSymbolic: true,
    );
  }

  // ── 5. Binomial Expansion: binomial(a, b, n) ─────────────────────────────

  static int _nCr(int n, int r) {
    if (r < 0 || r > n) return 0;
    var k = r;
    if (k > n - k) k = n - k;
    var res = 1;
    for (var i = 1; i <= k; i++) {
      res = res * (n - k + i) ~/ i;
    }
    return res;
  }

  static MathEvalResult _handleBinomial(String cmd) {
    final parts = _splitArgs(cmd.substring(9, cmd.length - 1));
    if (parts.length < 3) {
      return MathEvalResult(
        input: cmd,
        method: 'Binomial Expansion',
        exactResult: 'Use binomial(a, b, n)',
        numericResult: 'Error',
        error: 'Provide two terms and power n, e.g. binomial(x, 2, 4) for (x + 2)^4.',
      );
    }
    final aStr = parts[0];
    final bStr = parts[1];
    final n = _evalConst(parts[2]).round();
    if (n < 0 || n > 8) {
      return MathEvalResult(
        input: cmd,
        method: 'Binomial Expansion',
        exactResult: 'Enter 0 ≤ n ≤ 8',
        numericResult: 'Error',
        error: 'Power n must be an integer between 0 and 8.',
      );
    }

    final aNum = double.tryParse(aStr);
    final bNum = double.tryParse(bStr);
    final stepLines = <String>[];
    final outTerms = <String>[];

    for (var r = 0; r <= n; r++) {
      final coeff = _nCr(n, r);
      final pA = n - r;
      final pB = r;
      var numFactor = coeff.toDouble();
      final symParts = <String>[];

      if (pA > 0) {
        if (aNum != null) {
          numFactor *= math.pow(aNum, pA).toDouble();
        } else {
          symParts.add(pA == 1 ? aStr : '$aStr^$pA');
        }
      }
      if (pB > 0) {
        if (bNum != null) {
          numFactor *= math.pow(bNum, pB).toDouble();
        } else {
          symParts.add(pB == 1 ? bStr : '$bStr^$pB');
        }
      }

      final sym = symParts.join(' ');
      final termStr = _signedTerm(numFactor, sym, first: true);
      stepLines.add(
          'r = $r:   ${n}C$r · ($aStr)^$pA · ($bStr)^$pB = $termStr');
      outTerms.add(_signedTerm(numFactor, sym, first: r == 0));
    }

    final expanded = outTerms.join('').trim();
    final exprTitle = '($aStr + $bStr)^$n'.replaceAll('+ -', '- ');

    return MathEvalResult(
      input: cmd,
      method: 'Binomial Expansion',
      givenLines: ['Expression: $exprTitle', 'Power: n = $n'],
      unknownLine: 'Expand $exprTitle completely',
      workSteps: [
        MathWorkStep(
          title: 'State the Binomial Theorem.',
          lines: ['(a + b)^n = Σ nCr · a^(n - r) · b^r'],
        ),
        MathWorkStep(
          title: 'Calculate each term from r = 0 to r = $n.',
          lines: stepLines,
        ),
        MathWorkStep(
          title: 'Combine all simplified terms.',
          lines: ['$exprTitle = $expanded'],
        ),
      ],
      answerLabel: exprTitle,
      exactResult: expanded,
      numericResult: expanded,
      isSymbolic: true,
    );
  }

  // ── 6. Completing the Square: complete_square(a*x^2 + b*x + c) ──────────

  static MathEvalResult _handleCompleteSquare(
    String cmd, {
    required int precision,
  }) {
    final expr = cmd.substring(16, cmd.length - 1).trim();
    final ast = MathParser(expr).parse();
    double f(double x) => ast.eval({'x': Complex(x)}, degrees: false).re;
    final f0 = f(0);
    final f1 = f(1);
    final fm1 = f(-1);
    final a = (f1 + fm1 - 2 * f0) / 2.0;
    final b = (f1 - fm1) / 2.0;
    final c = f0;
    if (a.abs() < 1e-10) {
      return MathEvalResult(
        input: cmd,
        method: 'Completing the Square',
        exactResult: 'Not a quadratic',
        numericResult: 'Error',
        error: 'Enter a quadratic expression in x, e.g. complete_square(x^2 - 6*x + 5).',
      );
    }

    final p = b / (2 * a); // a(x + p)^2 + q
    final q = c - a * p * p;
    final vx = -p;
    final aStr = (a - 1).abs() < 1e-10
        ? ''
        : ((a + 1).abs() < 1e-10 ? '-' : _fmt(a));
    final inside = p >= 0 ? 'x + ${_fmt(p, precision: precision)}' : 'x - ${_fmt(-p, precision: precision)}';
    final qPart = q.abs() < 1e-10
        ? ''
        : (q > 0 ? ' + ${_fmt(q, precision: precision)}' : ' - ${_fmt(-q, precision: precision)}');
    final completed = '$aStr($inside)^2$qPart';
    final nature = a > 0 ? 'Minimum' : 'Maximum';

    return MathEvalResult(
      input: cmd,
      method: 'Completing the Square',
      givenLines: [
        'f(x) = ${ast.simplify().toExprString()}',
        'a = ${_fmt(a)},  b = ${_fmt(b)},  c = ${_fmt(c)}',
      ],
      unknownLine: 'Express f(x) in the form a(x + p)^2 + q and find the turning point',
      workSteps: [
        MathWorkStep(
          title: 'Find p = b / (2a), half the coefficient of x.',
          lines: [
            'p = ${_fmt(b)} / (2 × ${_fmt(a)}) = ${_fmt(p, precision: precision)}',
          ],
        ),
        MathWorkStep(
          title: 'Compute the constant term q = c - ap^2.',
          lines: [
            'q = ${_fmt(c)} - (${_fmt(a)})(${_fmt(p, precision: precision)})^2',
            'q = ${_fmt(q, precision: precision)}',
          ],
        ),
        MathWorkStep(
          title: 'Write in completed-square form and read off the vertex.',
          lines: [
            'f(x) = $completed',
            '$nature turning point: (${_fmt(vx, precision: precision)}, ${_fmt(q, precision: precision)})',
          ],
        ),
      ],
      answerLabel: 'f(x)',
      exactResult: '$completed   ($nature at (${_fmt(vx, precision: precision)}, ${_fmt(q, precision: precision)}))',
      numericResult: completed,
      isSymbolic: true,
    );
  }

  // ── 7. Cubic / Polynomial Roots (Factor Theorem) ─────────────────────────

  static MathEvalResult _handlePolyRoots(String cmd, {required int precision}) {
    final expr = cmd.substring(11, cmd.length - 1).trim();
    final ast = MathParser(expr).parse();
    double f(double x) => ast.eval({'x': Complex(x)}, degrees: false).re;

    // Extract cubic coefficients via finite differences at -1, 0, 1, 2
    final f0 = f(0);
    final f1 = f(1);
    final fm1 = f(-1);
    final f2 = f(2);
    final d = f0;
    final aPlusC = (f1 + fm1 - 2 * d) / 2.0; // b
    final bCoeff = aPlusC;
    final aPlusC2 = (f1 - fm1) / 2.0; // a + c
    final aCoeff = ((f2 - 4 * bCoeff - d) - 2 * aPlusC2) / 6.0;
    final cCoeff = aPlusC2 - aCoeff;

    if (aCoeff.abs() < 1e-8) {
      return MathEngine.evaluate('solve($expr = 0, x)', precision: precision);
    }

    // Search integer roots r in [-20, 20] via Factor Theorem
    int? r1;
    for (var cand = -20; cand <= 20; cand++) {
      if (f(cand.toDouble()).abs() < 1e-7) {
        r1 = cand;
        break;
      }
    }
    if (r1 == null) {
      return MathEngine.evaluate('solve($expr = 0, x)', precision: precision);
    }

    // Synthetic division by (x - r1): a*x^3 + b*x^2 + c*x + d = (x - r1)(qa*x^2 + qb*x + qc)
    final qa = aCoeff;
    final qb = bCoeff + qa * r1;
    final qc = cCoeff + qb * r1;
    final disc = qb * qb - 4 * qa * qc;

    final fac1 = r1 == 0 ? 'x' : (r1 > 0 ? '(x - $r1)' : '(x + ${-r1})');
    final quadStr =
        '${_signedTerm(qa, 'x^2', first: true)}${_signedTerm(qb, 'x')}${_signedTerm(qc, '')}';

    final workSteps = <MathWorkStep>[
      MathWorkStep(
        title: 'Test integer factors using the Factor Theorem f(r) = 0.',
        lines: [
          'f($r1) = 0',
          'Therefore $fac1 is a factor of f(x).',
        ],
      ),
      MathWorkStep(
        title: 'Divide f(x) by $fac1 to obtain the quadratic quotient.',
        lines: ['f(x) = $fac1($quadStr)'],
      ),
    ];

    String rootsOut;
    if (disc >= 0) {
      final s = math.sqrt(disc);
      final x2 = (-qb + s) / (2 * qa);
      final x3 = (-qb - s) / (2 * qa);
      final x2s = _fmt(x2, precision: precision);
      final x3s = _fmt(x3, precision: precision);
      workSteps.add(
        MathWorkStep(
          title: 'Solve the remaining quadratic factor $quadStr = 0.',
          lines: [
            'Δ = (${_fmt(qb)})^2 - 4(${_fmt(qa)})(${_fmt(qc)}) = ${_fmt(disc)}',
            'x_2 = $x2s,   x_3 = $x3s',
          ],
        ),
      );
      rootsOut = 'x = $r1,  $x2s,  $x3s';
    } else {
      final re = -qb / (2 * qa);
      final im = math.sqrt(-disc) / (2 * qa);
      final c1 = Complex(re, im).format(precision: precision);
      final c2 = Complex(re, -im).format(precision: precision);
      workSteps.add(
        MathWorkStep(
          title: 'Solve $quadStr = 0 (complex conjugate roots).',
          lines: ['Δ = ${_fmt(disc)} < 0', 'x_2 = $c1,   x_3 = $c2'],
        ),
      );
      rootsOut = 'x = $r1,  $c1,  $c2';
    }

    return MathEvalResult(
      input: cmd,
      method: 'Polynomial Factorisation & Roots',
      givenLines: ['f(x) = ${ast.simplify().toExprString()} = 0'],
      unknownLine: 'Factorise f(x) and find all roots x',
      workSteps: workSteps,
      exactResult: rootsOut,
      numericResult: rootsOut,
      isSymbolic: true,
    );
  }

  // ── 8. Partial Fractions: partial(numerator, factor1, factor2) ──────────

  static MathEvalResult _handlePartialFractions(
    String cmd, {
    required int precision,
  }) {
    final parts = _splitArgs(cmd.substring(8, cmd.length - 1));
    if (parts.length < 3) {
      return MathEvalResult(
        input: cmd,
        method: 'Partial Fractions',
        exactResult: 'Use partial(num, factor1, factor2)',
        numericResult: 'Error',
        error: 'Example: partial(5*x - 1, x - 2, x + 1) for (5x - 1) / ((x - 2)(x + 1)).',
      );
    }
    final numAst = MathParser(parts[0]).parse();
    final f1Ast = MathParser(parts[1]).parse();
    final f2Ast = MathParser(parts[2]).parse();

    double eval1(MathNode n, double x) => n.eval({'x': Complex(x)}, degrees: false).re;
    final a1 = eval1(f1Ast, 1) - eval1(f1Ast, 0);
    final b1 = eval1(f1Ast, 0);
    final a2 = eval1(f2Ast, 1) - eval1(f2Ast, 0);
    final b2 = eval1(f2Ast, 0);
    if (a1.abs() < 1e-10 || a2.abs() < 1e-10) {
      return MathEvalResult(
        input: cmd,
        method: 'Partial Fractions',
        exactResult: 'Linear factors required',
        numericResult: 'Error',
        error: 'Both denominator factors must be linear in x (e.g. x - 2 and x + 1).',
      );
    }

    final r1 = -b1 / a1;
    final r2 = -b2 / a2;
    if ((r1 - r2).abs() < 1e-9) {
      return MathEvalResult(
        input: cmd,
        method: 'Partial Fractions',
        exactResult: 'Factors must be distinct',
        numericResult: 'Error',
        error: 'The two linear factors must be distinct.',
      );
    }

    final valA = eval1(numAst, r1) / eval1(f2Ast, r1);
    final valB = eval1(numAst, r2) / eval1(f1Ast, r2);
    final aStr = _fmt(valA, precision: precision);
    final bStr = _fmt(valB, precision: precision);
    final f1s = parts[1];
    final f2s = parts[2];
    final decomposed = valB >= 0
        ? '$aStr / ($f1s) + $bStr / ($f2s)'
        : '$aStr / ($f1s) - ${_fmt(-valB, precision: precision)} / ($f2s)';

    return MathEvalResult(
      input: cmd,
      method: 'Partial Fractions',
      givenLines: ['Expression: (${parts[0]}) / (($f1s)($f2s))'],
      unknownLine: 'Decompose into A / ($f1s) + B / ($f2s)',
      workSteps: [
        MathWorkStep(
          title: 'Multiply both sides by the common denominator ($f1s)($f2s).',
          lines: ['${parts[0]} = A($f2s) + B($f1s)'],
        ),
        MathWorkStep(
          title: 'Substitute x = ${_fmt(r1)} to eliminate B and find A.',
          lines: [
            '${_fmt(eval1(numAst, r1))} = A(${_fmt(eval1(f2Ast, r1))})',
            'A = ${_fmt(eval1(numAst, r1))} / ${_fmt(eval1(f2Ast, r1))} = $aStr',
          ],
        ),
        MathWorkStep(
          title: 'Substitute x = ${_fmt(r2)} to eliminate A and find B.',
          lines: [
            '${_fmt(eval1(numAst, r2))} = B(${_fmt(eval1(f1Ast, r2))})',
            'B = ${_fmt(eval1(numAst, r2))} / ${_fmt(eval1(f1Ast, r2))} = $bStr',
          ],
        ),
      ],
      exactResult: decomposed,
      numericResult: 'A = $aStr, B = $bStr',
      isSymbolic: true,
    );
  }

  // ── 9. Vectors (2D & 3D): vec(a1, a2, a3; b1, b2, b3) ───────────────────

  static MathEvalResult _handleVectors(
    String cmd, {
    required bool degrees,
    required int precision,
  }) {
    final inner = cmd.substring(4, cmd.length - 1).trim();
    final vecParts = inner.split(';').map((e) => e.trim()).toList();
    if (vecParts.length != 2) {
      return MathEvalResult(
        input: cmd,
        method: 'Vector Analysis',
        exactResult: 'Use vec(a1, a2, a3; b1, b2, b3)',
        numericResult: 'Error',
        error: 'Separate two vectors with a semicolon, e.g. vec(3, 4, 0; 1, 2, 0).',
      );
    }
    final a = _splitArgs(vecParts[0]).map(_evalConst).toList();
    final b = _splitArgs(vecParts[1]).map(_evalConst).toList();
    while (a.length < 3) {
      a.add(0);
    }
    while (b.length < 3) {
      b.add(0);
    }

    final magA = math.sqrt(a[0] * a[0] + a[1] * a[1] + a[2] * a[2]);
    final magB = math.sqrt(b[0] * b[0] + b[1] * b[1] + b[2] * b[2]);
    final dot = a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
    final cx = a[1] * b[2] - a[2] * b[1];
    final cy = a[2] * b[0] - a[0] * b[2];
    final cz = a[0] * b[1] - a[1] * b[0];
    final cosTheta = (magA * magB) > 1e-12
        ? (dot / (magA * magB)).clamp(-1.0, 1.0)
        : 1.0;
    final angleRad = math.acos(cosTheta);
    final angleVal = degrees ? angleRad * 180 / math.pi : angleRad;
    final unit = degrees ? '°' : ' rad';

    final aFmt = '(${_fmt(a[0])}, ${_fmt(a[1])}, ${_fmt(a[2])})';
    final bFmt = '(${_fmt(b[0])}, ${_fmt(b[1])}, ${_fmt(b[2])})';
    final crossFmt = '(${_fmt(cx)}, ${_fmt(cy)}, ${_fmt(cz)})';

    return MathEvalResult(
      input: cmd,
      method: 'Vector Analysis (3D)',
      givenLines: ['a = $aFmt', 'b = $bFmt'],
      unknownLine: 'Find |a|, |b|, a · b, angle θ, and a × b',
      workSteps: [
        MathWorkStep(
          title: 'Compute the magnitudes |a| and |b|.',
          lines: [
            '|a| = √((${_fmt(a[0])})^2 + (${_fmt(a[1])})^2 + (${_fmt(a[2])})^2) = ${_fmt(magA, precision: precision)}',
            '|b| = √((${_fmt(b[0])})^2 + (${_fmt(b[1])})^2 + (${_fmt(b[2])})^2) = ${_fmt(magB, precision: precision)}',
          ],
        ),
        MathWorkStep(
          title: 'Compute the dot (scalar) product a · b.',
          lines: [
            'a · b = (${_fmt(a[0])})(${_fmt(b[0])}) + (${_fmt(a[1])})(${_fmt(b[1])}) + (${_fmt(a[2])})(${_fmt(b[2])})',
            'a · b = ${_fmt(dot, precision: precision)}',
          ],
        ),
        MathWorkStep(
          title: 'Find the angle θ between a and b.',
          lines: [
            'cos(θ) = (a · b) / (|a| · |b|) = ${_fmt(cosTheta, precision: 5)}',
            'θ = ${_fmt(angleVal, precision: 4)}$unit',
          ],
        ),
        MathWorkStep(
          title: 'Compute the cross (vector) product a × b.',
          lines: ['a × b = $crossFmt'],
        ),
      ],
      exactResult:
          'a · b = ${_fmt(dot)},   θ = ${_fmt(angleVal, precision: 4)}$unit,   a × b = $crossFmt',
      numericResult: _fmt(dot),
      isSymbolic: true,
    );
  }

  // ── 10. Complex Numbers (Polar & De Moivre): complex(a, b[, n]) ─────────

  static MathEvalResult _handleComplexPolar(
    String cmd, {
    required bool degrees,
    required int precision,
  }) {
    final parts = _splitArgs(cmd.substring(8, cmd.length - 1));
    if (parts.length < 2) {
      return MathEvalResult(
        input: cmd,
        method: 'Complex Numbers (Polar & De Moivre)',
        exactResult: 'Use complex(a, b) or complex(a, b, n)',
        numericResult: 'Error',
        error: 'Provide real part a and imaginary part b (optional power n): complex(3, 4, 2).',
      );
    }
    final a = _evalConst(parts[0]);
    final b = _evalConst(parts[1]);
    final n = parts.length >= 3 ? _evalConst(parts[2]).round() : 1;

    final r = math.sqrt(a * a + b * b);
    final thetaRad = math.atan2(b, a);
    final thetaVal = degrees ? thetaRad * 180 / math.pi : thetaRad;
    final unit = degrees ? '°' : ' rad';
    final zStr = Complex(a, b).format(precision: precision);
    final rStr = _fmt(r, precision: precision);
    final tStr = _fmt(thetaVal, precision: 4);

    final workSteps = <MathWorkStep>[
      MathWorkStep(
        title: 'Calculate the modulus r = |z|.',
        lines: [
          'r = √(a^2 + b^2)',
          'r = √((${_fmt(a)})^2 + (${_fmt(b)})^2) = $rStr',
        ],
      ),
      MathWorkStep(
        title: 'Calculate the principal argument θ = arg(z).',
        lines: [
          'θ = atan2(${_fmt(b)}, ${_fmt(a)}) = $tStr$unit',
        ],
      ),
      MathWorkStep(
        title: 'Write z in polar form r(cos θ + i sin θ).',
        lines: ['z = $rStr(cos($tStr$unit) + i sin($tStr$unit))'],
      ),
    ];

    var finalOut = 'r = $rStr,   θ = $tStr$unit';
    if (n != 1) {
      final rn = math.pow(r, n).toDouble();
      final ntRad = n * thetaRad;
      final resZ = Complex(rn * math.cos(ntRad), rn * math.sin(ntRad))
          .format(precision: precision);
      workSteps.add(
        MathWorkStep(
          title: "Apply De Moivre's Theorem for z^$n.",
          lines: [
            'z^$n = r^$n (cos(${n}θ) + i sin(${n}θ))',
            'z^$n = $resZ',
          ],
        ),
      );
      finalOut = 'z^$n = $resZ';
    }

    return MathEvalResult(
      input: cmd,
      method: n == 1 ? 'Complex Polar Form' : "Complex Polar & De Moivre's Theorem",
      givenLines: ['z = $zStr', if (n != 1) 'Power: n = $n'],
      unknownLine: n == 1
          ? 'Find modulus r, argument θ, and polar form of z'
          : 'Find modulus r, argument θ, and evaluate z^$n',
      workSteps: workSteps,
      exactResult: finalOut,
      numericResult: finalOut,
      isSymbolic: true,
    );
  }

  // ── 11. Permutations & Combinations: comb(n, r) / perm(n, r) ────────────

  static MathEvalResult _handleCombPerm(String cmd, {required bool isComb}) {
    final parts = _splitArgs(cmd.substring(5, cmd.length - 1));
    if (parts.length < 2) {
      return MathEvalResult(
        input: cmd,
        method: isComb ? 'Combinations (nCr)' : 'Permutations (nPr)',
        exactResult: isComb ? 'Use comb(n, r)' : 'Use perm(n, r)',
        numericResult: 'Error',
        error: 'Provide integers n and r with 0 ≤ r ≤ n.',
      );
    }
    final n = _evalConst(parts[0]).round();
    final r = _evalConst(parts[1]).round();
    if (n < 0 || r < 0 || r > n || n > 20) {
      return MathEvalResult(
        input: cmd,
        method: isComb ? 'Combinations (nCr)' : 'Permutations (nPr)',
        exactResult: 'Require 0 ≤ r ≤ n ≤ 20',
        numericResult: 'Error',
        error: 'Require integers 0 ≤ r ≤ n ≤ 20.',
      );
    }
    int fact(int k) {
      var acc = 1;
      for (var i = 2; i <= k; i++) {
        acc *= i;
      }
      return acc;
    }

    final nFact = fact(n);
    final diffFact = fact(n - r);
    final rFact = fact(r);
    final ans = isComb ? nFact ~/ (rFact * diffFact) : nFact ~/ diffFact;
    final label = isComb ? '${n}C$r' : '${n}P$r';

    return MathEvalResult(
      input: cmd,
      method: isComb ? 'Combinations (nCr)' : 'Permutations (nPr)',
      givenLines: ['n = $n', 'r = $r'],
      unknownLine: 'Evaluate $label',
      workSteps: [
        MathWorkStep(
          title: isComb
              ? 'State the combination formula.'
              : 'State the permutation formula.',
          lines: [
            isComb
                ? 'nCr = n! / (r!(n - r)!)'
                : 'nPr = n! / (n - r)!',
          ],
        ),
        MathWorkStep(
          title: 'Substitute n = $n and r = $r and simplify.',
          lines: isComb
              ? [
                  '$label = $n! / ($r! × ${n - r}!)',
                  '$label = $nFact / ($rFact × $diffFact)',
                  '$label = $ans',
                ]
              : [
                  '$label = $n! / ${n - r}!',
                  '$label = $nFact / $diffFact',
                  '$label = $ans',
                ],
        ),
      ],
      answerLabel: label,
      exactResult: '$ans',
      numericResult: '$ans',
      isSymbolic: true,
    );
  }

  // ── 12. Logarithm Change of Base: logbase(base, value) ──────────────────

  static MathEvalResult _handleLogBase(String cmd, {required int precision}) {
    final parts = _splitArgs(cmd.substring(8, cmd.length - 1));
    if (parts.length < 2) {
      return MathEvalResult(
        input: cmd,
        method: 'Logarithm Evaluation',
        exactResult: 'Use logbase(base, value)',
        numericResult: 'Error',
        error: 'Example: logbase(2, 32) evaluates log_2(32).',
      );
    }
    final b = _evalConst(parts[0]);
    final x = _evalConst(parts[1]);
    if (b <= 0 || (b - 1).abs() < 1e-10 || x <= 0) {
      return MathEvalResult(
        input: cmd,
        method: 'Logarithm Evaluation',
        exactResult: 'Undefined',
        numericResult: 'Undefined',
        error: 'Base must be positive (≠ 1) and value must be positive.',
      );
    }
    final lnX = math.log(x);
    final lnB = math.log(b);
    final ans = lnX / lnB;
    final ansStr = _fmt(ans, precision: precision);
    final label = 'log_${_fmt(b)}(${_fmt(x)})';

    return MathEvalResult(
      input: cmd,
      method: 'Logarithm (Change of Base)',
      givenLines: ['Base: b = ${_fmt(b)}', 'Argument: x = ${_fmt(x)}'],
      unknownLine: 'Evaluate $label',
      workSteps: [
        MathWorkStep(
          title: 'Apply the change-of-base law.',
          lines: [
            'log_b(x) = ln(x) / ln(b)',
            '$label = ln(${_fmt(x)}) / ln(${_fmt(b)})',
          ],
        ),
        MathWorkStep(
          title: 'Evaluate the natural logarithms and divide.',
          lines: [
            '$label = ${_fmt(lnX, precision: 6)} / ${_fmt(lnB, precision: 6)}',
            '$label = $ansStr',
          ],
        ),
      ],
      answerLabel: label,
      exactResult: ansStr,
      numericResult: ansStr,
      isSymbolic: true,
    );
  }

  // ── 13. Linear Inequality: ineq(3*x - 5 > 10) ───────────────────────────

  static MathEvalResult _handleInequality(String cmd, {required int precision}) {
    final body = cmd.substring(5, cmd.length - 1).trim();
    final opMatch = RegExp(r'(<=|>=|<|>)').firstMatch(body);
    if (opMatch == null) {
      return MathEvalResult(
        input: cmd,
        method: 'Linear Inequality',
        exactResult: 'Include <, <=, >, or >=',
        numericResult: 'Error',
        error: 'Example: ineq(3*x - 5 > 10) or -2*x + 4 <= 12.',
      );
    }
    final op = opMatch.group(0)!;
    final lhs = body.substring(0, opMatch.start).trim();
    final rhs = body.substring(opMatch.end).trim();
    final diffAst = MathParser('($lhs) - ($rhs)').parse();
    final f0 = diffAst.eval({'x': Complex.zero}, degrees: false).re;
    final f1 = diffAst.eval({'x': Complex.one}, degrees: false).re;
    final a = f1 - f0;
    final b = f0;
    if (a.abs() < 1e-10) {
      return MathEvalResult(
        input: cmd,
        method: 'Linear Inequality',
        exactResult: 'No x term found',
        numericResult: 'Error',
        error: 'Enter a linear inequality in x, e.g. ineq(3*x - 5 > 10).',
      );
    }

    final flipped = a < 0;
    final finalOp = flipped
        ? switch (op) {
            '<' => '>',
            '<=' => '>=',
            '>' => '<',
            '>=' => '<=',
            _ => op,
          }
        : op;
    final bound = -b / a;
    final boundStr = _fmt(bound, precision: precision);
    final prettyOp = finalOp.replaceAll('<=', '≤').replaceAll('>=', '≥');
    final origPrettyOp = op.replaceAll('<=', '≤').replaceAll('>=', '≥');

    return MathEvalResult(
      input: cmd,
      method: 'Linear Inequality',
      givenLines: ['Inequality: $lhs $origPrettyOp $rhs'],
      unknownLine: 'Find the range of values of x',
      workSteps: [
        MathWorkStep(
          title: 'Collect terms in x on the left and constants on the right.',
          lines: [
            '${_fmt(a)}x $origPrettyOp ${_fmt(-b)}',
          ],
        ),
        MathWorkStep(
          title: flipped
              ? 'Divide both sides by ${_fmt(a)} (reversing the inequality sign because ${_fmt(a)} < 0).'
              : 'Divide both sides by ${_fmt(a)}.',
          lines: [
            'x $prettyOp ${_fmt(-b)} / ${_fmt(a)}',
            'x $prettyOp $boundStr',
          ],
        ),
      ],
      exactResult: 'x $prettyOp $boundStr',
      numericResult: boundStr,
      isSymbolic: true,
    );
  }
}
