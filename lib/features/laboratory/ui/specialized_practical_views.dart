// lib/features/laboratory/ui/specialized_practical_views.dart
// Genuinely implemented interactive practical benches for:
//   1. Chemistry: Filtration & Simple Distillation (chem_filtration_distillation)
//   2. Biology:   Dicot Leaf Transverse Section & Stomata (bio_leaf_dissection)
//   3. Biology:   Simple Respirometer & Aerobic Respiration (bio_respiration)

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';

// =============================================================================
// 1. CHEMISTRY: FILTRATION & SIMPLE DISTILLATION BENCH
// =============================================================================

class DistillationFiltrationPracticalView extends StatefulWidget {
  final void Function(Map<String, double> values, String note) onRecordTrial;

  const DistillationFiltrationPracticalView({
    super.key,
    required this.onRecordTrial,
  });

  @override
  State<DistillationFiltrationPracticalView> createState() =>
      _DistillationFiltrationPracticalViewState();
}

class _DistillationFiltrationPracticalViewState
    extends State<DistillationFiltrationPracticalView> {
  int _mixtureIdx = 0; // 0: Sand + CuSO4(aq), 1: Salt Water, 2: Ethanol + Water
  bool _distillationMode = true;
  double _heatWatts = 60.0; // 0 – 100
  double _timeMin = 0.0;
  double _tempC = 24.0;
  double _distillateMl = 0.0;
  bool _running = false;
  Timer? _timer;

  static const _mixtures = [
    ('Sand + CuSO₄(aq)', 100.0, 'Insoluble sand retained as residue; blue CuSO₄(aq) filtrate passes through.'),
    ('Aqueous NaCl (Brine)', 100.5, 'Water boils at 100.5 °C, condenses cleanly as pure distillate; NaCl crystals remain.'),
    ('Ethanol + Water', 78.4, 'Ethanol distils first near 78.4 °C plateau before water rises toward 100 °C.'),
  ];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  double get _boilingPoint => _mixtures[_mixtureIdx].$2;

  void _toggleRun() {
    HapticFeedback.lightImpact();
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted) return;
      setState(() {
        _timeMin += 0.25;
        final bp = _boilingPoint;
        if (_distillationMode) {
          if (_tempC < bp) {
            final rise = (_heatWatts / 100.0) * 3.8;
            _tempC = math.min(bp, _tempC + rise);
          } else {
            // Boiling plateau while volatile fraction distils
            final rate = (_heatWatts / 100.0) * 1.4;
            _distillateMl = math.min(60.0, _distillateMl + rate);
            if (_mixtureIdx == 2 && _distillateMl > 28.0) {
              _tempC = math.min(100.0, _tempC + 0.9);
            }
          }
        } else {
          // Gravity filtration: filtrate volume increases steadily at room temp
          _distillateMl = math.min(50.0, _distillateMl + 2.2);
        }
      });
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _timeMin = 0;
      _tempC = 24.0;
      _distillateMl = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    final accent = ac.org;
    final mix = _mixtures[_mixtureIdx];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        // Apparatus Diagram
        Container(
          height: 205,
          decoration: BoxDecoration(
            color: ac.surf,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ac.bdr),
          ),
          child: CustomPaint(
            painter: _DistillationPainter(
              distillationMode: _distillationMode,
              tempC: _tempC,
              boilingPoint: _boilingPoint,
              distillateMl: _distillateMl,
              isBlueSolution: _mixtureIdx == 0,
              isHeating: _running && _distillationMode && _heatWatts > 10,
              ink: ac.txt,
              accent: accent,
              muted: ac.muted,
            ),
            size: Size.infinite,
          ),
        ),
        const SizedBox(height: 12),

        // Telemetry row
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: ac.surf,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: ac.bdr),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _metric(ac, 'Time', '${_timeMin.toStringAsFixed(1)} min'),
              _metric(ac, 'Temp', '${_tempC.toStringAsFixed(1)} °C'),
              _metric(
                ac,
                _distillationMode ? 'Distillate' : 'Filtrate',
                '${_distillateMl.toStringAsFixed(1)} cm³',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Mode selector
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Text('Simple Distillation'),
                selected: _distillationMode,
                onSelected: (_) {
                  _reset();
                  setState(() => _distillationMode = true);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ChoiceChip(
                label: const Text('Gravity Filtration'),
                selected: !_distillationMode,
                onSelected: (_) {
                  _reset();
                  setState(() => _distillationMode = false);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Mixture selector
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: List.generate(_mixtures.length, (i) {
            return ChoiceChip(
              label: Text(_mixtures[i].$1,
                  style: GoogleFonts.inter(fontSize: 12)),
              selected: _mixtureIdx == i,
              onSelected: (_) {
                _reset();
                setState(() => _mixtureIdx = i);
              },
            );
          }),
        ),
        const SizedBox(height: 8),
        Text(
          mix.$3,
          style: GoogleFonts.inter(fontSize: 12, color: ac.txt2, height: 1.4),
        ),

        if (_distillationMode) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Bunsen Burner Power',
                  style: GoogleFonts.inter(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: ac.txt)),
              Text('${_heatWatts.round()}%',
                  style: TextStyle(fontFamily: 'monospace', 
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: accent)),
            ],
          ),
          Slider(
            value: _heatWatts,
            min: 10,
            max: 100,
            activeColor: accent,
            onChanged: (v) => setState(() => _heatWatts = v),
          ),
        ],

        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                ),
                onPressed: _toggleRun,
                icon: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded),
                label: Text(_running ? 'Pause' : (_distillationMode ? 'Heat & Distil' : 'Filter')),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: _reset,
              child: const Text('Reset'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              widget.onRecordTrial(
                {
                  'timeMin': double.parse(_timeMin.toStringAsFixed(2)),
                  'tempC': double.parse(_tempC.toStringAsFixed(1)),
                  'volumeMl': double.parse(_distillateMl.toStringAsFixed(1)),
                },
                '${mix.$1} (${_distillationMode ? "Distillation" : "Filtration"})',
              );
            },
            icon: const Icon(Icons.add_chart_rounded, size: 18),
            label: const Text('Record Reading to Table & Curve'),
          ),
        ),
      ],
    );
  }

  Widget _metric(AppColors ac, String label, String val) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 11, color: ac.muted)),
        const SizedBox(height: 2),
        Text(
          val,
          style: TextStyle(fontFamily: 'monospace', 
              fontSize: 14, fontWeight: FontWeight.w700, color: ac.txt),
        ),
      ],
    );
  }
}

class _DistillationPainter extends CustomPainter {
  final bool distillationMode;
  final double tempC;
  final double boilingPoint;
  final double distillateMl;
  final bool isBlueSolution;
  final bool isHeating;
  final Color ink;
  final Color accent;
  final Color muted;

  const _DistillationPainter({
    required this.distillationMode,
    required this.tempC,
    required this.boilingPoint,
    required this.distillateMl,
    required this.isBlueSolution,
    required this.isHeating,
    required this.ink,
    required this.accent,
    required this.muted,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final solColor = isBlueSolution
        ? const Color(0xFF2563EB).withValues(alpha: 0.30)
        : const Color(0xFF60A5FA).withValues(alpha: 0.25);

    if (distillationMode) {
      // Round-bottom flask
      final flaskCenter = Offset(size.width * 0.26, size.height * 0.56);
      canvas.drawCircle(flaskCenter, 34, Paint()..color = solColor);
      canvas.drawCircle(flaskCenter, 34, stroke);
      canvas.drawLine(Offset(flaskCenter.dx - 8, flaskCenter.dy - 33),
          Offset(flaskCenter.dx - 8, flaskCenter.dy - 72), stroke);
      canvas.drawLine(Offset(flaskCenter.dx + 8, flaskCenter.dy - 33),
          Offset(flaskCenter.dx + 8, flaskCenter.dy - 72), stroke);
      // Thermometer stem
      canvas.drawLine(
        Offset(flaskCenter.dx, flaskCenter.dy - 80),
        Offset(flaskCenter.dx, flaskCenter.dy - 46),
        Paint()..color = accent..strokeWidth = 2.0,
      );
      // Liebig condenser tube
      final startC = Offset(flaskCenter.dx + 8, flaskCenter.dy - 54);
      final endC = Offset(size.width * 0.72, size.height * 0.52);
      canvas.drawLine(startC, endC, stroke..strokeWidth = 2.0);
      canvas.drawLine(
        Offset(startC.dx + 16, startC.dy - 4),
        Offset(endC.dx - 16, endC.dy - 14),
        Paint()..color = const Color(0xFF38BDF8)..strokeWidth = 1.4,
      );
      canvas.drawLine(
        Offset(startC.dx + 10, startC.dy + 12),
        Offset(endC.dx - 22, endC.dy + 2),
        Paint()..color = const Color(0xFF38BDF8)..strokeWidth = 1.4,
      );
      // Receiving beaker
      final rx = size.width * 0.72;
      final ry = size.height * 0.62;
      final fillFrac = (distillateMl / 60.0).clamp(0.0, 1.0);
      if (fillFrac > 0) {
        final fh = 42 * fillFrac;
        canvas.drawRect(
          Rect.fromLTWH(rx - 18, ry + 48 - fh, 36, fh),
          Paint()..color = const Color(0xFF93C5FD).withValues(alpha: 0.45),
        );
      }
      canvas.drawLine(Offset(rx - 20, ry), Offset(rx - 20, ry + 48), stroke);
      canvas.drawLine(Offset(rx - 20, ry + 48), Offset(rx + 20, ry + 48), stroke);
      canvas.drawLine(Offset(rx + 20, ry + 48), Offset(rx + 20, ry), stroke);

      // Flame beneath flask when heating
      if (isHeating) {
        final f = Path()
          ..moveTo(flaskCenter.dx, flaskCenter.dy + 38)
          ..quadraticBezierTo(flaskCenter.dx + 12, flaskCenter.dy + 54,
              flaskCenter.dx, flaskCenter.dy + 68)
          ..quadraticBezierTo(flaskCenter.dx - 12, flaskCenter.dy + 54,
              flaskCenter.dx, flaskCenter.dy + 38);
        canvas.drawPath(f, Paint()..color = accent.withValues(alpha: 0.65));
      }
    } else {
      // Gravity filtration setup
      final cx = size.width * 0.50;
      final cone = Path()
        ..moveTo(cx - 42, 32)
        ..lineTo(cx + 42, 32)
        ..lineTo(cx + 6, 98)
        ..lineTo(cx + 6, 128)
        ..lineTo(cx - 6, 128)
        ..lineTo(cx - 6, 98)
        ..close();
      canvas.drawPath(cone, stroke);
      if (isBlueSolution) {
        // Sand residue trapped inside filter cone
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, 72), width: 36, height: 14),
          Paint()..color = const Color(0xFFB45309).withValues(alpha: 0.55),
        );
      }
      final fillFrac = (distillateMl / 50.0).clamp(0.0, 1.0);
      if (fillFrac > 0) {
        final fh = 48 * fillFrac;
        canvas.drawRect(
          Rect.fromLTWH(cx - 32, 186 - fh, 64, fh),
          Paint()..color = solColor,
        );
      }
      canvas.drawLine(Offset(cx - 34, 132), Offset(cx - 34, 186), stroke);
      canvas.drawLine(Offset(cx - 34, 186), Offset(cx + 34, 186), stroke);
      canvas.drawLine(Offset(cx + 34, 186), Offset(cx + 34, 132), stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _DistillationPainter oldDelegate) => true;
}

// =============================================================================
// 2. BIOLOGY: DICOT LEAF TRANSVERSE SECTION & STOMATAL MICROSCOPY
// =============================================================================

class LeafDissectionPracticalView extends StatefulWidget {
  final void Function(Map<String, double> values, String note) onRecordTrial;

  const LeafDissectionPracticalView({
    super.key,
    required this.onRecordTrial,
  });

  @override
  State<LeafDissectionPracticalView> createState() =>
      _LeafDissectionPracticalViewState();
}

class _LeafDissectionPracticalViewState
    extends State<LeafDissectionPracticalView> {
  int _selectedLayer = 2; // Palisade mesophyll default
  int _magIndex = 1; // 0: 40x, 1: 100x, 2: 400x
  double _lightPct = 70.0;

  static const _layers = [
    ('Waxy Cuticle', 8.0, 'Waterproof lipid layer that minimises water loss by evaporation.'),
    ('Upper Epidermis', 22.0, 'Single transparent protective cell layer allowing light into mesophyll.'),
    ('Palisade Mesophyll', 78.0, 'Tightly packed columnar cells rich in chloroplasts — primary photosynthesis site.'),
    ('Vascular Bundle (Xylem & Phloem)', 55.0, 'Xylem transports water & mineral ions upward; phloem translocates sucrose.'),
    ('Spongy Mesophyll', 64.0, 'Loosely arranged cells with large air spaces facilitating CO₂/O₂ diffusion.'),
    ('Lower Epidermis & Guard Cells', 24.0, 'Contains stomata regulated by guard cells for gas exchange and transpiration.'),
  ];

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    final accent = ac.grn;
    const mags = [40, 100, 400];
    final mag = mags[_magIndex];
    final layer = _layers[_selectedLayer];
    final stomatalApertureUm = (2.0 + (_lightPct / 100.0) * 10.5);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        // Interactive Cross-Section Diagram
        Container(
          height: 205,
          decoration: BoxDecoration(
            color: ac.surf,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ac.bdr),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: CustomPaint(
              painter: _LeafSectionPainter(
                selectedLayer: _selectedLayer,
                stomatalOpenFrac: (_lightPct / 100.0).clamp(0.05, 1.0),
                ink: ac.txt,
                accent: accent,
              ),
              size: Size.infinite,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Selected tissue inspection card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: ac.surf,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: ac.bdr),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      layer.$1,
                      style: GoogleFonts.sora(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: ac.txt),
                    ),
                  ),
                  Text(
                    '~${layer.$2.toStringAsFixed(0)} µm',
                    style: TextStyle(fontFamily: 'monospace', 
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: accent),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                layer.$3,
                style: GoogleFonts.inter(
                    fontSize: 12.5, color: ac.txt2, height: 1.4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        Text(
          'Select Tissue Layer to Inspect',
          style: GoogleFonts.sora(
              fontSize: 12.5, fontWeight: FontWeight.w700, color: ac.txt2),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: List.generate(_layers.length, (i) {
            return ChoiceChip(
              label: Text(_layers[i].$1,
                  style: GoogleFonts.inter(fontSize: 11.5)),
              selected: _selectedLayer == i,
              onSelected: (_) => setState(() => _selectedLayer = i),
            );
          }),
        ),
        const SizedBox(height: 12),

        // Magnification & Light control
        Row(
          children: [
            Text('Magnification:',
                style: GoogleFonts.inter(
                    fontSize: 12.5, fontWeight: FontWeight.w600, color: ac.txt)),
            const SizedBox(width: 8),
            ...List.generate(mags.length, (i) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text('${mags[i]}×'),
                    selected: _magIndex == i,
                    onSelected: (_) => setState(() => _magIndex = i),
                  ),
                )),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Illumination (Stomatal Aperture)',
                style: GoogleFonts.inter(
                    fontSize: 12.5, fontWeight: FontWeight.w600, color: ac.txt)),
            Text('${stomatalApertureUm.toStringAsFixed(1)} µm',
                style: TextStyle(fontFamily: 'monospace', 
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: accent)),
          ],
        ),
        Slider(
          value: _lightPct,
          min: 0,
          max: 100,
          activeColor: accent,
          onChanged: (v) => setState(() => _lightPct = v),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              widget.onRecordTrial(
                {
                  'lightPct': _lightPct.roundToDouble(),
                  'apertureUm': double.parse(stomatalApertureUm.toStringAsFixed(2)),
                  'thicknessUm': layer.$2,
                  'mag': mag.toDouble(),
                },
                '${layer.$1} at ${mag}× (aperture ${stomatalApertureUm.toStringAsFixed(1)} µm)',
              );
            },
            icon: const Icon(Icons.add_chart_rounded, size: 18),
            label: const Text('Record Microscopic Measurement'),
          ),
        ),
      ],
    );
  }
}

class _LeafSectionPainter extends CustomPainter {
  final int selectedLayer;
  final double stomatalOpenFrac;
  final Color ink;
  final Color accent;

  const _LeafSectionPainter({
    required this.selectedLayer,
    required this.stomatalOpenFrac,
    required this.ink,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = ink.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final bands = [
      (0.05, 0.11, const Color(0xFFF59E0B)), // Cuticle
      (0.11, 0.22, const Color(0xFF93C5FD)), // Upper epidermis
      (0.22, 0.50, const Color(0xFF16A34A)), // Palisade
      (0.46, 0.66, const Color(0xFFDC2626)), // Vascular bundle
      (0.50, 0.80, const Color(0xFF4ADE80)), // Spongy
      (0.80, 0.93, const Color(0xFF60A5FA)), // Lower epidermis + stoma
    ];

    // Draw horizontal tissue strata
    for (final i in [0, 1, 2, 4, 5]) {
      final b = bands[i];
      final rect = Rect.fromLTRB(
        18,
        size.height * b.$1,
        size.width - 18,
        size.height * b.$2,
      );
      final isSel = selectedLayer == i;
      canvas.drawRect(
        rect,
        Paint()..color = b.$3.withValues(alpha: isSel ? 0.36 : 0.14),
      );
      canvas.drawRect(
        rect,
        isSel
            ? (Paint()
              ..color = accent
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.0)
            : stroke,
      );
    }

    // Palisade columnar cell dividers
    final pTop = size.height * 0.22;
    final pBot = size.height * 0.50;
    for (double x = 36; x < size.width - 24; x += 22) {
      canvas.drawLine(Offset(x, pTop), Offset(x, pBot), stroke);
    }

    // Spongy mesophyll cells & air spaces
    final sY = size.height * 0.65;
    for (double x = 42; x < size.width - 36; x += 38) {
      if ((x - size.width * 0.50).abs() < 34) continue;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, sY), width: 22, height: 18),
        stroke,
      );
    }

    // Central vascular bundle (xylem + phloem)
    final vCenter = Offset(size.width * 0.50, size.height * 0.58);
    final vSel = selectedLayer == 3;
    canvas.drawCircle(
      vCenter,
      24,
      Paint()..color = const Color(0xFFDC2626).withValues(alpha: vSel ? 0.35 : 0.16),
    );
    canvas.drawCircle(
      vCenter,
      24,
      vSel
          ? (Paint()
            ..color = accent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2)
          : stroke,
    );

    // Lower epidermis stomatal pore gap
    final stomaX = size.width * 0.50;
    final poreHalf = 3.0 + stomatalOpenFrac * 10.0;
    final lTop = size.height * 0.80;
    final lBot = size.height * 0.93;
    canvas.drawRect(
      Rect.fromLTRB(stomaX - poreHalf, lTop - 1, stomaX + poreHalf, lBot + 1),
      Paint()..color = Colors.white.withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(covariant _LeafSectionPainter oldDelegate) => true;
}

// =============================================================================
// 3. BIOLOGY: SIMPLE RESPIROMETER & AEROBIC RESPIRATION
// =============================================================================

class RespirometerPracticalView extends StatefulWidget {
  final void Function(Map<String, double> values, String note) onRecordTrial;

  const RespirometerPracticalView({
    super.key,
    required this.onRecordTrial,
  });

  @override
  State<RespirometerPracticalView> createState() =>
      _RespirometerPracticalViewState();
}

class _RespirometerPracticalViewState extends State<RespirometerPracticalView> {
  double _tempC = 25.0;
  bool _sodaLimePresent = true;
  bool _running = false;
  double _elapsedMin = 0.0;
  double _dropletMm = 0.0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  double get _o2RateMm3PerMin {
    if (!_sodaLimePresent) return 0.2; // Without CO2 absorber, RQ≈1 cancels volume change
    if (_tempC <= 38.0) {
      return 12.0 * math.pow(2.0, (_tempC - 20.0) / 10.0);
    }
    final peak = 12.0 * math.pow(2.0, 1.8);
    return math.max(1.2, peak * math.exp(-0.24 * (_tempC - 38.0)));
  }

  void _toggleRun() {
    HapticFeedback.lightImpact();
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted) return;
      setState(() {
        _elapsedMin += 0.25;
        // Capillary cross-section πr² with r = 0.5 mm -> 0.785 mm²
        final mmPerMin = _o2RateMm3PerMin / 0.7854;
        _dropletMm = math.min(90.0, _dropletMm + mmPerMin * 0.08);
      });
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _elapsedMin = 0;
      _dropletMm = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    final accent = ac.grn;
    final rate = _o2RateMm3PerMin;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        // Manometer capillary scale visualization
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ac.surf,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ac.bdr),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Capillary Manometer Scale (0 – 90 mm)',
                style: GoogleFonts.sora(
                    fontSize: 12.5, fontWeight: FontWeight.w700, color: ac.txt),
              ),
              const SizedBox(height: 14),
              LayoutBuilder(builder: (_, box) {
                final frac = (_dropletMm / 90.0).clamp(0.0, 1.0);
                final pos = (1.0 - frac) * (box.maxWidth - 18);
                return Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    Container(
                      height: 16,
                      decoration: BoxDecoration(
                        color: ac.surf2,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: ac.bdr),
                      ),
                    ),
                    Positioned(
                      left: pos,
                      child: Container(
                        width: 18,
                        height: 14,
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Toward germinating seeds',
                      style: GoogleFonts.inter(fontSize: 11, color: ac.muted)),
                  Text('Start (0 mm)',
                      style: GoogleFonts.inter(fontSize: 11, color: ac.muted)),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _stat(ac, 'Temp', '${_tempC.round()} °C'),
                  _stat(ac, 'Shift', '${_dropletMm.toStringAsFixed(1)} mm'),
                  _stat(ac, 'O₂ Rate', '${rate.toStringAsFixed(1)} mm³/min'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Water Bath Temperature',
                style: GoogleFonts.inter(
                    fontSize: 13, fontWeight: FontWeight.w600, color: ac.txt)),
            Text('${_tempC.round()} °C',
                style: TextStyle(fontFamily: 'monospace', 
                    fontSize: 13, fontWeight: FontWeight.w700, color: accent)),
          ],
        ),
        Slider(
          value: _tempC,
          min: 10,
          max: 45,
          divisions: 35,
          activeColor: accent,
          onChanged: (v) {
            _reset();
            setState(() => _tempC = v);
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Soda Lime (CO₂ Absorber) Present',
              style: GoogleFonts.inter(
                  fontSize: 13, fontWeight: FontWeight.w600, color: ac.txt)),
          subtitle: Text(
            'Absorbs exhaled CO₂ so pressure drop directly measures O₂ consumption.',
            style: GoogleFonts.inter(fontSize: 11.5, color: ac.muted),
          ),
          value: _sodaLimePresent,
          activeColor: accent,
          onChanged: (v) {
            _reset();
            setState(() => _sodaLimePresent = v);
          },
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                ),
                onPressed: _toggleRun,
                icon: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded),
                label: Text(_running ? 'Pause Timer' : 'Measure Uptake'),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(onPressed: _reset, child: const Text('Reset')),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              widget.onRecordTrial(
                {
                  'tempC': _tempC.roundToDouble(),
                  'shiftMm': double.parse(_dropletMm.toStringAsFixed(2)),
                  'rate': double.parse(rate.toStringAsFixed(2)),
                },
                'T=${_tempC.round()}°C, soda lime=${_sodaLimePresent ? "yes" : "no"}',
              );
            },
            icon: const Icon(Icons.add_chart_rounded, size: 18),
            label: const Text('Record Trial to Data & Graph'),
          ),
        ),
      ],
    );
  }

  Widget _stat(AppColors ac, String label, String val) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 11, color: ac.muted)),
        const SizedBox(height: 2),
        Text(
          val,
          style: TextStyle(fontFamily: 'monospace', 
              fontSize: 13.5, fontWeight: FontWeight.w700, color: ac.txt),
        ),
      ],
    );
  }
}
