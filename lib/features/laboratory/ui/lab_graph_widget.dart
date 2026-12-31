// lib/features/laboratory/ui/lab_graph_widget.dart
// Reusable scientific graphing & linear regression widget built on fl_chart.
// Supports interactive X/Y axis selection (Stage 10), best-fit line plotting,
// slope/intercept/R² readout, and student self-calculation check (Stage 11).

import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../engines/lab_math_analysis.dart';
import '../models/lab_models.dart';

class LabGraphWidget extends StatefulWidget {
  final LabExperimentSpec spec;
  final List<LabTrialRow> trials;

  const LabGraphWidget({
    super.key,
    required this.spec,
    required this.trials,
  });

  @override
  State<LabGraphWidget> createState() => _LabGraphWidgetState();
}

class _LabGraphWidgetState extends State<LabGraphWidget> {
  late String _selectedXKey;
  late String _selectedYKey;
  final TextEditingController _studentCalcCtrl = TextEditingController();
  String? _calcFeedback;
  bool? _calcCorrect;

  @override
  void initState() {
    super.initState();
    _selectedXKey = widget.spec.graphSpec.xKey;
    _selectedYKey = widget.spec.graphSpec.yKey;
  }

  @override
  void dispose() {
    _studentCalcCtrl.dispose();
    super.dispose();
  }

  LabDataColumn _colFor(String key) => widget.spec.columns.firstWhere(
        (c) => c.key == key,
        orElse: () => widget.spec.columns.first,
      );

  bool get _isCanonicalAxes =>
      _selectedXKey == widget.spec.graphSpec.xKey &&
      _selectedYKey == widget.spec.graphSpec.yKey;

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    final graphSpec = widget.spec.graphSpec;

    final effectiveSpec = LabGraphSpec(
      title: graphSpec.title,
      xKey: _selectedXKey,
      yKey: _selectedYKey,
      xLabel: _colFor(_selectedXKey).header,
      yLabel: _colFor(_selectedYKey).header,
      showLinearRegression: graphSpec.showLinearRegression,
      derivedConstantName: _isCanonicalAxes ? graphSpec.derivedConstantName : null,
      derivedConstantUnit: _isCanonicalAxes ? graphSpec.derivedConstantUnit : null,
      theoreticalConstant: _isCanonicalAxes ? graphSpec.theoreticalConstant : null,
      slopeFormulaId: _isCanonicalAxes ? graphSpec.slopeFormulaId : null,
    );

    final points = <FlSpot>[];
    for (final row in widget.trials) {
      final x = row.values[_selectedXKey];
      final y = row.values[_selectedYKey];
      if (x != null && y != null && x.isFinite && y.isFinite) {
        points.add(FlSpot(x, y));
      }
    }
    points.sort((a, b) => a.x.compareTo(b.x));

    final reg = effectiveSpec.showLinearRegression
        ? LabMathAnalysis.linearRegression(
            trials: widget.trials,
            graphSpec: effectiveSpec,
          )
        : null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ac.surf,
        borderRadius: BorderRadius.circular(Rad.md),
        border: Border.all(color: ac.bdr),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.show_chart_rounded, color: ac.primary, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _isCanonicalAxes
                      ? graphSpec.title
                      : '${_colFor(_selectedYKey).label} against ${_colFor(_selectedXKey).label}',
                  style: GoogleFonts.sora(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: ac.txt,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Interactive Axis Selector (Stage 10)
          Row(
            children: [
              Expanded(
                child: _axisDropdown(
                  ac,
                  label: 'X-Axis',
                  value: _selectedXKey,
                  onChanged: (v) => setState(() => _selectedXKey = v),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _axisDropdown(
                  ac,
                  label: 'Y-Axis',
                  value: _selectedYKey,
                  onChanged: (v) => setState(() => _selectedYKey = v),
                ),
              ),
            ],
          ),
          if (!_isCanonicalAxes && widget.spec.discipline == LabDiscipline.physics) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: ac.orgBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Axis Hint: To linearise this law cleanly, try plotting ${graphSpec.yLabel} (Y) against ${graphSpec.xLabel} (X).',
                style: GoogleFonts.inter(fontSize: 11.5, color: ac.org, fontWeight: FontWeight.w600),
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (points.length < 2)
            Container(
              height: 180,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: ac.surf2,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ac.bdr2),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Record at least 2 trials on the Workbench (or enter them in the Digital Lab Notebook) to plot your graph and line of best fit.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(fontSize: 12.5, color: ac.txt2, height: 1.4),
                ),
              ),
            )
          else
            SizedBox(
              height: 220,
              child: _buildChart(ac, points, reg, effectiveSpec),
            ),
          if (reg != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ac.surf2,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ac.bdr),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Graphical & Linear Regression Analysis',
                    style: GoogleFonts.sora(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: ac.txt,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      _statChip(ac, 'Slope (m)', reg.slope.toStringAsFixed(4)),
                      _statChip(ac, 'Intercept (c)', reg.intercept.toStringAsFixed(4)),
                      _statChip(ac, 'R² Fit', reg.rSquared.toStringAsFixed(4)),
                      if (reg.derivedConstant != null &&
                          effectiveSpec.derivedConstantName != null)
                        _statChip(
                          ac,
                          effectiveSpec.derivedConstantName!,
                          '${reg.derivedConstant!.toStringAsFixed(3)} ${effectiveSpec.derivedConstantUnit ?? ''}'.trim(),
                          highlight: true,
                        ),
                      if (reg.percentError != null)
                        _statChip(
                          ac,
                          '% Error',
                          '${reg.percentError!.toStringAsFixed(2)}%',
                        ),
                    ],
                  ),
                  if (reg.derivedConstant != null &&
                      effectiveSpec.derivedConstantName != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Check Your Own Calculation (${effectiveSpec.derivedConstantName}):',
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: ac.txt2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _studentCalcCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true, signed: true),
                            style: GoogleFonts.inter(fontSize: 13, color: ac.txt),
                            decoration: InputDecoration(
                              isDense: true,
                              hintText:
                                  'Enter calculated ${effectiveSpec.derivedConstantName} (${effectiveSpec.derivedConstantUnit ?? ''})',
                              hintStyle: GoogleFonts.inter(fontSize: 12, color: ac.muted),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 10),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () {
                            final parsed = double.tryParse(
                                _studentCalcCtrl.text.trim().replaceAll(',', '.'));
                            if (parsed == null) {
                              setState(() {
                                _calcCorrect = false;
                                _calcFeedback = 'Enter a valid numeric value.';
                              });
                              return;
                            }
                            final target = reg.derivedConstant!;
                            final tol = math.max(0.15, target.abs() * 0.05);
                            final ok = (parsed - target).abs() <= tol;
                            setState(() {
                              _calcCorrect = ok;
                              _calcFeedback = ok
                                  ? 'Verified! Your calculated value matches the plotted gradient within 5%.'
                                  : 'Not quite — check your slope Δy/Δx and formula conversion (expected ≈ ${target.toStringAsFixed(2)} ${effectiveSpec.derivedConstantUnit ?? ''}).';
                            });
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: ac.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            minimumSize: const Size(0, 40),
                          ),
                          child: const Text('Check'),
                        ),
                      ],
                    ),
                    if (_calcFeedback != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _calcFeedback!,
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: _calcCorrect == true ? ac.grn : ac.red,
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _axisDropdown(
    AppColors ac, {
    required String label,
    required String value,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.inter(
                fontSize: 10.5, fontWeight: FontWeight.w700, color: ac.muted)),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          initialValue: value,
          isDense: true,
          dropdownColor: ac.surf,
          style: GoogleFonts.inter(fontSize: 12, color: ac.txt),
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          ),
          items: widget.spec.columns
              .map((c) => DropdownMenuItem(value: c.key, child: Text(c.header)))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ],
    );
  }

  Widget _buildChart(
    AppColors ac,
    List<FlSpot> points,
    LabRegressionResult? reg,
    LabGraphSpec effectiveSpec,
  ) {
    final minX = points.map((p) => p.x).reduce(math.min);
    final maxX = points.map((p) => p.x).reduce(math.max);
    final minY = points.map((p) => p.y).reduce(math.min);
    final maxY = points.map((p) => p.y).reduce(math.max);
    final spanX = math.max(0.05, maxX - minX);
    final spanY = math.max(0.05, maxY - minY);

    final bars = <LineChartBarData>[
      // Experimental scatter / curve series
      LineChartBarData(
        spots: points,
        isCurved: !effectiveSpec.showLinearRegression,
        color: ac.primary,
        barWidth: effectiveSpec.showLinearRegression ? 0 : 2.5,
        dotData: FlDotData(
          show: true,
          getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
            radius: 4.5,
            color: ac.primary,
            strokeWidth: 1.5,
            strokeColor: ac.surf,
          ),
        ),
      ),
    ];

    // Add OLS Line of Best Fit
    if (reg != null) {
      final x0 = minX;
      final x1 = maxX;
      bars.add(LineChartBarData(
        spots: [
          FlSpot(x0, reg.slope * x0 + reg.intercept),
          FlSpot(x1, reg.slope * x1 + reg.intercept),
        ],
        isCurved: false,
        color: ac.org,
        barWidth: 2.2,
        dashArray: [6, 4],
        dotData: const FlDotData(show: false),
      ));
    }

    return LineChart(
      LineChartData(
        minX: minX - spanX * 0.08,
        maxX: maxX + spanX * 0.08,
        minY: minY - spanY * 0.12,
        maxY: maxY + spanY * 0.12,
        gridData: FlGridData(
          show: true,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: ac.bdr, strokeWidth: 0.8),
          getDrawingVerticalLine: (_) =>
              FlLine(color: ac.bdr, strokeWidth: 0.8),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: ac.bdr),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            axisNameWidget: Text(
              effectiveSpec.xLabel,
              style: GoogleFonts.inter(
                  fontSize: 10.5, fontWeight: FontWeight.w700, color: ac.txt2),
            ),
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              getTitlesWidget: (v, _) => Text(
                v.toStringAsFixed(spanX < 1 ? 2 : 1),
                style: GoogleFonts.inter(fontSize: 9.5, color: ac.muted),
              ),
            ),
          ),
          leftTitles: AxisTitles(
            axisNameWidget: Text(
              effectiveSpec.yLabel,
              style: GoogleFonts.inter(
                  fontSize: 10.5, fontWeight: FontWeight.w700, color: ac.txt2),
            ),
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 42,
              getTitlesWidget: (v, _) => Text(
                v.toStringAsFixed(spanY < 1 ? 2 : 1),
                style: GoogleFonts.inter(fontSize: 9.5, color: ac.muted),
              ),
            ),
          ),
        ),
        lineBarsData: bars,
      ),
    );
  }

  Widget _statChip(AppColors ac, String label, String value, {bool highlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: highlight ? ac.primaryBg : ac.surf,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: highlight ? ac.primary.withValues(alpha: 0.4) : ac.bdr),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: GoogleFonts.inter(fontSize: 10, color: ac.muted)),
          Text(
            value,
            style: GoogleFonts.sora(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: highlight ? ac.primary : ac.txt,
            ),
          ),
        ],
      ),
    );
  }
}
