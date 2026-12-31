// lib/features/laboratory/engines/cs_workstation_engine.dart
// 100% offline executable Computer Science Practical Workstation engines:
//   1. Spreadsheet Formula Evaluator (=SUM, =AVERAGE, =MIN, =MAX, =COUNT, =IF, arithmetic)
//   2. Relational SQL Query Runner (SELECT, FROM, WHERE, ORDER BY, LIMIT, aggregates)
//   3. Structured Pseudocode Interpreter (SET, FOR, WHILE, IF/ELSE, PRINT + trace table)

import 'dart:math' as math;

// =============================================================================
// 1. SPREADSHEET FORMULA ENGINE
// =============================================================================

class SpreadsheetResult {
  final Map<String, String> displayValues;
  final Map<String, double?> numericValues;
  final List<String> errors;

  const SpreadsheetResult({
    required this.displayValues,
    required this.numericValues,
    this.errors = const [],
  });
}

class OfflineSpreadsheetEngine {
  OfflineSpreadsheetEngine._();

  static final RegExp _cellRefRe = RegExp(r'\b([A-Z])([1-9][0-9]?)\b');
  static final RegExp _rangeRe =
      RegExp(r'^([A-Z])([1-9][0-9]?):([A-Z])([1-9][0-9]?)$');

  static SpreadsheetResult evaluate(Map<String, String> rawCells) {
    final normalized = <String, String>{
      for (final e in rawCells.entries) e.key.toUpperCase(): e.value.trim(),
    };
    final display = <String, String>{};
    final numeric = <String, double?>{};
    final errors = <String>[];

    String evalCell(String ref, Set<String> visiting) {
      if (display.containsKey(ref)) return display[ref]!;
      if (visiting.contains(ref)) {
        errors.add('Circular reference at $ref');
        return '#CYCLE!';
      }
      final raw = normalized[ref] ?? '';
      if (raw.isEmpty) {
        display[ref] = '';
        numeric[ref] = null;
        return '';
      }
      if (!raw.startsWith('=')) {
        display[ref] = raw;
        numeric[ref] = double.tryParse(raw);
        return raw;
      }

      visiting.add(ref);
      final expr = raw.substring(1).trim();
      final result = _evalFormula(expr, visiting, evalCell, numeric, errors);
      visiting.remove(ref);

      display[ref] = result;
      numeric[ref] = double.tryParse(result);
      return result;
    }

    for (final key in normalized.keys) {
      evalCell(key, <String>{});
    }

    return SpreadsheetResult(
      displayValues: display,
      numericValues: numeric,
      errors: errors,
    );
  }

  static List<double> _expandRangeNumbers(
    String arg,
    Set<String> visiting,
    String Function(String, Set<String>) evalCell,
    Map<String, double?> numeric,
  ) {
    final trimmed = arg.trim().toUpperCase();
    final m = _rangeRe.firstMatch(trimmed);
    if (m != null) {
      final c1 = m.group(1)!.codeUnitAt(0);
      final r1 = int.parse(m.group(2)!);
      final c2 = m.group(3)!.codeUnitAt(0);
      final r2 = int.parse(m.group(4)!);
      final out = <double>[];
      for (int c = math.min(c1, c2); c <= math.max(c1, c2); c++) {
        for (int r = math.min(r1, r2); r <= math.max(r1, r2); r++) {
          final id = '${String.fromCharCode(c)}$r';
          final str = evalCell(id, visiting);
          final n = numeric[id] ?? double.tryParse(str);
          if (n != null) out.add(n);
        }
      }
      return out;
    }
    if (_cellRefRe.hasMatch(trimmed) && trimmed.length <= 3) {
      final str = evalCell(trimmed, visiting);
      final n = numeric[trimmed] ?? double.tryParse(str);
      return n == null ? const [] : [n];
    }
    final lit = double.tryParse(trimmed);
    return lit == null ? const [] : [lit];
  }

  static String _formatNum(double v) {
    if ((v - v.roundToDouble()).abs() < 1e-9) {
      return v.round().toString();
    }
    return v.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  static String _evalFormula(
    String expr,
    Set<String> visiting,
    String Function(String, Set<String>) evalCell,
    Map<String, double?> numeric,
    List<String> errors,
  ) {
    final upper = expr.toUpperCase();

    // IF(cond, trueVal, falseVal)
    if (upper.startsWith('IF(') && expr.endsWith(')')) {
      final inner = expr.substring(3, expr.length - 1);
      final parts = _splitTopLevelArgs(inner);
      if (parts.length == 3) {
        final cond = _evalCondition(parts[0], visiting, evalCell);
        final chosen = (cond ? parts[1] : parts[2]).trim();
        if ((chosen.startsWith('"') && chosen.endsWith('"')) ||
            (chosen.startsWith("'") && chosen.endsWith("'"))) {
          return chosen.substring(1, chosen.length - 1);
        }
        return _evalFormula(chosen, visiting, evalCell, numeric, errors);
      }
    }

    // Aggregate functions: SUM, AVERAGE, MIN, MAX, COUNT
    final fnMatch =
        RegExp(r'^(SUM|AVERAGE|AVG|MIN|MAX|COUNT)\((.*)\)$', caseSensitive: false)
            .firstMatch(expr);
    if (fnMatch != null) {
      final fn = fnMatch.group(1)!.toUpperCase();
      final args = _splitTopLevelArgs(fnMatch.group(2)!);
      final vals = <double>[];
      for (final a in args) {
        vals.addAll(_expandRangeNumbers(a, visiting, evalCell, numeric));
      }
      if (fn == 'COUNT') return vals.length.toString();
      if (vals.isEmpty) return '0';
      switch (fn) {
        case 'SUM':
          return _formatNum(vals.reduce((a, b) => a + b));
        case 'AVERAGE':
        case 'AVG':
          return _formatNum(vals.reduce((a, b) => a + b) / vals.length);
        case 'MIN':
          return _formatNum(vals.reduce(math.min));
        case 'MAX':
          return _formatNum(vals.reduce(math.max));
      }
    }

    // Substitute cell references for arithmetic evaluation
    final substituted = expr.toUpperCase().replaceAllMapped(_cellRefRe, (m) {
      final id = m.group(0)!;
      final str = evalCell(id, visiting);
      final n = numeric[id] ?? double.tryParse(str) ?? 0.0;
      return n.toString();
    });

    final val = _evalArithmetic(substituted);
    if (val == null || val.isNaN || val.isInfinite) {
      errors.add('Invalid formula: =$expr');
      return '#ERR!';
    }
    return _formatNum(val);
  }

  static bool _evalCondition(
    String cond,
    Set<String> visiting,
    String Function(String, Set<String>) evalCell,
  ) {
    for (final op in ['>=', '<=', '!=', '==', '=', '>', '<']) {
      final idx = cond.indexOf(op);
      if (idx > 0) {
        final lhsRaw = cond.substring(0, idx).trim();
        final rhsRaw = cond.substring(idx + op.length).trim();
        final lhs = _resolveScalar(lhsRaw, visiting, evalCell);
        final rhs = _resolveScalar(rhsRaw, visiting, evalCell);
        final lNum = double.tryParse(lhs);
        final rNum = double.tryParse(rhs);
        if (lNum != null && rNum != null) {
          return switch (op) {
            '>=' => lNum >= rNum,
            '<=' => lNum <= rNum,
            '!=' => (lNum - rNum).abs() > 1e-9,
            '==' || '=' => (lNum - rNum).abs() <= 1e-9,
            '>' => lNum > rNum,
            '<' => lNum < rNum,
            _ => false,
          };
        }
        return op == '!=' ? lhs != rhs : lhs == rhs;
      }
    }
    return false;
  }

  static String _resolveScalar(
    String token,
    Set<String> visiting,
    String Function(String, Set<String>) evalCell,
  ) {
    final t = token.trim();
    if ((t.startsWith('"') && t.endsWith('"')) ||
        (t.startsWith("'") && t.endsWith("'"))) {
      return t.substring(1, t.length - 1);
    }
    final up = t.toUpperCase();
    if (_cellRefRe.hasMatch(up) && up.length <= 3) {
      return evalCell(up, visiting);
    }
    return t;
  }

  static List<String> _splitTopLevelArgs(String input) {
    final out = <String>[];
    var depth = 0;
    var inQuotes = false;
    var start = 0;
    for (int i = 0; i < input.length; i++) {
      final ch = input[i];
      if (ch == '"' || ch == "'") inQuotes = !inQuotes;
      if (!inQuotes) {
        if (ch == '(') depth++;
        if (ch == ')') depth--;
        if (ch == ',' && depth == 0) {
          out.add(input.substring(start, i));
          start = i + 1;
        }
      }
    }
    out.add(input.substring(start));
    return out;
  }

  static double? _evalArithmetic(String expr) {
    final parser = _ArithParser(expr.replaceAll(' ', ''));
    try {
      final res = parser.parseExpression();
      if (!parser.isAtEnd) return null;
      return res;
    } catch (_) {
      return null;
    }
  }
}

class _ArithParser {
  final String s;
  int pos = 0;
  _ArithParser(this.s);

  bool get isAtEnd => pos >= s.length;

  double parseExpression() {
    var val = parseTerm();
    while (!isAtEnd) {
      if (s[pos] == '+') {
        pos++;
        val += parseTerm();
      } else if (s[pos] == '-') {
        pos++;
        val -= parseTerm();
      } else {
        break;
      }
    }
    return val;
  }

  double parseTerm() {
    var val = parseFactor();
    while (!isAtEnd) {
      if (s[pos] == '*') {
        pos++;
        val *= parseFactor();
      } else if (s[pos] == '/') {
        pos++;
        final d = parseFactor();
        val = d == 0 ? double.nan : val / d;
      } else {
        break;
      }
    }
    return val;
  }

  double parseFactor() {
    if (isAtEnd) throw const FormatException('Unexpected end');
    if (s[pos] == '-') {
      pos++;
      return -parseFactor();
    }
    if (s[pos] == '+') {
      pos++;
      return parseFactor();
    }
    if (s[pos] == '(') {
      pos++;
      final val = parseExpression();
      if (isAtEnd || s[pos] != ')') throw const FormatException('Missing )');
      pos++;
      return val;
    }
    final start = pos;
    while (!isAtEnd && (RegExp(r'[0-9.]').hasMatch(s[pos]))) {
      pos++;
    }
    if (start == pos) throw const FormatException('Expected number');
    return double.parse(s.substring(start, pos));
  }
}

// =============================================================================
// 2. RELATIONAL SQL ENGINE (Offline Sample School Database)
// =============================================================================

class SqlQueryResult {
  final List<String> columns;
  final List<List<String>> rows;
  final String? error;
  final int elapsedMs;

  const SqlQueryResult({
    this.columns = const [],
    this.rows = const [],
    this.error,
    this.elapsedMs = 0,
  });

  bool get isOk => error == null;
}

class OfflineSqlEngine {
  OfflineSqlEngine._();

  static const Map<String, List<Map<String, dynamic>>> tables = {
    'students': [
      {'id': 1, 'name': 'Amadou Bello', 'form': 'Lower Sixth', 'stream': 'Science', 'average': 84.5},
      {'id': 2, 'name': 'Clarisse Ngono', 'form': 'Upper Sixth', 'stream': 'Science', 'average': 91.2},
      {'id': 3, 'name': 'Brice Tchoupo', 'form': 'Form 5', 'stream': 'Arts', 'average': 73.0},
      {'id': 4, 'name': 'Diane Fotso', 'form': 'Lower Sixth', 'stream': 'Science', 'average': 79.8},
      {'id': 5, 'name': 'Emmanuel Ndi', 'form': 'Form 5', 'stream': 'Science', 'average': 68.4},
      {'id': 6, 'name': 'Fadimatou Oumar', 'form': 'Upper Sixth', 'stream': 'Arts', 'average': 88.0},
    ],
    'subjects': [
      {'code': 'PHY', 'title': 'Physics', 'coefficient': 5, 'department': 'Sciences'},
      {'code': 'CHE', 'title': 'Chemistry', 'coefficient': 4, 'department': 'Sciences'},
      {'code': 'BIO', 'title': 'Biology', 'coefficient': 4, 'department': 'Sciences'},
      {'code': 'CSC', 'title': 'Computer Science', 'coefficient': 4, 'department': 'Sciences'},
      {'code': 'MAT', 'title': 'Mathematics', 'coefficient': 5, 'department': 'Sciences'},
      {'code': 'HIS', 'title': 'History', 'coefficient': 3, 'department': 'Humanities'},
    ],
  };

  static SqlQueryResult execute(String rawSql) {
    final sw = Stopwatch()..start();
    final sql = rawSql.trim().replaceAll(RegExp(r';+$'), '').trim();
    if (sql.isEmpty) {
      return const SqlQueryResult(error: 'Enter a SELECT query to run.');
    }

    final re = RegExp(
      r'^SELECT\s+(.+?)\s+FROM\s+([a-zA-Z_][a-zA-Z0-9_]*)(?:\s+WHERE\s+(.+?))?(?:\s+ORDER\s+BY\s+([a-zA-Z_][a-zA-Z0-9_]*)(?:\s+(ASC|DESC))?)?(?:\s+LIMIT\s+(\d+))?$',
      caseSensitive: false,
      dotAll: true,
    );
    final match = re.firstMatch(sql);
    if (match == null) {
      return const SqlQueryResult(
        error:
            'Syntax supported: SELECT <cols|*|COUNT(*)|AVG(col)> FROM <students|subjects> [WHERE col op val] [ORDER BY col ASC|DESC] [LIMIT n]',
      );
    }

    final selectRaw = match.group(1)!.trim();
    final tableName = match.group(2)!.toLowerCase();
    final whereRaw = match.group(3)?.trim();
    final orderCol = match.group(4)?.trim();
    final orderDir = (match.group(5) ?? 'ASC').toUpperCase();
    final limit = match.group(6) != null ? int.tryParse(match.group(6)!) : null;

    final source = tables[tableName];
    if (source == null) {
      return SqlQueryResult(
        error:
            'Unknown table "$tableName". Available tables: ${tables.keys.join(", ")}.',
      );
    }

    var filtered = List<Map<String, dynamic>>.from(source);

    if (whereRaw != null && whereRaw.isNotEmpty) {
      final wMatch = RegExp(
        r'^([a-zA-Z_][a-zA-Z0-9_]*)\s*(>=|<=|!=|=|>|<|LIKE)\s*(.+)$',
        caseSensitive: false,
      ).firstMatch(whereRaw);
      if (wMatch == null) {
        return SqlQueryResult(error: 'Could not parse WHERE clause: $whereRaw');
      }
      final col = wMatch.group(1)!.toLowerCase();
      final op = wMatch.group(2)!.toUpperCase();
      var rhs = wMatch.group(3)!.trim();
      if ((rhs.startsWith("'") && rhs.endsWith("'")) ||
          (rhs.startsWith('"') && rhs.endsWith('"'))) {
        rhs = rhs.substring(1, rhs.length - 1);
      }

      filtered = filtered.where((row) {
        final v = row[col];
        if (v == null) return false;
        if (op == 'LIKE') {
          final pattern = rhs.replaceAll('%', '').toLowerCase();
          return v.toString().toLowerCase().contains(pattern);
        }
        final vNum = v is num ? v.toDouble() : double.tryParse(v.toString());
        final rNum = double.tryParse(rhs);
        if (vNum != null && rNum != null) {
          return switch (op) {
            '>=' => vNum >= rNum,
            '<=' => vNum <= rNum,
            '!=' => (vNum - rNum).abs() > 1e-9,
            '=' => (vNum - rNum).abs() <= 1e-9,
            '>' => vNum > rNum,
            '<' => vNum < rNum,
            _ => false,
          };
        }
        final eq = v.toString().toLowerCase() == rhs.toLowerCase();
        return op == '!=' ? !eq : eq;
      }).toList();
    }

    // Aggregate queries: COUNT(*), AVG(col), MAX(col), MIN(col)
    final aggMatch = RegExp(r'^(COUNT|AVG|MAX|MIN)\((.+)\)$', caseSensitive: false)
        .firstMatch(selectRaw);
    if (aggMatch != null) {
      final fn = aggMatch.group(1)!.toUpperCase();
      final arg = aggMatch.group(2)!.trim().toLowerCase();
      if (fn == 'COUNT') {
        return SqlQueryResult(
          columns: ['COUNT($arg)'],
          rows: [
            [filtered.length.toString()]
          ],
          elapsedMs: sw.elapsedMilliseconds,
        );
      }
      final nums = filtered
          .map((r) => r[arg])
          .whereType<num>()
          .map((n) => n.toDouble())
          .toList();
      if (nums.isEmpty) {
        return SqlQueryResult(
          columns: ['$fn($arg)'],
          rows: [
            ['NULL']
          ],
          elapsedMs: sw.elapsedMilliseconds,
        );
      }
      final val = switch (fn) {
        'AVG' => nums.reduce((a, b) => a + b) / nums.length,
        'MAX' => nums.reduce(math.max),
        'MIN' => nums.reduce(math.min),
        _ => 0.0,
      };
      return SqlQueryResult(
        columns: ['$fn($arg)'],
        rows: [
          [val.toStringAsFixed(2)]
        ],
        elapsedMs: sw.elapsedMilliseconds,
      );
    }

    if (orderCol != null) {
      final col = orderCol.toLowerCase();
      filtered.sort((a, b) {
        final av = a[col];
        final bv = b[col];
        int cmp;
        if (av is num && bv is num) {
          cmp = av.compareTo(bv);
        } else {
          cmp = av.toString().compareTo(bv.toString());
        }
        return orderDir == 'DESC' ? -cmp : cmp;
      });
    }

    if (limit != null && limit >= 0 && filtered.length > limit) {
      filtered = filtered.take(limit).toList();
    }

    final allCols = source.first.keys.toList();
    final cols = selectRaw == '*'
        ? allCols
        : selectRaw
            .split(',')
            .map((c) => c.trim().toLowerCase())
            .where((c) => c.isNotEmpty)
            .toList();

    for (final c in cols) {
      if (!allCols.contains(c)) {
        return SqlQueryResult(
          error: 'Unknown column "$c". Available: ${allCols.join(", ")}.',
        );
      }
    }

    final rows = filtered
        .map((r) => cols.map((c) => r[c]?.toString() ?? '').toList())
        .toList();

    return SqlQueryResult(
      columns: cols,
      rows: rows,
      elapsedMs: sw.elapsedMilliseconds,
    );
  }
}

// =============================================================================
// 3. STRUCTURED PSEUDOCODE INTERPRETER & TRACE TABLE GENERATOR
// =============================================================================

class PseudocodeTraceStep {
  final int step;
  final int lineNumber;
  final String statement;
  final Map<String, String> variables;

  const PseudocodeTraceStep({
    required this.step,
    required this.lineNumber,
    required this.statement,
    required this.variables,
  });
}

class PseudocodeRunResult {
  final List<String> outputLines;
  final List<PseudocodeTraceStep> trace;
  final String? error;

  const PseudocodeRunResult({
    this.outputLines = const [],
    this.trace = const [],
    this.error,
  });
}

class OfflinePseudocodeEngine {
  OfflinePseudocodeEngine._();

  static const int _maxSteps = 200;

  static PseudocodeRunResult run(String code) {
    final lines = code.split('\n');
    final vars = <String, double>{};
    final output = <String>[];
    final trace = <PseudocodeTraceStep>[];
    var steps = 0;

    double evalExpr(String expr) {
      final replaced = expr.replaceAllMapped(RegExp(r'\b[a-zA-Z_][a-zA-Z0-9_]*\b'),
          (m) {
        final name = m.group(0)!;
        if (vars.containsKey(name)) return vars[name]!.toString();
        return name;
      });
      final res = OfflineSpreadsheetEngine._evalArithmetic(replaced);
      if (res == null || res.isNaN) {
        throw FormatException('Cannot evaluate "$expr"');
      }
      return res;
    }

    bool evalCond(String cond) {
      for (final op in ['>=', '<=', '!=', '==', '=', '>', '<']) {
        final idx = cond.indexOf(op);
        if (idx > 0) {
          final l = evalExpr(cond.substring(0, idx).trim());
          final r = evalExpr(cond.substring(idx + op.length).trim());
          return switch (op) {
            '>=' => l >= r,
            '<=' => l <= r,
            '!=' => (l - r).abs() > 1e-9,
            '==' || '=' => (l - r).abs() <= 1e-9,
            '>' => l > r,
            '<' => l < r,
            _ => false,
          };
        }
      }
      throw FormatException('Invalid condition "$cond"');
    }

    void recordTrace(int lineIdx, String stmt) {
      steps++;
      if (steps > _maxSteps) {
        throw const FormatException('Execution limit (200 steps) reached — check loop bounds.');
      }
      trace.add(PseudocodeTraceStep(
        step: steps,
        lineNumber: lineIdx + 1,
        statement: stmt,
        variables: {
          for (final e in vars.entries)
            e.key: OfflineSpreadsheetEngine._formatNum(e.value),
        },
      ));
    }

    void execRange(int start, int end) {
      var i = start;
      while (i < end) {
        final raw = lines[i].trim();
        if (raw.isEmpty || raw.startsWith('//') || raw.startsWith('#')) {
          i++;
          continue;
        }
        final upper = raw.toUpperCase();

        // FOR var = a TO b
        final forM = RegExp(
          r'^FOR\s+([a-zA-Z_][a-zA-Z0-9_]*)\s*=\s*(.+?)\s+TO\s+(.+)$',
          caseSensitive: false,
        ).firstMatch(raw);
        if (forM != null) {
          final endForIdx = _findMatchingEnd(lines, i, 'FOR', 'ENDFOR');
          final varName = forM.group(1)!;
          final fromVal = evalExpr(forM.group(2)!).round();
          final toVal = evalExpr(forM.group(3)!).round();
          for (int v = fromVal; v <= toVal; v++) {
            vars[varName] = v.toDouble();
            recordTrace(i, 'FOR $varName = $v');
            execRange(i + 1, endForIdx);
          }
          i = endForIdx + 1;
          continue;
        }

        // WHILE cond
        if (upper.startsWith('WHILE ')) {
          final endWhileIdx = _findMatchingEnd(lines, i, 'WHILE', 'ENDWHILE');
          final cond = raw.substring(6).trim();
          while (evalCond(cond)) {
            recordTrace(i, raw);
            execRange(i + 1, endWhileIdx);
          }
          i = endWhileIdx + 1;
          continue;
        }

        // IF cond THEN
        if (upper.startsWith('IF ')) {
          final endIfIdx = _findMatchingEnd(lines, i, 'IF', 'ENDIF');
          final elseIdx = _findMatchingElse(lines, i, endIfIdx);
          final cond = raw
              .substring(3)
              .replaceFirst(RegExp(r'\s+THEN$', caseSensitive: false), '')
              .trim();
          final ok = evalCond(cond);
          recordTrace(i, '$raw -> ${ok ? "TRUE" : "FALSE"}');
          if (ok) {
            execRange(i + 1, elseIdx ?? endIfIdx);
          } else if (elseIdx != null) {
            execRange(elseIdx + 1, endIfIdx);
          }
          i = endIfIdx + 1;
          continue;
        }

        // PRINT ...
        if (upper.startsWith('PRINT ') || upper.startsWith('OUTPUT ')) {
          final arg = raw.replaceFirst(
              RegExp(r'^(PRINT|OUTPUT)\s+', caseSensitive: false), '');
          if ((arg.startsWith('"') && arg.endsWith('"')) ||
              (arg.startsWith("'") && arg.endsWith("'"))) {
            output.add(arg.substring(1, arg.length - 1));
          } else {
            final v = evalExpr(arg);
            output.add(OfflineSpreadsheetEngine._formatNum(v));
          }
          recordTrace(i, raw);
          i++;
          continue;
        }

        // SET x = expr  OR  x = expr
        final assignM = RegExp(
          r'^(?:SET\s+)?([a-zA-Z_][a-zA-Z0-9_]*)\s*(?:<-|=)\s*(.+)$',
          caseSensitive: false,
        ).firstMatch(raw);
        if (assignM != null) {
          final name = assignM.group(1)!;
          final val = evalExpr(assignM.group(2)!);
          vars[name] = val;
          recordTrace(i, raw);
          i++;
          continue;
        }

        throw FormatException('Line ${i + 1}: Unrecognised statement "$raw"');
      }
    }

    try {
      execRange(0, lines.length);
      return PseudocodeRunResult(outputLines: output, trace: trace);
    } catch (e) {
      return PseudocodeRunResult(
        outputLines: output,
        trace: trace,
        error: e.toString().replaceFirst('FormatException: ', ''),
      );
    }
  }

  static int _findMatchingEnd(
    List<String> lines,
    int startIdx,
    String openKw,
    String closeKw,
  ) {
    var depth = 0;
    for (int i = startIdx; i < lines.length; i++) {
      final up = lines[i].trim().toUpperCase();
      if (up.startsWith('$openKw ')) depth++;
      if (up == closeKw || up == 'END $openKw') {
        depth--;
        if (depth == 0) return i;
      }
    }
    throw FormatException('Missing $closeKw for $openKw on line ${startIdx + 1}');
  }

  static int? _findMatchingElse(List<String> lines, int ifIdx, int endIfIdx) {
    var depth = 0;
    for (int i = ifIdx + 1; i < endIfIdx; i++) {
      final up = lines[i].trim().toUpperCase();
      if (up.startsWith('IF ')) depth++;
      if (up == 'ENDIF' || up == 'END IF') depth--;
      if (up == 'ELSE' && depth == 0) return i;
    }
    return null;
  }
}
