// lib/math/math_engine.dart
// Offline Symbolic & Numeric Mathematics Engine for Academia Hyper-Scientific Calculator.
// Pure Dart — zero external dependencies, zero network calls.

import 'dart:math' as math;
import 'cas_topics_engine.dart';

class Complex {
  final double re;
  final double im;
  const Complex(this.re, [this.im = 0.0]);

  static const zero = Complex(0, 0);
  static const one = Complex(1, 0);
  static const i = Complex(0, 1);

  bool get isReal => im.abs() < 1e-11;
  bool get isNaN => re.isNaN || im.isNaN;
  bool get isInfinite => re.isInfinite || im.isInfinite;

  double get abs => math.sqrt(re * re + im * im);
  double get arg => math.atan2(im, re);
  Complex get conj => Complex(re, -im);

  Complex operator +(Complex o) => Complex(re + o.re, im + o.im);
  Complex operator -(Complex o) => Complex(re - o.re, im - o.im);
  Complex operator -() => Complex(-re, -im);
  Complex operator *(Complex o) =>
      Complex(re * o.re - im * o.im, re * o.im + im * o.re);
  Complex operator /(Complex o) {
    final d = o.re * o.re + o.im * o.im;
    if (d == 0) return const Complex(double.nan, double.nan);
    return Complex((re * o.re + im * o.im) / d, (im * o.re - re * o.im) / d);
  }

  Complex pow(Complex exp) {
    if (re == 0 && im == 0) {
      if (exp.re == 0 && exp.im == 0) return one;
      if (exp.re < 0) return const Complex(double.nan, double.nan);
      return zero;
    }
    if (isReal && exp.isReal && re > 0) {
      return Complex(math.pow(re, exp.re).toDouble(), 0);
    }
    // z^w = exp(w * ln(z))
    final lnZ = ln();
    return (exp * lnZ).exp();
  }

  Complex exp() {
    final er = math.exp(re);
    return Complex(er * math.cos(im), er * math.sin(im));
  }

  Complex ln() => Complex(math.log(abs), arg);

  Complex sqrtC() {
    final r = abs;
    final theta = arg / 2.0;
    final sr = math.sqrt(r);
    return Complex(sr * math.cos(theta), sr * math.sin(theta));
  }

  String format({int precision = 10}) {
    if (isNaN || isInfinite) return 'Undefined';
    String fmt(double v) {
      if (v.abs() < 1e-12) return '0';
      if ((v - v.roundToDouble()).abs() < 1e-10 && v.abs() < 1e12) {
        return v.round().toString();
      }
      final s = v.toStringAsPrecision(precision);
      if (!s.contains('.') || s.contains('e')) return s;
      return s.replaceFirst(RegExp(r'\.?0+$'), '');
    }

    if (isReal) return fmt(re);
    final imAbs = im.abs();
    final imStr = (imAbs - 1.0).abs() < 1e-11 ? 'i' : '${fmt(imAbs)}i';
    if (re.abs() < 1e-12) return im < 0 ? '-$imStr' : imStr;
    return '${fmt(re)} ${im < 0 ? '-' : '+'} $imStr';
  }
}

class MathWorkStep {
  final String title;
  final String? rule;
  final List<String> lines;

  const MathWorkStep({
    required this.title,
    this.rule,
    required this.lines,
  });
}

class MathEvalResult {
  final String input;
  final String method;
  final List<String> givenLines;
  final String? unknownLine;
  final List<String> steps;
  final List<MathWorkStep> workSteps;
  final String? answerLabel;
  final String exactResult;
  final String numericResult;
  final bool isSymbolic;
  final String? error;

  const MathEvalResult({
    required this.input,
    required this.method,
    this.givenLines = const [],
    this.unknownLine,
    this.steps = const [],
    this.workSteps = const [],
    this.answerLabel,
    required this.exactResult,
    required this.numericResult,
    this.isSymbolic = false,
    this.error,
  });

  bool get hasError => error != null;
}

// ── Expression AST ───────────────────────────────────────────────────────────

abstract class MathNode {
  const MathNode();
  Complex eval(Map<String, Complex> vars, {bool degrees = true});
  MathNode diff(String v);
  MathNode simplify() => this;
  bool dependsOn(String v);
  int get precedence => 5;
  String toExprString();
}

class NumNode extends MathNode {
  final double value;
  const NumNode(this.value);

  @override
  Complex eval(Map<String, Complex> vars, {bool degrees = true}) =>
      Complex(value);

  @override
  MathNode diff(String v) => const NumNode(0);

  @override
  bool dependsOn(String v) => false;

  @override
  String toExprString() {
    if (value.abs() < 1e-12) return '0';
    if ((value - value.roundToDouble()).abs() < 1e-11 && value.abs() < 1e12) {
      return value.round().toString();
    }
    return value.toString();
  }
}

class VarNode extends MathNode {
  final String name;
  const VarNode(this.name);

  @override
  Complex eval(Map<String, Complex> vars, {bool degrees = true}) {
    if (name == 'π' || name == 'pi') return const Complex(math.pi);
    if (name == 'e') return const Complex(math.e);
    if (name == 'i') return Complex.i;
    if (vars.containsKey(name)) return vars[name]!;
    throw FormatException('Undefined variable "$name"');
  }

  @override
  MathNode diff(String v) => name == v ? const NumNode(1) : const NumNode(0);

  @override
  bool dependsOn(String v) => name == v;

  @override
  String toExprString() => name;
}

class BinOpNode extends MathNode {
  final String op;
  final MathNode left;
  final MathNode right;
  const BinOpNode(this.op, this.left, this.right);

  @override
  Complex eval(Map<String, Complex> vars, {bool degrees = true}) {
    final l = left.eval(vars, degrees: degrees);
    final r = right.eval(vars, degrees: degrees);
    return switch (op) {
      '+' => l + r,
      '-' => l - r,
      '*' => l * r,
      '/' => l / r,
      '^' => l.pow(r),
      _ => throw FormatException('Unknown op $op'),
    };
  }

  @override
  MathNode diff(String v) {
    final dl = left.diff(v);
    final dr = right.diff(v);
    switch (op) {
      case '+':
        return BinOpNode('+', dl, dr).simplify();
      case '-':
        return BinOpNode('-', dl, dr).simplify();
      case '*':
        // Product rule: f'g + fg'
        return BinOpNode('+', BinOpNode('*', dl, right), BinOpNode('*', left, dr))
            .simplify();
      case '/':
        // Quotient rule: (f'g - fg') / g^2
        return BinOpNode(
          '/',
          BinOpNode('-', BinOpNode('*', dl, right), BinOpNode('*', left, dr)),
          BinOpNode('^', right, const NumNode(2)),
        ).simplify();
      case '^':
        if (right is NumNode) {
          final n = (right as NumNode).value;
          return BinOpNode(
            '*',
            BinOpNode('*', NumNode(n), BinOpNode('^', left, NumNode(n - 1))),
            dl,
          ).simplify();
        }
        // Generalized: f^g * (g'*ln(f) + g*f'/f)
        return BinOpNode(
          '*',
          this,
          BinOpNode(
            '+',
            BinOpNode('*', dr, FnNode('ln', left)),
            BinOpNode('*', right, BinOpNode('/', dl, left)),
          ),
        ).simplify();
      default:
        return const NumNode(0);
    }
  }

  @override
  bool dependsOn(String v) => left.dependsOn(v) || right.dependsOn(v);

  @override
  int get precedence => switch (op) {
        '+' || '-' => 1,
        '*' || '/' => 2,
        '^' => 4,
        _ => 2,
      };

  @override
  MathNode simplify() {
    final l = left.simplify();
    final r = right.simplify();
    if (l is NumNode && r is NumNode) {
      final res = switch (op) {
        '+' => l.value + r.value,
        '-' => l.value - r.value,
        '*' => l.value * r.value,
        '/' => r.value == 0 ? double.nan : l.value / r.value,
        '^' => math.pow(l.value, r.value).toDouble(),
        _ => double.nan,
      };
      if (!res.isNaN && !res.isInfinite) return NumNode(res);
    }
    if (op == '+') {
      if (l is NumNode && l.value.abs() < 1e-12) return r;
      if (r is NumNode && r.value.abs() < 1e-12) return l;
      if (r is UnaryNode && r.op == '-') {
        return BinOpNode('-', l, r.child).simplify();
      }
      if (r is NumNode && r.value < 0) {
        return BinOpNode('-', l, NumNode(-r.value)).simplify();
      }
      if (r is BinOpNode && r.op == '*' && r.left is NumNode && (r.left as NumNode).value < 0) {
        final pos = BinOpNode('*', NumNode(-(r.left as NumNode).value), r.right).simplify();
        return BinOpNode('-', l, pos).simplify();
      }
    }
    if (op == '-') {
      if (r is NumNode && r.value.abs() < 1e-12) return l;
      if (l is NumNode && l.value.abs() < 1e-12) return UnaryNode('-', r).simplify();
      if (r is UnaryNode && r.op == '-') {
        return BinOpNode('+', l, r.child).simplify();
      }
      if (r is NumNode && r.value < 0) {
        return BinOpNode('+', l, NumNode(-r.value)).simplify();
      }
    }
    if (op == '*') {
      if ((l is NumNode && l.value.abs() < 1e-12) ||
          (r is NumNode && r.value.abs() < 1e-12)) {
        return const NumNode(0);
      }
      if (l is NumNode && (l.value - 1).abs() < 1e-12) return r;
      if (r is NumNode && (r.value - 1).abs() < 1e-12) return l;
      if (l is NumNode && (l.value + 1).abs() < 1e-12) {
        return UnaryNode('-', r).simplify();
      }
      if (r is NumNode && (r.value + 1).abs() < 1e-12) {
        return UnaryNode('-', l).simplify();
      }
      // Pull unary minuses out of products
      if (l is UnaryNode && l.op == '-' && r is UnaryNode && r.op == '-') {
        return BinOpNode('*', l.child, r.child).simplify();
      }
      if (l is UnaryNode && l.op == '-') {
        return UnaryNode('-', BinOpNode('*', l.child, r).simplify()).simplify();
      }
      if (r is UnaryNode && r.op == '-') {
        return UnaryNode('-', BinOpNode('*', l, r.child).simplify()).simplify();
      }
      // Put numeric coefficient in front: f(x) * 2 -> 2 * f(x)
      if (r is NumNode && l is! NumNode) {
        return BinOpNode('*', r, l).simplify();
      }
      // Fold nested numeric coefficients: c1 * (c2 * expr) -> (c1*c2) * expr
      if (l is NumNode && r is BinOpNode && r.op == '*' && r.left is NumNode) {
        return BinOpNode(
          '*',
          NumNode(l.value * (r.left as NumNode).value),
          r.right,
        ).simplify();
      }
      // (c1 * expr) * c2 -> handled above by moving c2 left, then folding!
      // (c1 * a) * (c2 * b) -> (c1*c2) * (a * b)
      if (l is BinOpNode &&
          l.op == '*' &&
          l.left is NumNode &&
          r is BinOpNode &&
          r.op == '*' &&
          r.left is NumNode) {
        return BinOpNode(
          '*',
          NumNode((l.left as NumNode).value * (r.left as NumNode).value),
          BinOpNode('*', l.right, r.right).simplify(),
        ).simplify();
      }
      // (c * a) * b -> c * (a * b)
      if (l is BinOpNode && l.op == '*' && l.left is NumNode && r is! NumNode) {
        return BinOpNode(
          '*',
          l.left,
          BinOpNode('*', l.right, r).simplify(),
        ).simplify();
      }
      // a * (c * b) -> c * (a * b)
      if (r is BinOpNode && r.op == '*' && r.left is NumNode && l is! NumNode) {
        return BinOpNode(
          '*',
          r.left,
          BinOpNode('*', l, r.right).simplify(),
        ).simplify();
      }
      // Combine simple same-variable powers: x * x -> x^2, x^a * x^b -> x^(a+b)
      if (l is VarNode && r is VarNode && l.name == r.name) {
        return BinOpNode('^', l, const NumNode(2));
      }
      if (l is BinOpNode &&
          l.op == '^' &&
          l.left is VarNode &&
          l.right is NumNode &&
          r is VarNode &&
          (l.left as VarNode).name == r.name) {
        return BinOpNode('^', l.left, NumNode((l.right as NumNode).value + 1))
            .simplify();
      }
      if (r is BinOpNode &&
          r.op == '^' &&
          r.left is VarNode &&
          r.right is NumNode &&
          l is VarNode &&
          (r.left as VarNode).name == l.name) {
        return BinOpNode('^', r.left, NumNode((r.right as NumNode).value + 1))
            .simplify();
      }
      // a * (1 / b) -> a / b, (1 / b) * a -> a / b
      if (r is BinOpNode &&
          r.op == '/' &&
          r.left is NumNode &&
          (r.left as NumNode).value == 1) {
        return BinOpNode('/', l, r.right).simplify();
      }
      if (l is BinOpNode &&
          l.op == '/' &&
          l.left is NumNode &&
          (l.left as NumNode).value == 1) {
        return BinOpNode('/', r, l.right).simplify();
      }
    }
    if (op == '/') {
      if (l is NumNode && l.value.abs() < 1e-12) return const NumNode(0);
      if (r is NumNode && (r.value - 1).abs() < 1e-12) return l;
      if (r is NumNode && (r.value + 1).abs() < 1e-12) {
        return UnaryNode('-', l).simplify();
      }
    }
    if (op == '^') {
      if (r is NumNode && r.value.abs() < 1e-12) return const NumNode(1);
      if (r is NumNode && (r.value - 1).abs() < 1e-12) return l;
      if (l is NumNode && l.value.abs() < 1e-12) return const NumNode(0);
      if (l is NumNode && (l.value - 1).abs() < 1e-12) return const NumNode(1);
    }
    return BinOpNode(op, l, r);
  }

  String _wrapChild(MathNode child, {required bool isRight}) {
    final s = child.toExprString();
    if (child is BinOpNode) {
      if (child.precedence < precedence) return '($s)';
      if (isRight && child.precedence == precedence && (op == '-' || op == '/' || op == '^')) {
        return '($s)';
      }
      if (!isRight && op == '^' && child.op == '^') {
        return '($s)';
      }
    }
    if (child is UnaryNode && child.op == '-' && op == '^' && !isRight) {
      return '($s)';
    }
    return s;
  }

  @override
  String toExprString() {
    final l = left;
    final r = right;
    if (op == '*') {
      final lStr = _wrapChild(l, isRight: false);
      final rStr = _wrapChild(r, isRight: true);
      // Clean textbook implicit multiplication:
      // 3x, 3x^2, 3sin(x), 3(x + 1), x^2 sin(x), x^3 cos(x), 4e^(2x)
      if (l is NumNode) {
        if (r is VarNode ||
            (r is BinOpNode && r.op == '^' && r.left is! NumNode) ||
            (r is BinOpNode && (r.op == '+' || r.op == '-'))) {
          return '$lStr$rStr';
        }
        if (r is FnNode) {
          return '$lStr$rStr';
        }
        if (r is BinOpNode && r.op == '*') {
          // e.g. 3 * (x^2 * sin(x)) -> 3x^2 sin(x)
          return '$lStr$rStr';
        }
      }
      if (r is FnNode || r is VarNode || (r is BinOpNode && r.op == '^')) {
        if (l is! NumNode && r is! NumNode) {
          return '$lStr $rStr';
        }
      }
      return '$lStr · $rStr';
    }
    if (op == '^') {
      final lStr = _wrapChild(l, isRight: false);
      final rStr = _wrapChild(r, isRight: true);
      return '$lStr^$rStr';
    }
    if (op == '/') {
      final lStr = _wrapChild(l, isRight: false);
      final rStr = _wrapChild(r, isRight: true);
      return '$lStr / $rStr';
    }
    final lStr = _wrapChild(l, isRight: false);
    final rStr = _wrapChild(r, isRight: true);
    return '$lStr $op $rStr';
  }
}

class UnaryNode extends MathNode {
  final String op;
  final MathNode child;
  const UnaryNode(this.op, this.child);

  @override
  Complex eval(Map<String, Complex> vars, {bool degrees = true}) {
    final v = child.eval(vars, degrees: degrees);
    if (op == '-') return -v;
    if (op == '!') {
      if (!v.isReal || v.re < 0 || v.re > 170) {
        return const Complex(double.nan);
      }
      final n = v.re.round();
      var acc = 1.0;
      for (var k = 2; k <= n; k++) {
        acc *= k;
      }
      return Complex(acc);
    }
    if (op == '%') return v / const Complex(100);
    return v;
  }

  @override
  MathNode diff(String v) =>
      op == '-' ? UnaryNode('-', child.diff(v)).simplify() : const NumNode(0);

  @override
  bool dependsOn(String v) => child.dependsOn(v);

  @override
  int get precedence => 3;

  @override
  MathNode simplify() {
    final c = child.simplify();
    if (op == '-') {
      if (c is NumNode) return NumNode(-c.value);
      if (c is UnaryNode && c.op == '-') return c.child;
    }
    return UnaryNode(op, c);
  }

  @override
  String toExprString() {
    if (op == '-') {
      final s = child.toExprString();
      if (child is BinOpNode && (child as BinOpNode).precedence < precedence) {
        return '-($s)';
      }
      return '-$s';
    }
    return '${child.toExprString()}$op';
  }
}

class FnNode extends MathNode {
  final String name;
  final MathNode arg;
  const FnNode(this.name, this.arg);

  @override
  Complex eval(Map<String, Complex> vars, {bool degrees = true}) {
    final z = arg.eval(vars, degrees: degrees);
    final x = z.re;
    final toRad = degrees ? math.pi / 180.0 : 1.0;
    final fromRad = degrees ? 180.0 / math.pi : 1.0;

    if (!z.isReal || (name == 'sqrt' && x < 0)) {
      return switch (name) {
        'exp' => z.exp(),
        'ln' => z.ln(),
        'sqrt' => z.sqrtC(),
        'abs' => Complex(z.abs),
        'sin' => ((Complex.i * z).exp() - (-Complex.i * z).exp()) /
            const Complex(0, 2),
        'cos' =>
          ((Complex.i * z).exp() + (-Complex.i * z).exp()) / const Complex(2),
        _ => throw FormatException('$name unsupported on complex values'),
      };
    }

    return Complex(switch (name) {
      'sin' => math.sin(x * toRad),
      'cos' => math.cos(x * toRad),
      'tan' => math.tan(x * toRad),
      'asin' => math.asin(x) * fromRad,
      'acos' => math.acos(x) * fromRad,
      'atan' => math.atan(x) * fromRad,
      'sinh' => (math.exp(x) - math.exp(-x)) / 2,
      'cosh' => (math.exp(x) + math.exp(-x)) / 2,
      'tanh' => (math.exp(x) - math.exp(-x)) / (math.exp(x) + math.exp(-x)),
      'asinh' => math.log(x + math.sqrt(x * x + 1)),
      'acosh' => math.log(x + math.sqrt(x * x - 1)),
      'atanh' => 0.5 * math.log((1 + x) / (1 - x)),
      'ln' => x <= 0 ? double.nan : math.log(x),
      'log' => x <= 0 ? double.nan : math.log(x) / math.ln10,
      'exp' => math.exp(x),
      'sqrt' => x < 0 ? returnComplexSqrt(x) : math.sqrt(x),
      'cbrt' => x < 0 ? -math.pow(-x, 1 / 3).toDouble() : math.pow(x, 1 / 3).toDouble(),
      'abs' => x.abs(),
      'floor' => x.floorToDouble(),
      'ceil' => x.ceilToDouble(),
      _ => throw FormatException('Unknown function "$name"'),
    });
  }

  double returnComplexSqrt(double x) => double.nan;

  @override
  MathNode diff(String v) {
    final du = arg.diff(v);
    final inner = switch (name) {
      'sin' => FnNode('cos', arg),
      'cos' => UnaryNode('-', FnNode('sin', arg)),
      'tan' => BinOpNode(
          '/', const NumNode(1), BinOpNode('^', FnNode('cos', arg), const NumNode(2))),
      'exp' => FnNode('exp', arg),
      'ln' => BinOpNode('/', const NumNode(1), arg),
      'sqrt' =>
        BinOpNode('/', const NumNode(1), BinOpNode('*', const NumNode(2), FnNode('sqrt', arg))),
      _ => const NumNode(0),
    };
    return BinOpNode('*', inner, du).simplify();
  }

  @override
  bool dependsOn(String v) => arg.dependsOn(v);

  @override
  MathNode simplify() => FnNode(name, arg.simplify());

  @override
  String toExprString() => '$name(${arg.toExprString()})';
}

// ── Parser ───────────────────────────────────────────────────────────────────

class MathParser {
  final String _s;
  int _pos = 0;

  static const _fns = {
    'asinh', 'acosh', 'atanh', 'asin', 'acos', 'atan',
    'sinh', 'cosh', 'tanh', 'sin', 'cos', 'tan',
    'sqrt', 'cbrt', 'floor', 'ceil', 'abs', 'exp', 'ln', 'log',
  };

  MathParser(String raw)
      : _s = raw
            .replaceAll('×', '*')
            .replaceAll('÷', '/')
            .replaceAll('−', '-')
            .replaceAll('√', 'sqrt')
            .replaceAll(' ', '');

  MathNode parse() {
    if (_s.isEmpty) throw const FormatException('Empty expression');
    final node = _parseAddSub();
    if (_pos < _s.length) {
      throw FormatException('Unexpected character "${_s[_pos]}"');
    }
    return node;
  }

  MathNode _parseAddSub() {
    var left = _parseMulDiv();
    while (_pos < _s.length) {
      final ch = _s[_pos];
      if (ch == '+' || ch == '-') {
        _pos++;
        left = BinOpNode(ch, left, _parseMulDiv());
      } else {
        break;
      }
    }
    return left;
  }

  MathNode _parseMulDiv() {
    var left = _parseUnary();
    while (_pos < _s.length) {
      final ch = _s[_pos];
      if (ch == '*' || ch == '/') {
        _pos++;
        left = BinOpNode(ch, left, _parseUnary());
      } else if (ch == '(' || ch == 'π' || _isAlpha(ch)) {
        // Implicit multiplication: 2x, 2(x+1), (a)(b), 2sin(x)
        left = BinOpNode('*', left, _parseUnary());
      } else {
        break;
      }
    }
    return left;
  }

  MathNode _parseUnary() {
    if (_pos < _s.length && _s[_pos] == '-') {
      _pos++;
      return UnaryNode('-', _parseUnary());
    }
    if (_pos < _s.length && _s[_pos] == '+') {
      _pos++;
      return _parseUnary();
    }
    return _parsePower();
  }

  MathNode _parsePower() {
    final base = _parsePostfix();
    if (_pos < _s.length && _s[_pos] == '^') {
      _pos++;
      return BinOpNode('^', base, _parseUnary());
    }
    return base;
  }

  MathNode _parsePostfix() {
    var node = _parsePrimary();
    while (_pos < _s.length && (_s[_pos] == '!' || _s[_pos] == '%')) {
      node = UnaryNode(_s[_pos], node);
      _pos++;
    }
    return node;
  }

  MathNode _parsePrimary() {
    if (_pos >= _s.length) throw const FormatException('Unexpected end');
    if (_s[_pos] == '(') {
      _pos++;
      final inner = _parseAddSub();
      if (_pos >= _s.length || _s[_pos] != ')') {
        throw const FormatException('Missing closing parenthesis');
      }
      _pos++;
      return inner;
    }
    if (_s[_pos] == 'π') {
      _pos++;
      return const VarNode('π');
    }
    final numMatch =
        RegExp(r'^(\d+(\.\d*)?|\.\d+)').matchAsPrefix(_s.substring(_pos));
    if (numMatch != null) {
      _pos += numMatch.group(0)!.length;
      return NumNode(double.parse(numMatch.group(0)!));
    }
    final idMatch = RegExp(r'^[a-zA-Z_]+').matchAsPrefix(_s.substring(_pos));
    if (idMatch != null) {
      final id = idMatch.group(0)!;
      if (_fns.contains(id) &&
          _pos + id.length < _s.length &&
          _s[_pos + id.length] == '(') {
        _pos += id.length + 1;
        final arg = _parseAddSub();
        if (_pos >= _s.length || _s[_pos] != ')') {
          throw FormatException('Missing ")" after $id(');
        }
        _pos++;
        return FnNode(id, arg);
      }
      _pos += id.length;
      return VarNode(id);
    }
    throw FormatException('Invalid token at "${_s.substring(_pos)}"');
  }

  bool _isAlpha(String c) => RegExp(r'[a-zA-Z_]').hasMatch(c);
}

// ── High-Level CAS & Numerical Operations ────────────────────────────────────

class MathEngine {
  MathEngine._();

  static MathEvalResult evaluate(
    String raw, {
    Map<String, Complex> vars = const {},
    bool degrees = true,
    int precision = 10,
  }) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return const MathEvalResult(
        input: '',
        method: 'Empty',
        exactResult: '0',
        numericResult: '0',
      );
    }

    try {
      // Extended offline CAS topics (simultaneous equations, AP/GP, series,
      // binomial, completing the square, cubic roots, partial fractions,
      // vectors, complex polar/De Moivre, nCr/nPr, log base, inequalities).
      final extended = CasTopicsEngine.tryEvaluate(
        trimmed,
        degrees: degrees,
        precision: precision,
      );
      if (extended != null) return extended;

      // Command routing: diff(...), integrate(...), solve(...), limit(...), factor(...), gcd(...), lcm(...)
      if (trimmed.startsWith('diff(') && trimmed.endsWith(')')) {
        return _handleDiff(trimmed);
      }
      if (trimmed.startsWith('integrate(') && trimmed.endsWith(')')) {
        return _handleIntegrate(trimmed, degrees: degrees, precision: precision);
      }
      if (trimmed.startsWith('solve(') && trimmed.endsWith(')')) {
        return _handleSolve(trimmed, precision: precision);
      }
      if (trimmed.startsWith('limit(') && trimmed.endsWith(')')) {
        return _handleLimit(trimmed, precision: precision);
      }
      if (trimmed.startsWith('taylor(') && trimmed.endsWith(')')) {
        return _handleTaylor(trimmed, precision: precision);
      }
      if (trimmed.startsWith('factor(') && trimmed.endsWith(')')) {
        return _handleFactor(trimmed);
      }
      if (trimmed.startsWith('gcd(') && trimmed.endsWith(')')) {
        return _handleGcdLcm(trimmed, isGcd: true);
      }
      if (trimmed.startsWith('lcm(') && trimmed.endsWith(')')) {
        return _handleGcdLcm(trimmed, isGcd: false);
      }
      if (trimmed.contains('=')) {
        return _handleSolve('solve($trimmed, x)', precision: precision);
      }

      final ast = MathParser(trimmed).parse();
      final val = ast.eval(vars, degrees: degrees);
      final formatted = val.format(precision: precision);
      return MathEvalResult(
        input: trimmed,
        method: 'Direct Evaluation (${degrees ? 'DEG' : 'RAD'})',
        exactResult: formatted,
        numericResult: formatted,
      );
    } catch (e) {
      return MathEvalResult(
        input: trimmed,
        method: 'Evaluation Error',
        exactResult: 'Error',
        numericResult: 'Error',
        error: e.toString().replaceFirst('FormatException: ', ''),
      );
    }
  }

  static String _derivSymbol(String v, int order) {
    if (order <= 1) return 'dy/d$v';
    return 'd^${order}y/d$v^$order';
  }

  static String _ordinalLabel(int k) => switch (k) {
        1 => '1st',
        2 => '2nd',
        3 => '3rd',
        _ => '${k}th',
      };

  static List<(String sign, MathNode term)> _flattenAddSub(MathNode node) {
    if (node is BinOpNode && (node.op == '+' || node.op == '-')) {
      final left = _flattenAddSub(node.left);
      final right = _flattenAddSub(node.right);
      if (node.op == '-') {
        return [
          ...left,
          ...right.map((t) => (t.$1 == '+' ? '-' : '+', t.$2)),
        ];
      }
      return [...left, ...right];
    }
    if (node is UnaryNode && node.op == '-') {
      return [('-', node.child)];
    }
    return [('+', node)];
  }

  static String _outerFnDerivLabel(String fnName, String uVar) =>
      switch (fnName) {
        'sin' => 'cos($uVar)',
        'cos' => '-sin($uVar)',
        'tan' => '1 / cos^2($uVar)',
        'exp' => 'exp($uVar)',
        'ln' => '1 / $uVar',
        'sqrt' => '1 / (2√($uVar))',
        _ => "d/d$uVar ($fnName($uVar))",
      };

  static String _formatFactorProduct(MathNode a, MathNode b) {
    final aStr = a is BinOpNode && a.precedence < 2
        ? '(${a.toExprString()})'
        : a.toExprString();
    final bStr = b is BinOpNode && b.precedence < 2
        ? '(${b.toExprString()})'
        : b.toExprString();
    if (a is NumNode && (b is VarNode || b is FnNode)) return '$aStr$bStr';
    if (b is NumNode && a is! NumNode) return '$bStr · $aStr';
    if (a is! NumNode && (b is FnNode || b is VarNode)) return '$aStr $bStr';
    return '$aStr · $bStr';
  }

  static List<MathWorkStep> _buildSingleOrderDiffSteps(
    MathNode node,
    String v,
    String lhsSymbol, {
    String? prefix,
  }) {
    final p = prefix == null ? '' : '$prefix — ';
    final deriv = node.diff(v).simplify();
    final derivStr = deriv.toExprString();
    final exprStr = node.toExprString();

    // 1. Constant (independent of v)
    if (!node.dependsOn(v)) {
      return [
        MathWorkStep(
          title: '${p}Apply the constant rule (the derivative of a constant is zero).',
          lines: [
            'd/d$v (c) = 0',
            '$lhsSymbol = d/d$v ($exprStr)',
            '$lhsSymbol = 0',
          ],
        ),
      ];
    }

    // 2. Bare variable x
    if (node is VarNode && node.name == v) {
      return [
        MathWorkStep(
          title: '${p}Differentiate $v with respect to $v.',
          lines: [
            'd/d$v ($v) = 1',
            '$lhsSymbol = 1',
          ],
        ),
      ];
    }

    // 3. Pure Power Rule: x^n
    if (node is BinOpNode &&
        node.op == '^' &&
        node.left is VarNode &&
        (node.left as VarNode).name == v &&
        node.right is NumNode) {
      final n = (node.right as NumNode).value;
      final nStr = NumNode(n).toExprString();
      return [
        MathWorkStep(
          title: '${p}Apply the power rule.',
          lines: [
            'd/d$v ($v^n) = n$v^(n - 1)',
            '$lhsSymbol = $nStr · $v^($nStr - 1)',
            '$lhsSymbol = $derivStr',
          ],
        ),
      ];
    }

    // 4. Composite Power Rule (Chain Rule): (g(x))^n
    if (node is BinOpNode &&
        node.op == '^' &&
        node.left.dependsOn(v) &&
        node.right is NumNode) {
      final g = node.left;
      final n = (node.right as NumNode).value;
      final nStr = NumNode(n).toExprString();
      final nm1Str = NumNode(n - 1).toExprString();
      final dg = g.diff(v).simplify();
      final gStr = g.toExprString();
      final dgStr = dg.toExprString();
      return [
        MathWorkStep(
          title: '${p}Identify the composite power and set up the chain rule.',
          lines: [
            'dy/d$v = dy/du · du/d$v',
            'Let u = $gStr',
            'Then y = u^$nStr',
          ],
        ),
        MathWorkStep(
          title: '${p}Differentiate the outer and inner expressions separately.',
          lines: [
            'dy/du = ${nStr}u^$nm1Str',
            'dy/du = $nStr($gStr)^$nm1Str',
            'du/d$v = d/d$v ($gStr)',
            'du/d$v = $dgStr',
          ],
        ),
        MathWorkStep(
          title: '${p}Multiply the derivatives and simplify.',
          lines: [
            '$lhsSymbol = $nStr($gStr)^$nm1Str · $dgStr',
            if ('$nStr($gStr)^$nm1Str · $dgStr' != derivStr)
              '$lhsSymbol = $derivStr',
          ],
        ),
      ];
    }

    // 5. Sum / Difference Rule
    if (node is BinOpNode && (node.op == '+' || node.op == '-')) {
      final terms = _flattenAddSub(node);
      final termLines = <String>['d/d$v (u ± w) = du/d$v ± dw/d$v'];
      final derivParts = <String>[];
      for (var i = 0; i < terms.length; i++) {
        final (sign, t) = terms[i];
        final dt = t.diff(v).simplify();
        final tStr = t.toExprString();
        final dtStr = dt.toExprString();
        termLines.add('d/d$v ($tStr) = $dtStr');
        if (i == 0) {
          derivParts.add(sign == '-' ? '-($dtStr)' : dtStr);
        } else {
          derivParts.add('$sign $dtStr');
        }
      }
      final joined = derivParts.join(' ');
      return [
        MathWorkStep(
          title: '${p}Differentiate each term separately using the sum and difference rule.',
          lines: termLines,
        ),
        MathWorkStep(
          title: '${p}Combine the terms and simplify.',
          lines: [
            '$lhsSymbol = $joined',
            if (joined != derivStr) '$lhsSymbol = $derivStr',
          ],
        ),
      ];
    }

    // 6. Constant Multiple Rule: c * f(x) or f(x) * c
    if (node is BinOpNode &&
        node.op == '*' &&
        (!node.left.dependsOn(v) || !node.right.dependsOn(v))) {
      final cNode = !node.left.dependsOn(v) ? node.left : node.right;
      final fNode = !node.left.dependsOn(v) ? node.right : node.left;
      final cStr = cNode.toExprString();
      final fStr = fNode.toExprString();
      final df = fNode.diff(v).simplify();
      final dfStr = df.toExprString();
      final needsParens =
          df is BinOpNode && (df.op == '+' || df.op == '-') || df is UnaryNode;
      final subLine =
          '$lhsSymbol = $cStr · ${needsParens ? '($dfStr)' : dfStr}';
      return [
        MathWorkStep(
          title: '${p}Factor out the constant multiple $cStr.',
          lines: [
            'd/d$v (c · u) = c · du/d$v',
            '$lhsSymbol = $cStr · d/d$v ($fStr)',
          ],
        ),
        MathWorkStep(
          title: '${p}Differentiate $fStr and multiply by $cStr.',
          lines: [
            'd/d$v ($fStr) = $dfStr',
            subLine,
            if (subLine != '$lhsSymbol = $derivStr') '$lhsSymbol = $derivStr',
          ],
        ),
      ];
    }

    // 7. Product Rule: u(x) * w(x)
    if (node is BinOpNode && node.op == '*') {
      final u = node.left;
      final w = node.right;
      final du = u.diff(v).simplify();
      final dw = w.diff(v).simplify();
      final uStr = u.toExprString();
      final wStr = w.toExprString();
      final duStr = du.toExprString();
      final dwStr = dw.toExprString();
      final termA = _formatFactorProduct(u, dw);
      final termB = _formatFactorProduct(w, du);
      final subLine = '$lhsSymbol = $termA + $termB';
      return [
        MathWorkStep(
          title: '${p}Identify the two factors and state the product rule.',
          lines: [
            'd/d$v (u · w) = u dw/d$v + w du/d$v',
            'Let u = $uStr',
            'Let w = $wStr',
          ],
        ),
        MathWorkStep(
          title: '${p}Differentiate u and w separately.',
          lines: [
            'du/d$v = d/d$v ($uStr)',
            'du/d$v = $duStr',
            'dw/d$v = d/d$v ($wStr)',
            'dw/d$v = $dwStr',
          ],
        ),
        MathWorkStep(
          title: '${p}Substitute into the product rule formula.',
          lines: [subLine],
        ),
        MathWorkStep(
          title: '${p}Rearrange and simplify.',
          lines: [
            '$lhsSymbol = $derivStr',
          ],
        ),
      ];
    }

    // 8. Quotient Rule: u(x) / w(x)
    if (node is BinOpNode && node.op == '/') {
      final u = node.left;
      final w = node.right;
      if (!w.dependsOn(v)) {
        final du = u.diff(v).simplify();
        return [
          MathWorkStep(
            title: '${p}Keep the constant denominator and differentiate the numerator.',
            lines: [
              '$lhsSymbol = (d/d$v (${u.toExprString()})) / ${w.toExprString()}',
              '$lhsSymbol = ${du.toExprString()} / ${w.toExprString()}',
              if ('${du.toExprString()} / ${w.toExprString()}' != derivStr)
                '$lhsSymbol = $derivStr',
            ],
          ),
        ];
      }
      final du = u.diff(v).simplify();
      final dw = w.diff(v).simplify();
      final uStr = u.toExprString();
      final wStr = w.toExprString();
      final duStr = du.toExprString();
      final dwStr = dw.toExprString();
      final termA = _formatFactorProduct(w, du);
      final termB = _formatFactorProduct(u, dw);
      return [
        MathWorkStep(
          title: '${p}Identify numerator and denominator and state the quotient rule.',
          lines: [
            'd/d$v (u / w) = (w du/d$v - u dw/d$v) / w^2',
            'Let u = $uStr',
            'Let w = $wStr',
          ],
        ),
        MathWorkStep(
          title: '${p}Differentiate u and w separately.',
          lines: [
            'du/d$v = $duStr',
            'dw/d$v = $dwStr',
          ],
        ),
        MathWorkStep(
          title: '${p}Substitute into the quotient rule and simplify.',
          lines: [
            '$lhsSymbol = ($termA - $termB) / ($wStr)^2',
            '$lhsSymbol = $derivStr',
          ],
        ),
      ];
    }

    // 9. Standard function or Chain Rule: fn(g(x))
    if (node is FnNode) {
      if (node.arg is VarNode && (node.arg as VarNode).name == v) {
        return [
          MathWorkStep(
            title: '${p}Apply the standard derivative rule for ${node.name}($v).',
            lines: [
              'd/d$v (${node.name}($v)) = ${_outerFnDerivLabel(node.name, v)}',
              '$lhsSymbol = $derivStr',
            ],
          ),
        ];
      }
      final g = node.arg;
      final dg = g.diff(v).simplify();
      final gStr = g.toExprString();
      final dgStr = dg.toExprString();
      final outerWithU = _outerFnDerivLabel(node.name, 'u');
      final outerWithG = _outerFnDerivLabel(node.name, gStr);
      return [
        MathWorkStep(
          title: '${p}Identify the inner and outer functions and state the chain rule.',
          lines: [
            'dy/d$v = dy/du · du/d$v',
            'Let u = $gStr',
            'Then y = ${node.name}(u)',
          ],
        ),
        MathWorkStep(
          title: '${p}Differentiate the outer and inner functions separately.',
          lines: [
            'dy/du = $outerWithU',
            'dy/du = $outerWithG',
            'du/d$v = d/d$v ($gStr)',
            'du/d$v = $dgStr',
          ],
        ),
        MathWorkStep(
          title: '${p}Multiply and simplify.',
          lines: [
            '$lhsSymbol = $outerWithG · $dgStr',
            if ('$outerWithG · $dgStr' != derivStr) '$lhsSymbol = $derivStr',
          ],
        ),
      ];
    }

    // 10. Negative sign
    if (node is UnaryNode && node.op == '-') {
      final innerD = node.child.diff(v).simplify();
      return [
        MathWorkStep(
          title: '${p}Factor out the negative sign and differentiate.',
          lines: [
            '$lhsSymbol = -d/d$v (${node.child.toExprString()})',
            '$lhsSymbol = -(${innerD.toExprString()})',
            '$lhsSymbol = $derivStr',
          ],
        ),
      ];
    }

    return [
      MathWorkStep(
        title: '${p}Differentiate with respect to $v.',
        lines: [
          '$lhsSymbol = $derivStr',
        ],
      ),
    ];
  }

  static MathEvalResult _handleDiff(String cmd) {
    final inner = cmd.substring(5, cmd.length - 1);
    final parts = _splitArgs(inner);
    final exprStr = parts[0];
    final variable = parts.length > 1 ? parts[1].trim() : 'x';
    final order =
        (parts.length > 2 ? (int.tryParse(parts[2].trim()) ?? 1) : 1).clamp(1, 5);
    var node = MathParser(exprStr).parse().simplify();

    final givenLines = <String>[
      'y = ${node.toExprString()}',
      'Independent variable: $variable',
      if (order > 1) 'Order of differentiation: ${_ordinalLabel(order)} derivative',
    ];
    final unknownLine = 'Find ${_derivSymbol(variable, order)}';

    final workSteps = <MathWorkStep>[];
    final legacySteps = <String>['y = ${node.toExprString()}'];

    for (var k = 1; k <= order; k++) {
      final lhs = _derivSymbol(variable, k);
      final prefix = order > 1 ? '${_ordinalLabel(k)} derivative' : null;
      workSteps.addAll(
        _buildSingleOrderDiffSteps(node, variable, lhs, prefix: prefix),
      );
      node = node.diff(variable).simplify();
      legacySteps.add('$lhs = ${node.toExprString()}');
    }

    final out = node.toExprString();
    final methodLabel = order == 1
        ? 'Differentiation'
        : '${_ordinalLabel(order)}-Order Differentiation';
    return MathEvalResult(
      input: cmd,
      method: methodLabel,
      givenLines: givenLines,
      unknownLine: unknownLine,
      steps: legacySteps,
      workSteps: workSteps,
      answerLabel: _derivSymbol(variable, order),
      exactResult: out,
      numericResult: out,
      isSymbolic: true,
    );
  }

  static MathEvalResult _handleIntegrate(
    String cmd, {
    required bool degrees,
    required int precision,
  }) {
    final inner = cmd.substring(10, cmd.length - 1);
    final parts = _splitArgs(inner);
    final exprStr = parts[0];
    final variable = parts.length > 1 ? parts[1].trim() : 'x';
    final ast = MathParser(exprStr).parse().simplify();

    if (parts.length >= 4) {
      // Definite integral via Composite Simpson's Rule (n=200)
      final aRaw = parts[2].trim();
      final bRaw = parts[3].trim();
      final a = MathParser(aRaw).parse().eval({}, degrees: false).re;
      final b = MathParser(bRaw).parse().eval({}, degrees: false).re;
      const n = 200;
      final h = (b - a) / n;
      double f(double x) => ast.eval({variable: Complex(x)}, degrees: false).re;
      var sum = f(a) + f(b);
      for (var i = 1; i < n; i++) {
        sum += (i.isOdd ? 4.0 : 2.0) * f(a + i * h);
      }
      final val = sum * h / 3.0;
      final res = Complex(val).format(precision: precision);

      final symAnti = _symbolicIntegrateNode(ast, variable)?.simplify();
      final workSteps = <MathWorkStep>[];
      if (symAnti != null) {
        final fb = symAnti.eval({variable: Complex(b)}, degrees: false).format(precision: precision);
        final fa = symAnti.eval({variable: Complex(a)}, degrees: false).format(precision: precision);
        workSteps.addAll([
          MathWorkStep(
            title: 'Find an antiderivative F($variable) of the integrand.',
            lines: [
              'F($variable) = ∫ (${ast.toExprString()}) d$variable',
              'F($variable) = ${symAnti.toExprString()}',
            ],
          ),
          MathWorkStep(
            title: 'Apply the Fundamental Theorem of Calculus and substitute limits.',
            lines: [
              'I = F($bRaw) - F($aRaw)',
              'F($bRaw) = $fb',
              'F($aRaw) = $fa',
              'I = $fb - ($fa)',
              'I = $res',
            ],
          ),
        ]);
      } else {
        workSteps.add(
          MathWorkStep(
            title: "Evaluate numerically using Composite Simpson's Rule (n = $n).",
            lines: [
              'h = ($bRaw - $aRaw) / $n = ${h.toStringAsFixed(5)}',
              'I ≈ $res',
            ],
          ),
        );
      }
      return MathEvalResult(
        input: cmd,
        method: 'Definite Integration',
        givenLines: [
          'f($variable) = ${ast.toExprString()}',
          'Lower limit: a = $aRaw',
          'Upper limit: b = $bRaw',
        ],
        unknownLine: 'Find I = ∫[$aRaw..$bRaw] (${ast.toExprString()}) d$variable',
        steps: [
          'Bounds: [$aRaw, $bRaw]',
          '∫[$aRaw..$bRaw] (${ast.toExprString()}) d$variable ≈ $res',
        ],
        workSteps: workSteps,
        answerLabel: 'I',
        exactResult: symAnti != null ? res : '≈ $res',
        numericResult: res,
      );
    }

    // Symbolic indefinite integral for common forms
    final symNode = _symbolicIntegrateNode(ast, variable);
    if (symNode != null) {
      final simplified = symNode.simplify();
      final outStr = '${simplified.toExprString()} + C';
      final terms = _flattenAddSub(ast);
      final termLines = <String>[
        '∫ $variable^n d$variable = $variable^(n + 1) / (n + 1) + C',
      ];
      for (final (_, t) in terms) {
        final it = _symbolicIntegrateNode(t, variable)?.simplify();
        if (it != null) {
          termLines.add('∫ ${t.toExprString()} d$variable = ${it.toExprString()}');
        }
      }
      final workSteps = <MathWorkStep>[
        MathWorkStep(
          title: terms.length > 1
              ? 'Integrate each term separately.'
              : 'Apply the standard integration rule.',
          lines: termLines,
        ),
        MathWorkStep(
          title: 'Combine the antiderivatives and add the constant of integration C.',
          lines: [
            '∫ (${ast.toExprString()}) d$variable = $outStr',
          ],
        ),
      ];
      return MathEvalResult(
        input: cmd,
        method: 'Indefinite Integration',
        givenLines: [
          'f($variable) = ${ast.toExprString()}',
          'Variable of integration: $variable',
        ],
        unknownLine: 'Find ∫ (${ast.toExprString()}) d$variable',
        steps: ['Integrand: ${ast.toExprString()}', 'Result: $outStr'],
        workSteps: workSteps,
        answerLabel: '∫ (${ast.toExprString()}) d$variable',
        exactResult: outStr,
        numericResult: outStr,
        isSymbolic: true,
      );
    }
    return MathEvalResult(
      input: cmd,
      method: 'Integration',
      exactResult: 'Provide bounds for numerical integral: integrate(expr, $variable, a, b)',
      numericResult: 'N/A',
      error: 'No elementary closed-form rule matched; pass bounds (a, b) for Simpson numerical integration.',
    );
  }

  static MathNode? _symbolicIntegrateNode(MathNode node, String v) {
    if (!node.dependsOn(v)) {
      return BinOpNode('*', node, VarNode(v)).simplify();
    }
    if (node is VarNode && node.name == v) {
      return BinOpNode('/', BinOpNode('^', VarNode(v), const NumNode(2)), const NumNode(2));
    }
    if (node is BinOpNode &&
        node.op == '^' &&
        node.left is VarNode &&
        (node.left as VarNode).name == v &&
        node.right is NumNode) {
      final n = (node.right as NumNode).value;
      if ((n + 1).abs() < 1e-11) return FnNode('ln', FnNode('abs', VarNode(v)));
      final p = n + 1;
      return BinOpNode('/', BinOpNode('^', VarNode(v), NumNode(p)), NumNode(p));
    }
    if (node is BinOpNode && (node.op == '+' || node.op == '-')) {
      final l = _symbolicIntegrateNode(node.left, v);
      final r = _symbolicIntegrateNode(node.right, v);
      if (l != null && r != null) return BinOpNode(node.op, l, r).simplify();
    }
    if (node is BinOpNode && node.op == '*' && !node.left.dependsOn(v)) {
      final r = _symbolicIntegrateNode(node.right, v);
      if (r != null) {
        // Simplify c * (x^p / p) -> (c / p) * x^p when clean
        if (node.left is NumNode && r is BinOpNode && r.op == '/' && r.right is NumNode) {
          final coeff = (node.left as NumNode).value / (r.right as NumNode).value;
          if ((coeff - coeff.roundToDouble()).abs() < 1e-10) {
            return BinOpNode('*', NumNode(coeff), r.left).simplify();
          }
        }
        return BinOpNode('*', node.left, r).simplify();
      }
    }
    if (node is UnaryNode && node.op == '-') {
      final r = _symbolicIntegrateNode(node.child, v);
      if (r != null) return UnaryNode('-', r).simplify();
    }
    if (node is FnNode && node.arg is VarNode && (node.arg as VarNode).name == v) {
      return switch (node.name) {
        'sin' => UnaryNode('-', FnNode('cos', VarNode(v))),
        'cos' => FnNode('sin', VarNode(v)),
        'exp' => FnNode('exp', VarNode(v)),
        _ => null,
      };
    }
    return null;
  }

  static MathEvalResult _handleSolve(String cmd, {required int precision}) {
    final inner = cmd.substring(6, cmd.length - 1);
    final parts = _splitArgs(inner);
    final eq = parts[0];
    final variable = parts.length > 1 ? parts[1].trim() : 'x';
    final sides = eq.split('=');
    final exprStr = sides.length == 2 ? '(${sides[0]})-(${sides[1]})' : eq;
    final ast = MathParser(exprStr).parse();

    double f(double x) => ast.eval({variable: Complex(x)}, degrees: false).re;

    // Check quadratic/linear by finite differences at x=0,1,2,-1
    final f0 = f(0);
    final f1 = f(1);
    final fm1 = f(-1);
    final a2 = (f1 + fm1 - 2 * f0) / 2.0;
    final b1 = (f1 - fm1) / 2.0;
    final isQuadOrLinear = (f(2) - (4 * a2 + 2 * b1 + f0)).abs() < 1e-7 &&
        (f(-2) - (4 * a2 - 2 * b1 + f0)).abs() < 1e-7;

    if (isQuadOrLinear) {
      if (a2.abs() < 1e-10) {
        if (b1.abs() < 1e-10) {
          return MathEvalResult(
            input: eq,
            method: 'Linear Equation',
            exactResult: f0.abs() < 1e-10 ? 'All real numbers' : 'No solution',
            numericResult: f0.abs() < 1e-10 ? 'Infinite' : 'None',
          );
        }
        final root = Complex(-f0 / b1).format(precision: precision);
        final bStr = Complex(b1).format();
        final cStr = Complex(f0).format();
        final negC = Complex(-f0).format();
        return MathEvalResult(
          input: eq,
          method: 'Linear Equation',
          givenLines: [
            'Equation: $eq',
            'Coefficient of $variable: a = $bStr',
            'Constant term: b = $cStr',
          ],
          unknownLine: 'Find $variable',
          steps: [
            'Standard form: $bStr$variable + $cStr = 0',
            '$variable = $negC / $bStr',
          ],
          workSteps: [
            MathWorkStep(
              title: 'Write the equation in standard linear form.',
              lines: ['$bStr$variable + $cStr = 0'],
            ),
            MathWorkStep(
              title: 'Move the constant term to the right-hand side.',
              lines: ['$bStr$variable = $negC'],
            ),
            MathWorkStep(
              title: 'Divide both sides by $bStr.',
              lines: [
                '$variable = $negC / $bStr',
                '$variable = $root',
              ],
            ),
          ],
          answerLabel: variable,
          exactResult: root,
          numericResult: root,
          isSymbolic: true,
        );
      }
      final disc = b1 * b1 - 4 * a2 * f0;
      final aStr = Complex(a2).format();
      final bStr = Complex(b1).format();
      final cStr = Complex(f0).format();
      final negBStr = Complex(-b1).format();
      final twoAStr = Complex(2 * a2).format();
      final discStr = Complex(disc).format(precision: precision);
      final steps = [
        'Quadratic form: $aStr$variable^2 + $bStr$variable + $cStr = 0',
        'Discriminant Δ = b^2 - 4ac = $discStr',
      ];
      if (disc >= 0) {
        final s = math.sqrt(disc);
        final sqrtDiscStr = Complex(s).format(precision: precision);
        final r1 = Complex((-b1 + s) / (2 * a2)).format(precision: precision);
        final r2 = Complex((-b1 - s) / (2 * a2)).format(precision: precision);
        return MathEvalResult(
          input: eq,
          method: 'Quadratic Equation',
          givenLines: [
            'Equation: $eq',
            'a = $aStr',
            'b = $bStr',
            'c = $cStr',
          ],
          unknownLine: 'Find $variable',
          steps: steps,
          workSteps: [
            MathWorkStep(
              title: 'Calculate the discriminant Δ.',
              lines: [
                'Δ = b^2 - 4ac',
                'Δ = ($bStr)^2 - 4($aStr)($cStr)',
                'Δ = $discStr',
              ],
            ),
            MathWorkStep(
              title: 'Apply the quadratic formula.',
              lines: [
                '$variable = (-b ± √(Δ)) / (2a)',
                '$variable = ($negBStr ± √($discStr)) / $twoAStr',
                '$variable = ($negBStr ± $sqrtDiscStr) / $twoAStr',
              ],
            ),
            MathWorkStep(
              title: 'Evaluate each root separately.',
              lines: [
                '${variable}_1 = ($negBStr + $sqrtDiscStr) / $twoAStr = $r1',
                '${variable}_2 = ($negBStr - $sqrtDiscStr) / $twoAStr = $r2',
              ],
            ),
          ],
          exactResult: '$variable = $r1, $r2',
          numericResult: '$r1, $r2',
          isSymbolic: true,
        );
      } else {
        final s = math.sqrt(-disc) / (2 * a2);
        final absDiscStr = Complex(-disc).format(precision: precision);
        final sqrtAbsDisc = Complex(math.sqrt(-disc)).format(precision: precision);
        final re = -b1 / (2 * a2);
        final c1 = Complex(re, s).format(precision: precision);
        final c2 = Complex(re, -s).format(precision: precision);
        return MathEvalResult(
          input: eq,
          method: 'Quadratic Equation (Complex Roots)',
          givenLines: [
            'Equation: $eq',
            'a = $aStr',
            'b = $bStr',
            'c = $cStr',
          ],
          unknownLine: 'Find $variable',
          steps: steps,
          workSteps: [
            MathWorkStep(
              title: 'Calculate the discriminant Δ.',
              lines: [
                'Δ = b^2 - 4ac',
                'Δ = ($bStr)^2 - 4($aStr)($cStr)',
                'Δ = $discStr',
              ],
            ),
            MathWorkStep(
              title: 'Since Δ < 0, express √(Δ) in terms of the imaginary unit i.',
              lines: [
                '√($discStr) = i√($absDiscStr)',
                '√($discStr) = ${sqrtAbsDisc}i',
              ],
            ),
            MathWorkStep(
              title: 'Substitute into the quadratic formula.',
              lines: [
                '$variable = (-b ± √(Δ)) / (2a)',
                '$variable = ($negBStr ± ${sqrtAbsDisc}i) / $twoAStr',
                '${variable}_1 = $c1',
                '${variable}_2 = $c2',
              ],
            ),
          ],
          exactResult: '$variable = $c1, $c2',
          numericResult: '$c1, $c2',
          isSymbolic: true,
        );
      }
    }

    // Numerical Newton-Raphson across multiple starting seeds
    final roots = <double>[];
    for (final seed in [-10.0, -3.0, -1.0, 0.0, 1.0, 3.0, 10.0]) {
      var x = seed;
      for (var iter = 0; iter < 50; iter++) {
        final y = f(x);
        if (y.isNaN || y.isInfinite) break;
        if (y.abs() < 1e-10) {
          if (roots.every((r) => (r - x).abs() > 1e-5)) roots.add(x);
          break;
        }
        final dy = (f(x + 1e-6) - f(x - 1e-6)) / 2e-6;
        if (dy.abs() < 1e-12) break;
        x -= y / dy;
      }
    }
    if (roots.isEmpty) {
      return MathEvalResult(
        input: eq,
        method: 'Newton-Raphson Numerical Solver',
        exactResult: 'No real root found in [-10, 10]',
        numericResult: 'None',
        error: 'No real root converged from standard seeds.',
      );
    }
    final formatted =
        roots.map((r) => Complex(r).format(precision: precision)).join(', ');
    return MathEvalResult(
      input: eq,
      method: 'Numerical Root Finding',
      givenLines: ['Equation: $eq', 'Variable: $variable'],
      unknownLine: 'Find $variable such that f($variable) = 0',
      steps: ['Rewritten as f($variable) = $exprStr = 0', 'Converged roots: $formatted'],
      workSteps: [
        MathWorkStep(
          title: 'Rewrite the equation in the form f($variable) = 0.',
          lines: ['f($variable) = ${ast.simplify().toExprString()} = 0'],
        ),
        MathWorkStep(
          title: 'Iterate using the Newton-Raphson method until convergence.',
          lines: [
            '${variable}_(n+1) = ${variable}_n - f(${variable}_n) / f\'(${variable}_n)',
            '$variable ≈ $formatted',
          ],
        ),
      ],
      exactResult: '$variable ≈ $formatted',
      numericResult: formatted,
    );
  }

  static MathEvalResult _handleLimit(String cmd, {required int precision}) {
    final inner = cmd.substring(6, cmd.length - 1);
    final parts = _splitArgs(inner);
    final ast = MathParser(parts[0]).parse().simplify();
    final v = parts.length > 1 ? parts[1].trim() : 'x';
    final aRaw = parts.length > 2 ? parts[2].trim() : '0';
    final a = MathParser(aRaw).parse().eval({}, degrees: false).re;
    final left = ast.eval({v: Complex(a - 1e-7)}, degrees: false).re;
    final right = ast.eval({v: Complex(a + 1e-7)}, degrees: false).re;
    final leftFmt = Complex(left).format(precision: precision);
    final rightFmt = Complex(right).format(precision: precision);
    final exprStr = ast.toExprString();

    if ((left - right).abs() > 1e-3 || left.isNaN || right.isNaN) {
      return MathEvalResult(
        input: cmd,
        method: 'Limit Evaluation',
        givenLines: ['f($v) = $exprStr', 'Approach point: $v → $aRaw'],
        unknownLine: 'Find lim($v→$aRaw) $exprStr',
        steps: ['Left: $leftFmt', 'Right: $rightFmt'],
        workSteps: [
          MathWorkStep(
            title: 'Evaluate the left-hand and right-hand limits.',
            lines: [
              'lim($v→$aRaw⁻) $exprStr ≈ $leftFmt',
              'lim($v→$aRaw⁺) $exprStr ≈ $rightFmt',
            ],
          ),
          MathWorkStep(
            title: 'Compare the two one-sided limits.',
            lines: ['Since the left-hand and right-hand limits do not agree, the limit does not exist.'],
          ),
        ],
        exactResult: 'Does not exist',
        numericResult: 'DNE',
      );
    }
    final avg = Complex((left + right) / 2).format(precision: precision);
    return MathEvalResult(
      input: cmd,
      method: 'Limit Evaluation',
      givenLines: ['f($v) = $exprStr', 'Approach point: $v → $aRaw'],
      unknownLine: 'Find lim($v→$aRaw) $exprStr',
      steps: ['lim($v→$aRaw⁻) ≈ $leftFmt', 'lim($v→$aRaw⁺) ≈ $rightFmt'],
      workSteps: [
        MathWorkStep(
          title: 'Evaluate the left-hand limit as $v approaches $aRaw from below.',
          lines: ['lim($v→$aRaw⁻) $exprStr ≈ $leftFmt'],
        ),
        MathWorkStep(
          title: 'Evaluate the right-hand limit as $v approaches $aRaw from above.',
          lines: ['lim($v→$aRaw⁺) $exprStr ≈ $rightFmt'],
        ),
        MathWorkStep(
          title: 'Both one-sided limits agree, giving the two-sided limit.',
          lines: ['lim($v→$aRaw) $exprStr = $avg'],
        ),
      ],
      answerLabel: 'lim($v→$aRaw) $exprStr',
      exactResult: avg,
      numericResult: avg,
    );
  }

  static MathEvalResult _handleTaylor(String cmd, {required int precision}) {
    final inner = cmd.substring(7, cmd.length - 1);
    final parts = _splitArgs(inner);
    final expr = parts[0];
    final v = parts.length > 1 ? parts[1].trim() : 'x';
    final centerRaw = parts.length > 2 ? parts[2].trim() : '0';
    final center = MathParser(centerRaw).parse().eval({}, degrees: false).re;
    final order =
        (parts.length > 3 ? int.tryParse(parts[3].trim()) ?? 4 : 4).clamp(1, 6);

    var node = MathParser(expr).parse().simplify();
    final originalExpr = node.toExprString();
    final terms = <String>[];
    final derivLines = <String>[];
    var fact = 1.0;
    for (var k = 0; k <= order; k++) {
      if (k > 0) fact *= k;
      final derivVal = node.eval({v: Complex(center)}, degrees: false).re;
      final coeff = derivVal / fact;
      final derivValStr = Complex(derivVal).format(precision: precision);
      final fnLabel = k == 0
          ? 'f($centerRaw)'
          : (k <= 3
              ? "f${"'" * k}($centerRaw)"
              : 'f^($k)($centerRaw)');
      derivLines.add('$fnLabel = $derivValStr');
      if (coeff.abs() > 1e-10) {
        final cStr = Complex(coeff).format(precision: precision);
        final varPart = k == 0
            ? ''
            : (center == 0
                ? (k == 1 ? v : '$v^$k')
                : (k == 1 ? '($v - $centerRaw)' : '($v - $centerRaw)^$k'));
        if (varPart.isEmpty) {
          terms.add(cStr);
        } else if (cStr == '1') {
          terms.add(varPart);
        } else if (cStr == '-1') {
          terms.add('-$varPart');
        } else {
          terms.add('$cStr$varPart');
        }
      }
      node = node.diff(v).simplify();
    }
    final poly = terms.isEmpty ? '0' : terms.join(' + ').replaceAll('+ -', '- ');
    return MathEvalResult(
      input: cmd,
      method: 'Taylor Series Expansion',
      givenLines: [
        'f($v) = $originalExpr',
        'Center: a = $centerRaw',
        'Degree: n = $order',
      ],
      unknownLine: 'Find the degree-$order Taylor polynomial P_$order($v)',
      workSteps: [
        MathWorkStep(
          title: 'Write the Taylor polynomial formula about a = $centerRaw.',
          lines: [
            center == 0
                ? 'P_$order($v) = f(0) + f\'(0)$v + f\'\'(0) / 2! · $v^2 + ...'
                : 'P_$order($v) = f(a) + f\'(a)($v - a) + f\'\'(a) / 2! · ($v - a)^2 + ...',
          ],
        ),
        MathWorkStep(
          title: 'Evaluate the function and its derivatives at $v = $centerRaw.',
          lines: derivLines,
        ),
        MathWorkStep(
          title: 'Divide each derivative by k! and assemble the polynomial.',
          lines: ['P_$order($v) = $poly'],
        ),
      ],
      answerLabel: 'P_$order($v)',
      exactResult: poly,
      numericResult: poly,
      isSymbolic: true,
    );
  }

  static MathEvalResult _handleFactor(String cmd) {
    final n = int.tryParse(cmd.substring(7, cmd.length - 1).trim());
    if (n == null || n < 2) {
      return MathEvalResult(
        input: cmd,
        method: 'Prime Factorisation',
        exactResult: 'Enter an integer ≥ 2',
        numericResult: 'Error',
        error: 'Invalid integer for factor()',
      );
    }
    var rem = n;
    final factors = <int, int>{};
    final divLines = <String>[];
    for (var d = 2; d * d <= rem; d++) {
      while (rem % d == 0) {
        final next = rem ~/ d;
        divLines.add('$rem / $d = $next');
        factors[d] = (factors[d] ?? 0) + 1;
        rem = next;
      }
    }
    if (rem > 1) {
      divLines.add('$rem / $rem = 1');
      factors[rem] = (factors[rem] ?? 0) + 1;
    }
    final out = factors.entries
        .map((e) => e.value == 1 ? '${e.key}' : '${e.key}^${e.value}')
        .join(' × ');
    return MathEvalResult(
      input: cmd,
      method: 'Prime Factorisation',
      givenLines: ['Integer: n = $n'],
      unknownLine: 'Express $n as a product of prime factors',
      workSteps: [
        MathWorkStep(
          title: 'Divide repeatedly by the smallest prime divisor.',
          lines: divLines,
        ),
        MathWorkStep(
          title: 'Group repeated prime factors in index notation.',
          lines: ['$n = $out'],
        ),
      ],
      answerLabel: '$n',
      exactResult: out,
      numericResult: out,
      isSymbolic: true,
    );
  }

  static MathEvalResult _handleGcdLcm(String cmd, {required bool isGcd}) {
    final inner = cmd.substring(4, cmd.length - 1);
    final parts = _splitArgs(inner);
    final a = int.tryParse(parts[0].trim())?.abs() ?? 0;
    final b = int.tryParse(parts.length > 1 ? parts[1].trim() : '0')?.abs() ?? 0;

    final euclidLines = <String>[];
    var x = a >= b ? a : b;
    var y = a >= b ? b : a;
    while (y != 0) {
      final q = x ~/ y;
      final r = x % y;
      euclidLines.add('$x = $q × $y + $r');
      x = y;
      y = r;
    }
    final g = x;
    final ans = isGcd ? g : (g == 0 ? 0 : (a * b) ~/ g);
    final workSteps = <MathWorkStep>[
      MathWorkStep(
        title: 'Apply the Euclidean algorithm by repeated division.',
        lines: euclidLines.isNotEmpty ? euclidLines : ['gcd($a, $b) = $g'],
      ),
      if (isGcd)
        MathWorkStep(
          title: 'The last non-zero remainder is the greatest common divisor.',
          lines: ['gcd($a, $b) = $g'],
        )
      else
        MathWorkStep(
          title: 'Compute the LCM from the GCD.',
          lines: [
            'lcm(a, b) = (a × b) / gcd(a, b)',
            'lcm($a, $b) = ($a × $b) / $g = $ans',
          ],
        ),
    ];
    return MathEvalResult(
      input: cmd,
      method: isGcd ? 'Greatest Common Divisor' : 'Least Common Multiple',
      givenLines: ['a = $a', 'b = $b'],
      unknownLine: isGcd ? 'Find gcd($a, $b)' : 'Find lcm($a, $b)',
      workSteps: workSteps,
      answerLabel: isGcd ? 'gcd($a, $b)' : 'lcm($a, $b)',
      exactResult: '$ans',
      numericResult: '$ans',
      isSymbolic: true,
    );
  }

  static List<String> _splitArgs(String s) {
    final out = <String>[];
    var depth = 0;
    var start = 0;
    for (var i = 0; i < s.length; i++) {
      if (s[i] == '(') depth++;
      if (s[i] == ')') depth--;
      if (s[i] == ',' && depth == 0) {
        out.add(s.substring(start, i));
        start = i + 1;
      }
    }
    out.add(s.substring(start));
    return out;
  }
}
