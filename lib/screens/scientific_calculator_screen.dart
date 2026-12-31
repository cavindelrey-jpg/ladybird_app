// lib/screens/scientific_calculator_screen.dart
// Academia Hyper-Scientific Calculator — 100% offline mathematical computing
// environment (Standard/Sci, CAS & Solver, Graphing, Matrix & Stats, Physics & Units).

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../math/linear_algebra.dart';
import '../math/math_engine.dart';
import '../math/math_pretty.dart';
import '../math/physics_units.dart';
import '../math/statistics_engine.dart';
import '../theme/app_theme.dart';
import '../theme/app_colors.dart';
import '../l10n/app_strings.dart';
import 'calculator_graph_view.dart';

class ScientificCalculatorScreen extends StatefulWidget {
  const ScientificCalculatorScreen({super.key});

  @override
  State<ScientificCalculatorScreen> createState() =>
      _ScientificCalculatorScreenState();
}

class _ScientificCalculatorScreenState extends State<ScientificCalculatorScreen>
    with SingleTickerProviderStateMixin {
  static const _historyPrefsKey = 'academia_calc_history_v1';
  static const _varsPrefsKey = 'academia_calc_vars_v1';

  late final TabController _tabs;
  String _expr = '';
  String _result = '0';
  bool _degrees = true;
  bool _inverse = false;
  bool _sciExpanded = false;
  double _memory = 0;
  final Map<String, Complex> _vars = {};
  final List<(String expr, String res)> _history = [];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 5, vsync: this);
    _loadPersisted();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _loadPersisted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawHist = prefs.getString(_historyPrefsKey);
      if (rawHist != null) {
        final list = jsonDecode(rawHist) as List;
        _history
          ..clear()
          ..addAll(list.map((e) => (e['e'] as String, e['r'] as String)));
      }
      final rawVars = prefs.getString(_varsPrefsKey);
      if (rawVars != null) {
        final map = Map<String, dynamic>.from(jsonDecode(rawVars) as Map);
        map.forEach((k, v) {
          if (v is Map) {
            _vars[k] = Complex(
                (v['re'] as num).toDouble(), (v['im'] as num).toDouble());
          }
        });
      }
      if (mounted) setState(() {});
    } catch (_) {}
  }

  Future<void> _savePersisted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _historyPrefsKey,
        jsonEncode(_history.map((h) => {'e': h.$1, 'r': h.$2}).toList()),
      );
      await prefs.setString(
        _varsPrefsKey,
        jsonEncode(_vars.map((k, v) => MapEntry(k, {'re': v.re, 'im': v.im}))),
      );
    } catch (_) {}
  }

  void _append(String token) {
    HapticFeedback.selectionClick();
    setState(() {
      _expr += token;
      _evaluatePreview();
    });
  }

  void _clear() {
    HapticFeedback.selectionClick();
    setState(() {
      _expr = '';
      _result = '0';
    });
  }

  void _backspace() {
    if (_expr.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _expr = _expr.substring(0, _expr.length - 1);
      _evaluatePreview();
    });
  }

  void _evaluatePreview() {
    if (_expr.trim().isEmpty) {
      _result = '0';
      return;
    }
    final res = MathEngine.evaluate(_expr, vars: _vars, degrees: _degrees);
    if (!res.hasError) {
      _result = res.numericResult;
    }
  }

  void _commitEquals() {
    if (_expr.trim().isEmpty) return;
    HapticFeedback.lightImpact();
    final res = MathEngine.evaluate(_expr, vars: _vars, degrees: _degrees);
    setState(() {
      _result = res.hasError ? 'Error' : res.numericResult;
      if (!res.hasError) {
        _history.insert(0, (_expr, _result));
        if (_history.length > 50) _history.removeLast();
        final ansNum = double.tryParse(_result);
        if (ansNum != null) _vars['ans'] = Complex(ansNum);
        _expr = _result;
        _savePersisted();
      }
    });
  }

  void _showHistory() {
    final ac = AppColors.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ac.surf,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
              child: Row(
                children: [
                  Text('Calculation History',
                      style: AppText.title.copyWith(color: ac.txt)),
                  const Spacer(),
                  if (_history.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        setState(() => _history.clear());
                        _savePersisted();
                        Navigator.pop(ctx);
                      },
                      child: const Text('Clear'),
                    ),
                ],
              ),
            ),
            if (_history.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text('No calculations yet',
                    style: AppText.bodySm.copyWith(color: ac.muted)),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _history.length,
                  separatorBuilder: (_, __) => Divider(height: 1, color: ac.bdr2),
                  itemBuilder: (_, i) {
                    final (e, r) = _history[i];
                    return ListTile(
                      title: Text(e, style: AppText.bodySm.copyWith(color: ac.txt2)),
                      trailing: Text('= $r',
                          style: AppText.title.copyWith(color: ac.primary)),
                      onTap: () {
                        Navigator.pop(ctx);
                        setState(() {
                          _expr = r;
                          _result = r;
                        });
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    return Scaffold(
      backgroundColor: ac.bg,
      appBar: AppBar(
        backgroundColor: ac.bg,
        elevation: 0,
        title: Text(context.tr('Scientific Calculator', 'Calculatrice Scientifique'),
            style: AppText.title.copyWith(fontSize: 17, color: ac.txt)),
        iconTheme: IconThemeData(color: ac.txt),
        actions: [
          TextButton(
            onPressed: () => setState(() {
              _degrees = !_degrees;
              _evaluatePreview();
            }),
            child: Text(
              _degrees ? 'DEG' : 'RAD',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: ac.primary,
              ),
            ),
          ),
          IconButton(
            tooltip: 'History',
            icon: Icon(Icons.history_rounded, color: ac.txt2),
            onPressed: _showHistory,
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: ac.primary,
          unselectedLabelColor: ac.muted,
          indicatorColor: ac.primary,
          labelStyle:
              GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700),
          tabs: const [
            Tab(text: 'Scientific'),
            Tab(text: 'CAS & Solver'),
            Tab(text: 'Graph'),
            Tab(text: 'Matrix & Stats'),
            Tab(text: 'Physics & Units'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _buildStandardSciTab(ac),
          _CasSolverTab(degrees: _degrees),
          const CalculatorGraphView(),
          const _MatrixStatsTab(),
          const _PhysicsUnitsTab(),
        ],
      ),
    );
  }

  Widget _buildStandardSciTab(AppColors ac) {
    final prettyExpr = _expr.isEmpty ? '0' : MathPretty.normalizeDisplay(_expr);
    return SafeArea(
      top: false,
      child: Column(
        children: [
          // ── Display Area ───────────────────────────────────────────────
          Expanded(
            flex: _sciExpanded ? 2 : 3,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                18,
                _sciExpanded ? 4 : 10,
                18,
                _sciExpanded ? 6 : 12,
              ),
              alignment: Alignment.bottomRight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (_memory != 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: ac.primaryBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'M = ${_memory.toStringAsFixed(2)}',
                            style: AppText.caption.copyWith(
                              color: ac.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          Clipboard.setData(ClipboardData(text: _result));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Result copied'),
                              duration: Duration(milliseconds: 1200),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.copy_rounded,
                                  size: 13, color: ac.primary),
                              const SizedBox(width: 4),
                              Text(
                                'Copy',
                                style: AppText.caption.copyWith(
                                  color: ac.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.bottomRight,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              prettyExpr,
                              maxLines: 1,
                              style: GoogleFonts.inter(
                                fontSize: _sciExpanded ? 17 : 22,
                                fontWeight: FontWeight.w500,
                                color: ac.txt2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _result,
                              maxLines: 1,
                              style: GoogleFonts.sora(
                                fontSize: _sciExpanded ? 32 : 44,
                                fontWeight: FontWeight.w700,
                                color: ac.txt,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Utility Strip: Expandable Scientific Toggle (left) + Backspace & Clear (upper-right) ─
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            decoration: BoxDecoration(
              color: ac.surf,
              border: Border(
                top: BorderSide(color: ac.bdr),
                bottom: BorderSide(color: ac.bdr2),
              ),
            ),
            child: Row(
              children: [
                Material(
                  color: _sciExpanded ? ac.primaryBg : ac.surf2,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    key: const ValueKey('sci_drawer_toggle'),
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _sciExpanded = !_sciExpanded);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _sciExpanded
                              ? ac.primary.withValues(alpha: 0.45)
                              : ac.bdr,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.functions_rounded,
                            size: 16,
                            color: _sciExpanded ? ac.primary : ac.txt2,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Scientific',
                            style: GoogleFonts.inter(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: _sciExpanded ? ac.primary : ac.txt,
                            ),
                          ),
                          const SizedBox(width: 4),
                          AnimatedRotation(
                            turns: _sciExpanded ? 0.5 : 0.0,
                            duration: Dur.fast,
                            child: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 16,
                              color: _sciExpanded ? ac.primary : ac.txt2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                // Backspace
                Material(
                  color: ac.surf2,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: _backspace,
                    child: Container(
                      width: 48,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: ac.bdr),
                      ),
                      child: Text(
                        '⌫',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: ac.txt,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Conventional Upper-Right Clear / Cancel button
                Material(
                  color: ac.redBg,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: _clear,
                    child: Container(
                      width: 56,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: ac.red.withValues(alpha: 0.35)),
                      ),
                      child: Text(
                        'C',
                        style: GoogleFonts.sora(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: ac.red,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Expandable Scientific Function Drawer ──────────────────────
          AnimatedSize(
            duration: Dur.med,
            curve: Curves.easeOutCubic,
            child: _sciExpanded
                ? Container(
                    color: ac.surf2,
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _compactSciRow([
                          _sciKey('INV',
                              () => setState(() => _inverse = !_inverse),
                              active: _inverse),
                          _sciKey('MC', () => setState(() => _memory = 0)),
                          _sciKey('MR', () => _append(_memory.toString())),
                          _sciKey('M+', () {
                            final v = double.tryParse(_result);
                            if (v != null) setState(() => _memory += v);
                          }),
                          _sciKey('i', () => _append('i')),
                        ]),
                        const SizedBox(height: 5),
                        _compactSciRow([
                          _sciKey(_inverse ? 'sinh' : 'sin',
                              () => _append(_inverse ? 'sinh(' : 'sin(')),
                          _sciKey(_inverse ? 'cosh' : 'cos',
                              () => _append(_inverse ? 'cosh(' : 'cos(')),
                          _sciKey(_inverse ? 'tanh' : 'tan',
                              () => _append(_inverse ? 'tanh(' : 'tan(')),
                          _sciKey(_inverse ? 'eˣ' : 'ln',
                              () => _append(_inverse ? 'exp(' : 'ln(')),
                          _sciKey('log', () => _append('log(')),
                        ]),
                        const SizedBox(height: 5),
                        _compactSciRow([
                          _sciKey('√', () => _append('sqrt(')),
                          _sciKey('xʸ', () => _append('^')),
                          _sciKey('n!', () => _append('!')),
                          _sciKey('π', () => _append('π')),
                          _sciKey('e', () => _append('e')),
                        ]),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),

          // ── Clean 4-Column Standard Keypad ─────────────────────────────
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                children: [
                  _row([
                    _opKey('(', () => _append('(')),
                    _opKey(')', () => _append(')')),
                    _opKey('%', () => _append('%')),
                    _opKey('÷', () => _append('÷'), color: ac.primary),
                  ]),
                  _row([
                    _numKey('7'),
                    _numKey('8'),
                    _numKey('9'),
                    _opKey('×', () => _append('×'), color: ac.primary),
                  ]),
                  _row([
                    _numKey('4'),
                    _numKey('5'),
                    _numKey('6'),
                    _opKey('−', () => _append('-'), color: ac.primary),
                  ]),
                  _row([
                    _numKey('1'),
                    _numKey('2'),
                    _numKey('3'),
                    _opKey('+', () => _append('+'), color: ac.primary),
                  ]),
                  _row([
                    _numKey('00'),
                    _numKey('0'),
                    _numKey('.'),
                    _equalsKey(),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _compactSciRow(List<Widget> children) => SizedBox(
        height: 35,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children
              .map((w) => Expanded(
                  child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: w)))
              .toList(),
        ),
      );

  Widget _row(List<Widget> children) => Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children
              .map((w) => Expanded(
                  child: Padding(padding: const EdgeInsets.all(4), child: w)))
              .toList(),
        ),
      );

  Widget _numKey(String label) {
    final ac = AppColors.of(context);
    return _keyBtn(
      label: label,
      bg: ac.surf,
      fg: ac.txt,
      border: ac.bdr,
      onTap: () => _append(label),
    );
  }

  Widget _opKey(String label, VoidCallback onTap, {Color? color}) {
    final ac = AppColors.of(context);
    return _keyBtn(
      label: label,
      bg: ac.surf2,
      fg: color ?? ac.txt,
      border: ac.bdr,
      onTap: onTap,
    );
  }

  Widget _sciKey(String label, VoidCallback onTap, {bool active = false}) {
    final ac = AppColors.of(context);
    return _keyBtn(
      label: label,
      bg: active ? ac.primaryBg : ac.surf3,
      fg: active ? ac.primary : ac.txt2,
      fontSize: 12.5,
      onTap: onTap,
    );
  }

  Widget _equalsKey() {
    final ac = AppColors.of(context);
    return _keyBtn(
      label: '=',
      bg: ac.primary,
      fg: Colors.white,
      onTap: _commitEquals,
    );
  }

  Widget _keyBtn({
    required String label,
    required Color bg,
    required Color fg,
    Color? border,
    double fontSize = 17,
    required VoidCallback onTap,
  }) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          decoration: border != null
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: border),
                )
              : null,
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}

// ── CAS & Symbolic Solver Tab ────────────────────────────────────────────────

class _CasSolverTab extends StatefulWidget {
  final bool degrees;
  const _CasSolverTab({required this.degrees});

  @override
  State<_CasSolverTab> createState() => _CasSolverTabState();
}

class _CasSolverTabState extends State<_CasSolverTab> {
  final _ctrl = TextEditingController(text: 'diff(x^3 * sin(x), x)');
  MathEvalResult? _res;
  String _activeCategory = 'All';
  String _activePreset = 'Derivative';

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _run() {
    setState(() {
      _res = MathEngine.evaluate(_ctrl.text, degrees: widget.degrees);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    const categories = <String>[
      'All',
      'Calculus',
      'Algebra',
      'Sequences',
      'Vectors & Complex',
      'Number & Comb',
    ];
    const presets = <(String category, String label, String cmd)>[
      // Calculus
      ('Calculus', 'Derivative', 'diff(x^3 * sin(x), x)'),
      ('Calculus', '2nd Deriv', 'diff(exp(2*x), x, 2)'),
      ('Calculus', 'Chain Rule', 'diff((2*x + 1)^4, x)'),
      ('Calculus', 'Quotient', 'diff(x^2 / sin(x), x)'),
      ('Calculus', 'Indef ∫', 'integrate(3*x^2 + cos(x), x)'),
      ('Calculus', 'Definite ∫', 'integrate(sin(x), x, 0, pi)'),
      ('Calculus', 'Limit', 'limit(sin(x)/x, x, 0)'),
      ('Calculus', 'Taylor', 'taylor(exp(x), x, 0, 4)'),
      // Algebra
      ('Algebra', 'Simultaneous 2×2', 'simul(2*x + y = 7; x - y = 2)'),
      ('Algebra', 'Simultaneous 3×3', 'simul(x + y + z = 6; 2*x - y + z = 3; x + 2*y - z = 2)'),
      ('Algebra', 'Quadratic', 'x^2 - 5*x + 6 = 0'),
      ('Algebra', 'Complete Square', 'complete_square(x^2 - 6*x + 5)'),
      ('Algebra', 'Cubic Roots', 'poly_roots(x^3 - 6*x^2 + 11*x - 6)'),
      ('Algebra', 'Partial Fractions', 'partial(5*x - 1, x - 2, x + 1)'),
      ('Algebra', 'Inequality', 'ineq(-2*x + 5 <= 11)'),
      ('Algebra', 'Log Base', 'logbase(2, 32)'),
      // Sequences & Series
      ('Sequences', 'Arithmetic (AP)', 'ap(3, 4, 10)'),
      ('Sequences', 'Geometric (GP)', 'gp(8, 0.5, 6)'),
      ('Sequences', 'Sigma Series Σ', 'series(k^2 + 1, k, 1, 5)'),
      ('Sequences', 'Binomial', 'binomial(x, 2, 4)'),
      // Vectors & Complex
      ('Vectors & Complex', '3D Vectors', 'vec(3, 4, 0; 1, 2, 0)'),
      ('Vectors & Complex', 'Complex Polar', 'complex(3, 4)'),
      ('Vectors & Complex', 'De Moivre zⁿ', 'complex(1, 1, 4)'),
      ('Vectors & Complex', 'Complex Roots', 'x^2 + 4 = 0'),
      // Number Theory & Combinatorics
      ('Number & Comb', 'nCr', 'comb(10, 3)'),
      ('Number & Comb', 'nPr', 'perm(10, 3)'),
      ('Number & Comb', 'Prime Factor', 'factor(360)'),
      ('Number & Comb', 'GCD', 'gcd(84, 36)'),
    ];

    final filteredPresets = _activeCategory == 'All'
        ? presets
        : presets.where((p) => p.$1 == _activeCategory).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        SizedBox(
          height: 32,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (_, idx) {
              final cat = categories[idx];
              final selected = _activeCategory == cat;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _activeCategory = cat);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? ac.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selected ? ac.primary : ac.bdr,
                    ),
                  ),
                  child: Text(
                    cat,
                    style: GoogleFonts.inter(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : ac.txt2,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: filteredPresets.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, idx) {
              final p = filteredPresets[idx];
              final selected =
                  _activePreset == p.$2 && _ctrl.text.trim() == p.$3;
              return Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    _activePreset = p.$2;
                    _ctrl.text = p.$3;
                    _run();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    padding: const EdgeInsets.symmetric(horizontal: 13),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? ac.primaryBg : ac.surf,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: selected ? ac.primary : ac.bdr,
                        width: selected ? 1.3 : 1,
                      ),
                    ),
                    child: Text(
                      p.$2,
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? ac.primary : ac.txt,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        if (_ctrl.text.trim().isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: ac.surf,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ac.bdr),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: MathPretty.buildRichMath(
                _ctrl.text,
                style: GoogleFonts.lora(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  color: ac.txt,
                ),
              ),
            ),
          ),
        TextField(
          controller: _ctrl,
          style: GoogleFonts.inter(fontSize: 14, color: ac.txt),
          decoration: InputDecoration(
            labelText: 'Expression or equation',
            hintText: 'diff(x^3 * sin(x), x), integrate(...), x^2 - 5x + 6 = 0',
            filled: true,
            fillColor: ac.surf,
            suffixIcon: IconButton(
              tooltip: 'Clear',
              icon: Icon(Icons.close_rounded, size: 18, color: ac.muted),
              onPressed: () {
                _ctrl.clear();
                setState(() => _res = null);
              },
            ),
          ),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _run(),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _run,
            child: const Text('Solve Step-by-Step'),
          ),
        ),
        if (_res != null) ...[
          const SizedBox(height: 16),
          _ChalkboardSolutionCard(result: _res!),
        ],
      ],
    );
  }
}

/// Exercise-book / chalkboard step-by-step solution layout:
///   Given -> Unknown -> Step 1, Step 2, ... (plain chalk lines, NO boxes on
///   individual steps or rules) -> Boxed Final Answer ONLY.
class _ChalkboardSolutionCard extends StatelessWidget {
  final MathEvalResult result;
  const _ChalkboardSolutionCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    final mathStyle = GoogleFonts.lora(
      fontSize: 17,
      height: 1.6,
      fontWeight: FontWeight.w500,
      color: ac.txt,
    );
    final finalAnswerText = result.answerLabel != null
        ? '${result.answerLabel} = ${result.exactResult}'
        : result.exactResult;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        color: ac.surf,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ac.bdr),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  result.method,
                  style: GoogleFonts.sora(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: ac.primary,
                  ),
                ),
              ),
              if (!result.hasError)
                TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: finalAnswerText));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Answer copied'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  icon: Icon(Icons.copy_rounded, size: 14, color: ac.muted),
                  label: Text(
                    'Copy',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: ac.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          Divider(height: 18, color: ac.bdr2),
          if (result.hasError) ...[
            SelectableText(
              result.error ?? 'Error',
              style: GoogleFonts.inter(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: ac.red,
              ),
            ),
          ] else ...[
            // ── 1. GIVEN ──────────────────────────────────────────────────
            if (result.givenLines.isNotEmpty) ...[
              Text(
                'Given',
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: ac.txt2,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final g in result.givenLines)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: MathPretty.buildRichMath(
                            g,
                            style: mathStyle.copyWith(fontSize: 16),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],

            // ── 2. UNKNOWN / REQUIRED ─────────────────────────────────────
            if (result.unknownLine != null &&
                result.unknownLine!.isNotEmpty) ...[
              Text(
                'Unknown',
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: ac.txt2,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: MathPretty.buildRichMath(
                    result.unknownLine!,
                    style: mathStyle.copyWith(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],

            // ── 3. NUMBERED CHALKBOARD STEPS (NO BOXES ON INDIVIDUAL STEPS)
            if (result.workSteps.isNotEmpty) ...[
              for (var idx = 0; idx < result.workSteps.length; idx++) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'Step ${idx + 1}: ',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: ac.primary,
                              ),
                            ),
                            TextSpan(
                              text: result.workSteps[idx].title,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: ac.txt2,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.only(left: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final line in result.workSteps[idx].lines)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: MathPretty.buildRichMath(
                                    line,
                                    style: mathStyle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ] else if (result.steps.isNotEmpty) ...[
              for (var idx = 0; idx < result.steps.length; idx++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8, left: 10),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: MathPretty.buildRichMath(
                      result.steps[idx],
                      style: mathStyle.copyWith(fontSize: 16),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
            ],

            // ── 4. FINAL ANSWER (ONLY ELEMENT BOXED) ──────────────────────
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: ac.surf2,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: ac.primary,
                  width: 1.6,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Final Answer',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      letterSpacing: 0.6,
                      color: ac.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: MathPretty.buildRichMath(
                      finalAnswerText,
                      style: GoogleFonts.lora(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: ac.txt,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Matrix & Statistics Tab ──────────────────────────────────────────────────

class _MatrixStatsTab extends StatefulWidget {
  const _MatrixStatsTab();

  @override
  State<_MatrixStatsTab> createState() => _MatrixStatsTabState();
}

class _MatrixStatsTabState extends State<_MatrixStatsTab> {
  final _matCtrl = TextEditingController(text: '2 1; 1 3');
  final _statsCtrl = TextEditingController(text: '12, 15, 18, 20, 20, 25');
  String _selectedOp = 'det';
  List<List<double>>? _inputMatrix;
  List<List<double>>? _resultMatrix;
  String? _scalarLabel;
  String? _scalarValue;
  List<String> _matrixSteps = const [];
  String? _matError;
  StatsSummary? _stats;
  String? _statsError;

  @override
  void initState() {
    super.initState();
    _runMatrix('det');
    _runStats();
  }

  @override
  void dispose() {
    _matCtrl.dispose();
    _statsCtrl.dispose();
    super.dispose();
  }

  String _fmtNum(double v) {
    if (v.abs() < 1e-10) return '0';
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    return v.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  void _runMatrix(String op) {
    setState(() {
      _selectedOp = op;
      _matError = null;
      _resultMatrix = null;
      _scalarLabel = null;
      _scalarValue = null;
      _matrixSteps = const [];
      try {
        final m = LinearAlgebraEngine.parseMatrix(_matCtrl.text);
        _inputMatrix = m;
        switch (op) {
          case 'det':
            final d = LinearAlgebraEngine.determinant(m);
            _scalarLabel = 'det(A)';
            _scalarValue = _fmtNum(d);
            if (m.length == 2 && m[0].length == 2) {
              final a = _fmtNum(m[0][0]);
              final b = _fmtNum(m[0][1]);
              final c = _fmtNum(m[1][0]);
              final e = _fmtNum(m[1][1]);
              _matrixSteps = [
                'det(A) = ad - bc',
                'det(A) = ($a)($e) - ($b)($c)',
                'det(A) = ${_fmtNum(m[0][0] * m[1][1])} - ${_fmtNum(m[0][1] * m[1][0])} = ${_fmtNum(d)}',
              ];
            } else {
              _matrixSteps = [
                'Apply Gaussian elimination to upper-triangular form and multiply diagonal pivots.',
                'det(A) = ${_fmtNum(d)}',
              ];
            }
            break;
          case 'inv':
            _resultMatrix = LinearAlgebraEngine.inverse(m);
            _scalarLabel = 'A^(-1)';
            _matrixSteps = [
              'Augment [A | I] and reduce to [I | A^(-1)] by Gauss-Jordan elimination.',
            ];
            break;
          case 'rref':
            _resultMatrix = LinearAlgebraEngine.rref(m);
            _scalarLabel = 'RREF(A)';
            _matrixSteps = [
              'Apply elementary row operations to obtain Reduced Row Echelon Form.',
            ];
            break;
          case 'rank':
            final rk = LinearAlgebraEngine.rank(m);
            _scalarLabel = 'rank(A)';
            _scalarValue = '$rk';
            _matrixSteps = [
              'Reduce A to row echelon form and count non-zero pivot rows.',
              'rank(A) = $rk',
            ];
            break;
          case 'eigen':
            final ev = LinearAlgebraEngine.eigenvalues2x2(m);
            _scalarLabel = 'λ';
            _scalarValue = ev.join(', ');
            final tr = m[0][0] + m[1][1];
            final dt = m[0][0] * m[1][1] - m[0][1] * m[1][0];
            _matrixSteps = [
              'Solve characteristic equation det(A - λI) = 0',
              'λ^2 - (${_fmtNum(tr)})λ + (${_fmtNum(dt)}) = 0',
              'λ = ${ev.join(', ')}',
            ];
            break;
          default:
            _resultMatrix = LinearAlgebraEngine.transpose(m);
            _scalarLabel = 'A^T';
            _matrixSteps = [
              'Interchange rows and columns of matrix A.',
            ];
        }
      } catch (e) {
        _matError = e.toString().replaceFirst('FormatException: ', '');
      }
    });
  }

  void _runStats() {
    setState(() {
      _statsError = null;
      try {
        final data = StatisticsEngine.parseSeries(_statsCtrl.text);
        _stats = StatisticsEngine.summarize(data);
      } catch (e) {
        _stats = null;
        _statsError = e.toString().replaceFirst('FormatException: ', '');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    const ops = <(String, String)>[
      ('det', 'det(A)'),
      ('inv', 'Inverse A⁻¹'),
      ('rref', 'RREF'),
      ('rank', 'Rank'),
      ('transpose', 'Transpose Aᵀ'),
      ('eigen', 'Eigenvalues λ'),
    ];
    final mathStyle = GoogleFonts.lora(
      fontSize: 16,
      height: 1.55,
      color: ac.txt,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Text('Linear Algebra & Matrices',
            style: GoogleFonts.sora(
                fontSize: 16, fontWeight: FontWeight.w700, color: ac.txt)),
        const SizedBox(height: 4),
        Text('Separate columns with spaces and rows with semicolons (;).',
            style: AppText.caption.copyWith(color: ac.muted)),
        const SizedBox(height: 10),
        TextField(
          controller: _matCtrl,
          style: GoogleFonts.inter(fontSize: 14, color: ac.txt),
          decoration: InputDecoration(
            labelText: 'Matrix A',
            hintText: 'e.g. 2 1; 1 3',
            filled: true,
            fillColor: ac.surf,
          ),
          onSubmitted: (_) => _runMatrix(_selectedOp),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ops.map((op) {
            final active = _selectedOp == op.$1;
            return Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  HapticFeedback.selectionClick();
                  _runMatrix(op.$1);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: active ? ac.primaryBg : ac.surf,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: active ? ac.primary : ac.bdr,
                      width: active ? 1.3 : 1,
                    ),
                  ),
                  child: Text(
                    op.$2,
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      color: active ? ac.primary : ac.txt,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ac.surf,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ac.bdr),
          ),
          child: _matError != null
              ? Text(_matError!,
                  style: GoogleFonts.inter(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: ac.red))
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_inputMatrix != null) ...[
                      Text('Given',
                          style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: ac.txt2)),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('A = ',
                                style: GoogleFonts.lora(
                                    fontSize: 17,
                                    fontStyle: FontStyle.italic,
                                    color: ac.txt)),
                            _BracketedMatrix(
                                matrix: _inputMatrix!, fmt: _fmtNum),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (_matrixSteps.isNotEmpty) ...[
                      Text('Working',
                          style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: ac.txt2)),
                      const SizedBox(height: 6),
                      for (final st in _matrixSteps)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6, left: 8),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: MathPretty.buildRichMath(st,
                                style: mathStyle),
                          ),
                        ),
                      const SizedBox(height: 10),
                    ],
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: ac.surf2,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: ac.primary, width: 1.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Final Answer',
                              style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: ac.primary)),
                          const SizedBox(height: 8),
                          if (_resultMatrix != null)
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  MathPretty.buildRichMath(
                                    '${_scalarLabel ?? 'B'} = ',
                                    style: GoogleFonts.lora(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: ac.txt,
                                    ),
                                  ),
                                  _BracketedMatrix(
                                      matrix: _resultMatrix!, fmt: _fmtNum),
                                ],
                              ),
                            )
                          else if (_scalarValue != null)
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: MathPretty.buildRichMath(
                                '${_scalarLabel ?? ''} = $_scalarValue',
                                style: GoogleFonts.lora(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                  color: ac.txt,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 24),
        Text('Descriptive Statistics',
            style: GoogleFonts.sora(
                fontSize: 16, fontWeight: FontWeight.w700, color: ac.txt)),
        const SizedBox(height: 4),
        Text('Enter comma-separated values for summary statistics.',
            style: AppText.caption.copyWith(color: ac.muted)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _statsCtrl,
                style: GoogleFonts.inter(fontSize: 14, color: ac.txt),
                decoration: InputDecoration(
                  hintText: '12, 15, 18, 20, 20, 25',
                  filled: true,
                  fillColor: ac.surf,
                ),
                onSubmitted: (_) => _runStats(),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _runStats,
              child: const Text('Analyze'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_statsError != null)
          Text(_statsError!,
              style: GoogleFonts.inter(fontSize: 13, color: ac.red))
        else if (_stats != null)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ac.surf,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ac.bdr),
            ),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _StatTile('Count (n)', '${_stats!.count}'),
                _StatTile('Mean (x̄)', _fmtNum(_stats!.mean)),
                _StatTile('Median', _fmtNum(_stats!.median)),
                _StatTile('Std Dev (s)', _fmtNum(_stats!.sampleStdDev)),
                _StatTile('Variance (s²)', _fmtNum(_stats!.sampleVariance)),
                _StatTile('Q₁', _fmtNum(_stats!.q1)),
                _StatTile('Q₃', _fmtNum(_stats!.q3)),
                _StatTile('IQR', _fmtNum(_stats!.iqr)),
                _StatTile('Minimum', _fmtNum(_stats!.min)),
                _StatTile('Maximum', _fmtNum(_stats!.max)),
              ],
            ),
          ),
      ],
    );
  }
}

class _BracketedMatrix extends StatelessWidget {
  final List<List<double>> matrix;
  final String Function(double) fmt;
  const _BracketedMatrix({required this.matrix, required this.fmt});

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    final rows = matrix.length;
    final cols = rows == 0 ? 0 : matrix[0].length;
    final bracketColor = ac.txt;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: bracketColor, width: 1.8),
          right: BorderSide(color: bracketColor, width: 1.8),
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var r = 0; r < rows; r++)
            Padding(
              padding: EdgeInsets.only(bottom: r == rows - 1 ? 0 : 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var c = 0; c < cols; c++)
                    SizedBox(
                      width: 54,
                      child: Text(
                        fmt(matrix[r][c]),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.lora(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          color: ac.txt,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  const _StatTile(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    return Container(
      width: 146,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: ac.surf2,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ac.bdr2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: GoogleFonts.inter(
                  fontSize: 11, fontWeight: FontWeight.w600, color: ac.muted)),
          const SizedBox(height: 3),
          Text(value,
              style: GoogleFonts.lora(
                  fontSize: 16.5, fontWeight: FontWeight.w700, color: ac.txt)),
        ],
      ),
    );
  }
}

// ── Physics & SI Units Tab ───────────────────────────────────────────────────

class _PhysicsUnitsTab extends StatefulWidget {
  const _PhysicsUnitsTab();

  @override
  State<_PhysicsUnitsTab> createState() => _PhysicsUnitsTabState();
}

class _PhysicsUnitsTabState extends State<_PhysicsUnitsTab> {
  int _catIdx = 0;
  late String _from = PhysicsUnitsEngine.categories[0].toBaseFactor.keys.first;
  late String _to = PhysicsUnitsEngine.categories[0].toBaseFactor.keys.last;
  final _valCtrl = TextEditingController(text: '100');

  @override
  void dispose() {
    _valCtrl.dispose();
    super.dispose();
  }

  String _fmt(double v) {
    if (v.abs() < 1e-12) return '0';
    if ((v - v.roundToDouble()).abs() < 1e-9 && v.abs() < 1e9) {
      return v.round().toString();
    }
    return v.toStringAsPrecision(6).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    final cat = PhysicsUnitsEngine.categories[_catIdx];
    final units = cat.toBaseFactor.keys.toList();
    final input = double.tryParse(_valCtrl.text.trim()) ?? 0;
    final converted = PhysicsUnitsEngine.convert(cat, _from, _to, input);
    final factorFromTo = PhysicsUnitsEngine.convert(cat, _from, _to, 1);
    final isTemp = cat.name.toLowerCase().contains('temp');
    final mathStyle = GoogleFonts.lora(fontSize: 16.5, height: 1.55, color: ac.txt);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Text('Physical Quantities & SI Units',
            style: GoogleFonts.sora(
                fontSize: 16, fontWeight: FontWeight.w700, color: ac.txt)),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          initialValue: _catIdx,
          decoration: InputDecoration(
            labelText: 'Physical Quantity',
            filled: true,
            fillColor: ac.surf,
          ),
          items: List.generate(
            PhysicsUnitsEngine.categories.length,
            (i) => DropdownMenuItem(
              value: i,
              child: Text(PhysicsUnitsEngine.categories[i].name),
            ),
          ),
          onChanged: (v) {
            if (v == null) return;
            final keys =
                PhysicsUnitsEngine.categories[v].toBaseFactor.keys.toList();
            setState(() {
              _catIdx = v;
              _from = keys.first;
              _to = keys.last;
            });
          },
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _valCtrl,
          keyboardType: const TextInputType.numberWithOptions(
              decimal: true, signed: true),
          style: GoogleFonts.inter(fontSize: 15, color: ac.txt),
          decoration: InputDecoration(
            labelText: 'Measured Value',
            filled: true,
            fillColor: ac.surf,
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _from,
                decoration: InputDecoration(
                  labelText: 'From',
                  filled: true,
                  fillColor: ac.surf,
                ),
                items: units
                    .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                    .toList(),
                onChanged: (v) => setState(() => _from = v ?? _from),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: IconButton(
                tooltip: 'Swap units',
                icon: Icon(Icons.swap_horiz_rounded, color: ac.primary),
                onPressed: () => setState(() {
                  final tmp = _from;
                  _from = _to;
                  _to = tmp;
                }),
              ),
            ),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _to,
                decoration: InputDecoration(
                  labelText: 'To',
                  filled: true,
                  fillColor: ac.surf,
                ),
                items: units
                    .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                    .toList(),
                onChanged: (v) => setState(() => _to = v ?? _to),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ac.surf,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ac.bdr),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Given',
                  style: GoogleFonts.inter(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: ac.txt2)),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Quantity: ${cat.name}', style: mathStyle),
                    Text('Value = ${_fmt(input)} $_from', style: mathStyle),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text('Unknown',
                  style: GoogleFonts.inter(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: ac.txt2)),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Text('Convert ${_fmt(input)} $_from to $_to',
                    style: mathStyle),
              ),
              const SizedBox(height: 12),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Step 1: ',
                      style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: ac.primary),
                    ),
                    TextSpan(
                      text: isTemp
                          ? 'Apply the temperature scale relation.'
                          : 'Use the SI conversion factor between $_from and $_to.',
                      style: GoogleFonts.inter(fontSize: 13, color: ac.txt2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isTemp) ...[
                      Text('1 $_from = ${_fmt(factorFromTo)} $_to',
                          style: mathStyle),
                      Text(
                        '${_fmt(input)} $_from = ${_fmt(input)} × ${_fmt(factorFromTo)} $_to',
                        style: mathStyle,
                      ),
                    ] else
                      Text(
                        '${_fmt(input)} $_from → ${_fmt(converted)} $_to',
                        style: mathStyle,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: ac.surf2,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: ac.primary, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Final Answer',
                        style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: ac.primary)),
                    const SizedBox(height: 6),
                    Text(
                      '${_fmt(input)} $_from = ${_fmt(converted)} $_to',
                      style: GoogleFonts.lora(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: ac.txt,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
