// lib/math/math_pretty.dart
// Offline textbook & chalkboard math typesetting renderer for the Academia
// Hyper-Scientific Calculator. Converts symbolic CAS outputs and step-by-step
// derivations into clean stacked fractions (dy/dx, d²y/dx², quotient fractions),
// raised superscripts, definite integral limits, and italic math variables —
// 100% offline with zero external dependencies and no raw LaTeX exposed.

import 'package:flutter/material.dart';

class MathPretty {
  MathPretty._();

  /// Replaces `exp(...)` with `e^(...)` using balanced parentheses so nested
  /// expressions like `exp(sin(x))` or `4exp(2x)` convert cleanly.
  static String _replaceExpWithPower(String input) {
    final buf = StringBuffer();
    var i = 0;
    while (i < input.length) {
      if (input.startsWith('exp(', i) &&
          (i == 0 || !RegExp(r'[a-zA-Z_]').hasMatch(input[i - 1]))) {
        final closeIdx = _findMatchingParen(input, i + 3);
        if (closeIdx != -1) {
          final inner = _replaceExpWithPower(input.substring(i + 4, closeIdx));
          buf.write('e^($inner)');
          i = closeIdx + 1;
          continue;
        }
      }
      buf.write(input[i]);
      i++;
    }
    return buf.toString();
  }

  static int _findMatchingParen(String s, int openIdx) {
    if (openIdx < 0 || openIdx >= s.length || s[openIdx] != '(') return -1;
    var depth = 0;
    for (var i = openIdx; i < s.length; i++) {
      if (s[i] == '(') depth++;
      if (s[i] == ')') {
        depth--;
        if (depth == 0) return i;
      }
    }
    return -1;
  }

  static int _findMatchingParenBackward(String s, int closeIdx) {
    if (closeIdx < 0 || closeIdx >= s.length || s[closeIdx] != ')') return -1;
    var depth = 0;
    for (var i = closeIdx; i >= 0; i--) {
      if (s[i] == ')') depth++;
      if (s[i] == '(') {
        depth--;
        if (depth == 0) return i;
      }
    }
    return -1;
  }

  /// Normalizes ASCII math into clean readable textbook symbols before
  /// building stacked fractions, definite integrals, and raised superscripts.
  static String normalizeDisplay(String raw) {
    var s = raw.trim();
    if (s.isEmpty) return s;

    s = s.replaceAllMapped(
      RegExp(r'diff\(([^,]+),\s*([a-zA-Z]+)(?:,\s*(\d+))?\)'),
      (m) {
        final expr = normalizeDisplay(m.group(1)!);
        final v = m.group(2)!;
        final ord = m.group(3);
        if (ord == null || ord == '1') return 'd/d$v ($expr)';
        return 'd^$ord/d$v^$ord ($expr)';
      },
    );

    s = s.replaceAllMapped(
      RegExp(r'integrate\(([^,]+),\s*([a-zA-Z]+)(?:,\s*([^,]+),\s*([^)]+))?\)'),
      (m) {
        final expr = normalizeDisplay(m.group(1)!);
        final v = m.group(2)!;
        final a = m.group(3);
        final b = m.group(4);
        if (a != null && b != null) {
          return '∫[${normalizeDisplay(a)}..${normalizeDisplay(b)}] ($expr) d$v';
        }
        return '∫ ($expr) d$v';
      },
    );

    s = s.replaceAllMapped(
      RegExp(r'limit\(([^,]+),\s*([a-zA-Z]+),\s*([^)]+)\)'),
      (m) =>
          'lim(${m.group(2)}→${normalizeDisplay(m.group(3)!)}) ${normalizeDisplay(m.group(1)!)}',
    );

    s = s.replaceAllMapped(
      RegExp(r'^simul\((.+)\)$', caseSensitive: false),
      (m) => m
          .group(1)!
          .split(';')
          .map((e) => normalizeDisplay(e.trim()))
          .join('   and   '),
    );

    s = s.replaceAllMapped(
      RegExp(r'^ap\(([^,]+),\s*([^,]+),\s*([^)]+)\)$', caseSensitive: false),
      (m) => 'AP: a = ${m.group(1)!.trim()}, d = ${m.group(2)!.trim()}, n = ${m.group(3)!.trim()}',
    );

    s = s.replaceAllMapped(
      RegExp(r'^gp\(([^,]+),\s*([^,]+),\s*([^)]+)\)$', caseSensitive: false),
      (m) => 'GP: a = ${m.group(1)!.trim()}, r = ${m.group(2)!.trim()}, n = ${m.group(3)!.trim()}',
    );

    s = s.replaceAllMapped(
      RegExp(r'^series\(([^,]+),\s*([a-zA-Z]+),\s*([^,]+),\s*([^)]+)\)$',
          caseSensitive: false),
      (m) =>
          'Σ (${normalizeDisplay(m.group(1)!)})  for ${m.group(2)} = ${m.group(3)!.trim()} to ${m.group(4)!.trim()}',
    );

    s = s.replaceAllMapped(
      RegExp(r'^binomial\(([^,]+),\s*([^,]+),\s*([^)]+)\)$',
          caseSensitive: false),
      (m) =>
          '(${m.group(1)!.trim()} + ${m.group(2)!.trim()})^${m.group(3)!.trim()}',
    );

    s = s.replaceAllMapped(
      RegExp(r'^complete_square\((.+)\)$', caseSensitive: false),
      (m) => 'Complete square: ${normalizeDisplay(m.group(1)!)}',
    );

    s = s.replaceAllMapped(
      RegExp(r'^poly_roots\((.+)\)$', caseSensitive: false),
      (m) => '${normalizeDisplay(m.group(1)!)} = 0',
    );

    s = s.replaceAllMapped(
      RegExp(r'^partial\(([^,]+),\s*([^,]+),\s*([^)]+)\)$',
          caseSensitive: false),
      (m) =>
          '(${normalizeDisplay(m.group(1)!)}) / ((${normalizeDisplay(m.group(2)!)})(${normalizeDisplay(m.group(3)!)}))',
    );

    s = s.replaceAllMapped(
      RegExp(r'^logbase\(([^,]+),\s*([^)]+)\)$', caseSensitive: false),
      (m) => 'log_${m.group(1)!.trim()}(${m.group(2)!.trim()})',
    );

    s = s.replaceAllMapped(
      RegExp(r'^comb\(([^,]+),\s*([^)]+)\)$', caseSensitive: false),
      (m) => '${m.group(1)!.trim()}C${m.group(2)!.trim()}',
    );

    s = s.replaceAllMapped(
      RegExp(r'^perm\(([^,]+),\s*([^)]+)\)$', caseSensitive: false),
      (m) => '${m.group(1)!.trim()}P${m.group(2)!.trim()}',
    );

    s = s.replaceAllMapped(
      RegExp(r'^ineq\((.+)\)$', caseSensitive: false),
      (m) => normalizeDisplay(m.group(1)!),
    );

    s = s.replaceAllMapped(
      RegExp(r'^vec\(([^;]+);\s*(.+)\)$', caseSensitive: false),
      (m) => 'a = (${m.group(1)!.trim()}),   b = (${m.group(2)!.trim()})',
    );

    s = s.replaceAllMapped(
      RegExp(r'^complex\(([^,]+),\s*([^,)]+)(?:,\s*([^)]+))?\)$',
          caseSensitive: false),
      (m) {
        final a = m.group(1)!.trim();
        final b = m.group(2)!.trim();
        final n = m.group(3)?.trim();
        if (n != null && n.isNotEmpty) return '($a + ${b}i)^$n';
        return 'z = $a + ${b}i';
      },
    );

    s = _replaceExpWithPower(s);
    s = s.replaceAll('sqrt(', '√(');
    s = s.replaceAll(RegExp(r'\bpi\b'), 'π');
    s = s.replaceAll('+/-', '±');
    s = s.replaceAll('>=', '≥');
    s = s.replaceAll('<=', '≤');
    s = s.replaceAll('!=', '≠');
    s = s.replaceAll('->', '→');
    s = s.replaceAll('infinity', '∞');

    // Clean implicit multiplication: 3*x -> 3x, x^2*sin(x) -> x^2 sin(x)
    s = s.replaceAllMapped(
      RegExp(r'(\d)\s*\*\s*([a-zA-Zπ(])'),
      (m) => '${m.group(1)}${m.group(2)}',
    );
    s = s.replaceAllMapped(
      RegExp(
          r'([a-zA-Z0-9)])\s*\*\s*(sin|cos|tan|sinh|cosh|tanh|ln|log|√|e\^)'),
      (m) => '${m.group(1)} ${m.group(2)}',
    );
    s = s.replaceAll(RegExp(r'\s*\*\s*'), ' · ');
    // Pretty mathematical minus between terms (preserving negative exponents)
    s = s.replaceAll(' - ', ' − ');
    return s;
  }

  /// Renders [raw] as textbook / chalkboard math notation: stacked fractions
  /// (`dy/dx`, `d²y/dx²`, `(a − b) / c²`), definite integral bounds, raised
  /// superscripts (`x³`, `e²ˣ`), and subtle math-italic single variables.
  static Widget buildRichMath(
    String raw, {
    required TextStyle style,
    int? maxLines,
    TextAlign textAlign = TextAlign.start,
    bool italicVariables = true,
  }) {
    final normalized = normalizeDisplay(raw);
    final spans = _parseRichSpans(
      normalized,
      style,
      italicVariables: italicVariables,
    );
    return Text.rich(
      TextSpan(style: style, children: spans),
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : TextOverflow.visible,
      textAlign: textAlign,
    );
  }

  static List<InlineSpan> _parseRichSpans(
    String input,
    TextStyle baseStyle, {
    required bool italicVariables,
    int depth = 0,
  }) {
    if (depth > 4) {
      return _stylePlainSegment(input, baseStyle, italicVariables: italicVariables);
    }

    final spans = <InlineSpan>[];
    final fontSize = baseStyle.fontSize ?? 15;
    var i = 0;
    var segStart = 0;

    void flushPlain(int end) {
      if (end > segStart) {
        spans.addAll(_stylePlainSegment(
          input.substring(segStart, end),
          baseStyle,
          italicVariables: italicVariables,
        ));
      }
    }

    while (i < input.length) {
      // 0a. Stacked limit notation: `lim(x→a)` -> `lim` directly over `x → a`
      if (input.startsWith('lim(', i) &&
          (i == 0 || !RegExp(r'[a-zA-Z_]').hasMatch(input[i - 1]))) {
        final closeIdx = _findMatchingParen(input, i + 3);
        if (closeIdx != -1) {
          final sub = input.substring(i + 4, closeIdx).trim();
          flushPlain(i);
          final subStyle = baseStyle.copyWith(
            fontSize: (fontSize * 0.60).clamp(9.0, 13.0),
            fontWeight: FontWeight.w500,
            height: 1.05,
          );
          spans.add(WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.only(right: 5),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('lim',
                      style: baseStyle.copyWith(
                        fontStyle: FontStyle.normal,
                        height: 1.0,
                      )),
                  Text.rich(
                    TextSpan(
                      style: subStyle,
                      children: _stylePlainSegment(
                        sub,
                        subStyle,
                        italicVariables: italicVariables,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ));
          i = closeIdx + 1;
          segStart = i;
          continue;
        }
      }

      // 0b. Real radical with horizontal vinculum bar: `√(...)`
      if (input.startsWith('√(', i)) {
        final closeIdx = _findMatchingParen(input, i + 1);
        if (closeIdx != -1) {
          final radicand = input.substring(i + 2, closeIdx).trim();
          flushPlain(i);
          spans.add(WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '√',
                    style: baseStyle.copyWith(
                      fontSize: fontSize * 1.15,
                      height: 1.0,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(3, 1.5, 3, 0),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: baseStyle.color ?? Colors.black87,
                          width: 1.25,
                        ),
                      ),
                    ),
                    child: Text.rich(
                      TextSpan(
                        style: baseStyle.copyWith(height: 1.15),
                        children: _parseRichSpans(
                          radicand,
                          baseStyle,
                          italicVariables: italicVariables,
                          depth: depth + 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ));
          i = closeIdx + 1;
          segStart = i;
          continue;
        }
      }

      // 1. Definite integral: ∫[lower..upper]
      if (input.startsWith('∫[', i)) {
        final closeBracket = input.indexOf(']', i + 2);
        if (closeBracket != -1) {
          final inner = input.substring(i + 2, closeBracket);
          final sep = inner.indexOf('..');
          if (sep != -1) {
            flushPlain(i);
            final lower = inner.substring(0, sep).trim();
            final upper = inner.substring(sep + 2).trim();
            final boundStyle = baseStyle.copyWith(
              fontSize: (fontSize * 0.58).clamp(9.0, 14.0),
              fontWeight: FontWeight.w600,
            );
            spans.add(WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text('∫',
                      style: baseStyle.copyWith(
                        fontSize: fontSize * 1.48,
                        fontWeight: FontWeight.w400,
                      )),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(upper, style: boundStyle),
                      SizedBox(height: fontSize * 0.24),
                      Text(lower, style: boundStyle),
                    ],
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            ));
            i = closeBracket + 1;
            segStart = i;
            continue;
          }
        }
      }

      // 2a. Top-level parenthesized fraction `(...) / ...` (handles nested
      //     Leibniz fractions inside the numerator like `(w du/dx - u dw/dx) / w^2`)
      if (input[i] == '(' &&
          (i == 0 || !RegExp(r'[a-zA-Z√]').hasMatch(input[i - 1]))) {
        final closeIdx = _findMatchingParen(input, i);
        if (closeIdx != -1) {
          var after = closeIdx + 1;
          while (after < input.length && input[after] == ' ') {
            after++;
          }
          if (after < input.length && input[after] == '/') {
            final den = _extractDenominatorAfter(input, after);
            if (den != null) {
              flushPlain(i);
              final numInner = input.substring(i + 1, closeIdx).trim();
              spans.add(_buildFractionSpan(
                numInner,
                den.$1,
                baseStyle,
                italicVariables: italicVariables,
                depth: depth + 1,
              ));
              i = den.$2;
              segStart = i;
              continue;
            }
          }
        }
      }

      // 2b. Inline stacked fraction around `/` (supports Leibniz `dy/dx`,
      //     `d^2y/dx^2`, `1/3`, `sin(x) / x`, etc.)
      if (input[i] == '/') {
        final frac = _extractFractionAt(input, i, segStart);
        if (frac != null) {
          flushPlain(frac.start);
          spans.add(_buildFractionSpan(
            frac.numerator,
            frac.denominator,
            baseStyle,
            italicVariables: italicVariables,
            depth: depth + 1,
          ));
          i = frac.end;
          segStart = i;
          continue;
        }
      }

      // 3. Raised superscript: `^(...)` or `^token`
      if (input[i] == '^' && i + 1 < input.length) {
        String? expText;
        int nextIdx;
        if (input[i + 1] == '(') {
          final closeIdx = _findMatchingParen(input, i + 1);
          if (closeIdx != -1) {
            expText = input.substring(i + 2, closeIdx);
            nextIdx = closeIdx + 1;
          } else {
            nextIdx = i + 1;
          }
        } else {
          final m = RegExp(r'^-?[a-zA-Z0-9]+').matchAsPrefix(input.substring(i + 1));
          if (m != null) {
            expText = m.group(0)!;
            nextIdx = i + 1 + expText.length;
          } else {
            nextIdx = i + 1;
          }
        }
        if (expText != null && expText.isNotEmpty) {
          flushPlain(i);
          spans.add(_buildSuperscriptSpan(
            expText,
            baseStyle,
            italicVariables: italicVariables,
          ));
          i = nextIdx;
          segStart = i;
          continue;
        }
      }

      // 4. Lowered subscript: `_(...)` or `_token` (e.g. `x_1`, `P_4`, `x_(n+1)`)
      if (input[i] == '_' && i + 1 < input.length) {
        String? subText;
        int nextIdx;
        if (input[i + 1] == '(') {
          final closeIdx = _findMatchingParen(input, i + 1);
          if (closeIdx != -1) {
            subText = input.substring(i + 2, closeIdx);
            nextIdx = closeIdx + 1;
          } else {
            nextIdx = i + 1;
          }
        } else {
          final m =
              RegExp(r'^[a-zA-Z0-9]+').matchAsPrefix(input.substring(i + 1));
          if (m != null) {
            subText = m.group(0)!;
            nextIdx = i + 1 + subText.length;
          } else {
            nextIdx = i + 1;
          }
        }
        if (subText != null && subText.isNotEmpty) {
          flushPlain(i);
          spans.add(_buildSubscriptSpan(
            subText,
            baseStyle,
            italicVariables: italicVariables,
          ));
          i = nextIdx;
          segStart = i;
          continue;
        }
      }

      i++;
    }

    flushPlain(input.length);
    return spans;
  }

  static _FractionMatch? _extractFractionAt(
    String input,
    int slashIdx,
    int minStart,
  ) {
    // Skip whitespace left of `/`
    var numEnd = slashIdx - 1;
    while (numEnd >= minStart && input[numEnd] == ' ') {
      numEnd--;
    }
    if (numEnd < minStart) return null;

    int numStart;
    String numStr;
    if (input[numEnd] == ')') {
      final openIdx = _findMatchingParenBackward(input, numEnd);
      if (openIdx < minStart) return null;
      // Include a function name before `(` if present, e.g. `sin(x) / x`
      var fnStart = openIdx;
      while (fnStart > minStart &&
          RegExp(r'[a-zA-Z√]').hasMatch(input[fnStart - 1])) {
        fnStart--;
      }
      if (fnStart < openIdx) {
        numStart = fnStart;
        numStr = input.substring(numStart, numEnd + 1);
      } else {
        numStart = openIdx;
        numStr = input.substring(openIdx + 1, numEnd).trim();
      }
    } else {
      numStart = numEnd;
      while (numStart > minStart &&
          RegExp(r'[a-zA-Z0-9π√^]').hasMatch(input[numStart - 1])) {
        numStart--;
      }
      numStr = input.substring(numStart, numEnd + 1).trim();
    }
    if (numStr.isEmpty) return null;

    // Skip whitespace right of `/`
    final den = _extractDenominatorAfter(input, slashIdx);
    if (den == null) return null;
    final denStr = den.$1;
    final denEnd = den.$2;

    // Avoid turning prose slashes like "Sum / Difference" into stacked fractions
    if (RegExp(r'^[A-Z][a-z]{2,}$').hasMatch(numStr) &&
        RegExp(r'^[A-Z][a-z]{2,}$').hasMatch(denStr)) {
      return null;
    }

    return _FractionMatch(
      start: numStart,
      end: denEnd,
      numerator: numStr,
      denominator: denStr,
    );
  }

  static (String, int)? _extractDenominatorAfter(String input, int slashIdx) {
    var denStart = slashIdx + 1;
    while (denStart < input.length && input[denStart] == ' ') {
      denStart++;
    }
    if (denStart >= input.length) return null;

    int denEnd;
    String denStr;
    if (input[denStart] == '(') {
      final closeIdx = _findMatchingParen(input, denStart);
      if (closeIdx == -1) return null;
      var after = closeIdx + 1;
      if (after < input.length && input[after] == '^') {
        final expM = RegExp(r'^\^(\([^)]+\)|-?[a-zA-Z0-9]+)')
            .matchAsPrefix(input.substring(after));
        if (expM != null) {
          denEnd = after + expM.group(0)!.length;
          denStr = input.substring(denStart, denEnd).trim();
        } else {
          denEnd = closeIdx + 1;
          denStr = input.substring(denStart + 1, closeIdx).trim();
        }
      } else {
        denEnd = closeIdx + 1;
        denStr = input.substring(denStart + 1, closeIdx).trim();
      }
    } else {
      denEnd = denStart;
      while (denEnd < input.length) {
        final ch = input[denEnd];
        if (RegExp(r'[a-zA-Z0-9π√^]').hasMatch(ch)) {
          denEnd++;
        } else if (ch == '(') {
          final closeIdx = _findMatchingParen(input, denEnd);
          if (closeIdx == -1) break;
          denEnd = closeIdx + 1;
        } else {
          break;
        }
      }
      denStr = input.substring(denStart, denEnd).trim();
    }
    if (denStr.isEmpty) return null;
    return (denStr, denEnd);
  }

  static InlineSpan _buildFractionSpan(
    String numStr,
    String denStr,
    TextStyle baseStyle, {
    required bool italicVariables,
    required int depth,
  }) {
    final fontSize = baseStyle.fontSize ?? 15;
    final fracStyle = baseStyle.copyWith(
      fontSize: (fontSize * 0.80).clamp(11.0, 17.5),
      height: 1.12,
    );
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text.rich(
                  TextSpan(
                    style: fracStyle,
                    children: _parseRichSpans(
                      numStr,
                      fracStyle,
                      italicVariables: italicVariables,
                      depth: depth,
                    ),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Container(
                height: 1.25,
                margin: const EdgeInsets.symmetric(vertical: 2),
                color: baseStyle.color ?? Colors.black87,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text.rich(
                  TextSpan(
                    style: fracStyle,
                    children: _parseRichSpans(
                      denStr,
                      fracStyle,
                      italicVariables: italicVariables,
                      depth: depth,
                    ),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static InlineSpan _buildSuperscriptSpan(
    String expText,
    TextStyle baseStyle, {
    required bool italicVariables,
  }) {
    final fontSize = baseStyle.fontSize ?? 15;
    final supStyle = baseStyle.copyWith(
      fontSize: (fontSize * 0.68).clamp(9.5, 15.0),
      fontWeight: FontWeight.w600,
    );
    return WidgetSpan(
      alignment: PlaceholderAlignment.top,
      child: Transform.translate(
        offset: Offset(0, -fontSize * 0.14),
        child: Text.rich(
          TextSpan(
            style: supStyle,
            children: _stylePlainSegment(
              expText,
              supStyle,
              italicVariables: italicVariables,
            ),
          ),
        ),
      ),
    );
  }

  static InlineSpan _buildSubscriptSpan(
    String subText,
    TextStyle baseStyle, {
    required bool italicVariables,
  }) {
    final fontSize = baseStyle.fontSize ?? 15;
    final subStyle = baseStyle.copyWith(
      fontSize: (fontSize * 0.66).clamp(9.5, 14.0),
      fontWeight: FontWeight.w600,
    );
    return WidgetSpan(
      alignment: PlaceholderAlignment.bottom,
      child: Transform.translate(
        offset: Offset(0, fontSize * 0.14),
        child: Text.rich(
          TextSpan(
            style: subStyle,
            children: _stylePlainSegment(
              subText,
              subStyle,
              italicVariables: italicVariables,
            ),
          ),
        ),
      ),
    );
  }

  /// Styles single-letter math variables (`x`, `y`, `u`, `v`, `w`, `n`, `c`,
  /// `a`, `b`, `f`, `e`, `i`) in classic italic serif while keeping English
  /// words (`Let`, `Find`, `and`, `so`) and math functions (`sin`, `cos`, `ln`)
  /// crisp and upright.
  static List<InlineSpan> _stylePlainSegment(
    String text,
    TextStyle baseStyle, {
    required bool italicVariables,
  }) {
    if (!italicVariables || text.isEmpty) {
      return [TextSpan(text: text)];
    }
    final spans = <InlineSpan>[];
    final wordRe = RegExp(r'[a-zA-Z]+');
    var last = 0;
    const mathVars = {
      'x', 'y', 'z', 'u', 'v', 'w', 't', 'n', 'k', 'c', 'a', 'b', 'f', 'g',
      'h', 'e', 'i', 'C', 'I', 'F',
    };
    final italicStyle = baseStyle.copyWith(fontStyle: FontStyle.italic);

    for (final m in wordRe.allMatches(text)) {
      if (m.start > last) {
        spans.add(TextSpan(text: text.substring(last, m.start)));
      }
      final token = m.group(0)!;
      if (token.length == 1 && mathVars.contains(token)) {
        spans.add(TextSpan(text: token, style: italicStyle));
      } else if (token.length == 2 &&
          token.startsWith('d') &&
          mathVars.contains(token[1])) {
        // Leibniz differential `dx`, `dy`, `du`, `dv`, `dw`: upright `d` + italic variable
        spans.add(const TextSpan(text: 'd'));
        spans.add(TextSpan(text: token[1], style: italicStyle));
      } else {
        spans.add(TextSpan(text: token));
      }
      last = m.end;
    }
    if (last < text.length) {
      spans.add(TextSpan(text: text.substring(last)));
    }
    return spans;
  }
}

class _FractionMatch {
  final int start;
  final int end;
  final String numerator;
  final String denominator;

  const _FractionMatch({
    required this.start,
    required this.end,
    required this.numerator,
    required this.denominator,
  });
}
