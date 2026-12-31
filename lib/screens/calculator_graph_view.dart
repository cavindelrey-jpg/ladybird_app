// lib/screens/calculator_graph_view.dart
// 100% offline scientific graphing engine: Cartesian & Polar curves,
// numeric axis ticks, derivative overlay, definite-integral shading,
// interactive trace crosshair, pan/zoom, and coordinate value table.

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../math/math_engine.dart';
import '../theme/app_theme.dart';
import '../theme/app_colors.dart';

class CalculatorGraphView extends StatefulWidget {
  const CalculatorGraphView({super.key});

  @override
  State<CalculatorGraphView> createState() => _CalculatorGraphViewState();
}

class _CalculatorGraphViewState extends State<CalculatorGraphView> {
  final _fn1Ctrl = TextEditingController(text: 'x^2 - 4');
  final _fn2Ctrl = TextEditingController(text: 'sin(x)*3');
  bool _polarMode = false;
  bool _showDerivative = false;
  bool _shadeIntegral = false;
  bool _traceMode = false;
  double? _traceX;
  double _centerX = 0;
  double _centerY = 0;
  double _scale = 38.0; // pixels per unit

  @override
  void dispose() {
    _fn1Ctrl.dispose();
    _fn2Ctrl.dispose();
    super.dispose();
  }

  double? _evalFn(String expr, double x) {
    if (expr.trim().isEmpty) return null;
    try {
      final ast = MathParser(expr).parse();
      final val =
          ast.eval({_polarMode ? 't' : 'x': Complex(x)}, degrees: false).re;
      return (val.isNaN || val.isInfinite) ? null : val;
    } catch (_) {
      return null;
    }
  }

  Widget _controlPill(
    AppColors ac, {
    required String label,
    IconData? icon,
    bool active = false,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: active ? ac.primaryBg : ac.surf,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active ? ac.primary : ac.bdr,
              width: active ? 1.3 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: active ? ac.primary : ac.txt2),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? ac.primary : ac.txt,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    final traceY = (!_polarMode && _traceX != null)
        ? _evalFn(_fn1Ctrl.text, _traceX!)
        : null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _fn1Ctrl,
                      style: GoogleFonts.lora(fontSize: 14.5, color: ac.txt),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: ac.surf,
                        prefixText: _polarMode ? 'r₁(t) = ' : 'f(x) = ',
                        prefixStyle: GoogleFonts.lora(
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                          color: ac.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _fn2Ctrl,
                      style: GoogleFonts.lora(fontSize: 14.5, color: ac.txt),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: ac.surf,
                        prefixText: _polarMode ? 'r₂(t) = ' : 'g(x) = ',
                        prefixStyle: GoogleFonts.lora(
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                          color: ac.org,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _controlPill(
                      ac,
                      label: _polarMode ? 'Polar r(t)' : 'Cartesian',
                      active: _polarMode,
                      onTap: () => setState(() {
                        _polarMode = !_polarMode;
                        _traceX = null;
                      }),
                    ),
                    const SizedBox(width: 6),
                    if (!_polarMode) ...[
                      _controlPill(
                        ac,
                        label: 'Trace',
                        icon: Icons.my_location_rounded,
                        active: _traceMode,
                        onTap: () => setState(() {
                          _traceMode = !_traceMode;
                          if (!_traceMode) _traceX = null;
                        }),
                      ),
                      const SizedBox(width: 6),
                      _controlPill(
                        ac,
                        label: "f'(x)",
                        active: _showDerivative,
                        onTap: () =>
                            setState(() => _showDerivative = !_showDerivative),
                      ),
                      const SizedBox(width: 6),
                      _controlPill(
                        ac,
                        label: '∫[-2, 2]',
                        active: _shadeIntegral,
                        onTap: () =>
                            setState(() => _shadeIntegral = !_shadeIntegral),
                      ),
                      const SizedBox(width: 6),
                    ],
                    _controlPill(
                      ac,
                      label: 'In',
                      icon: Icons.zoom_in_rounded,
                      onTap: () => setState(
                          () => _scale = (_scale * 1.35).clamp(12, 240)),
                    ),
                    const SizedBox(width: 6),
                    _controlPill(
                      ac,
                      label: 'Out',
                      icon: Icons.zoom_out_rounded,
                      onTap: () => setState(
                          () => _scale = (_scale / 1.35).clamp(12, 240)),
                    ),
                    const SizedBox(width: 6),
                    _controlPill(
                      ac,
                      label: 'Reset',
                      icon: Icons.center_focus_strong_rounded,
                      onTap: () => setState(() {
                        _centerX = 0;
                        _centerY = 0;
                        _scale = 38.0;
                        _traceX = null;
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            decoration: BoxDecoration(
              color: ac.surf,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ac.bdr),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  void updateTrace(Offset localPos) {
                    final ox = constraints.maxWidth / 2 - _centerX * _scale;
                    final x = (localPos.dx - ox) / _scale;
                    setState(() => _traceX = x);
                  }

                  return Stack(
                    children: [
                      GestureDetector(
                        onTapDown: _traceMode && !_polarMode
                            ? (d) => updateTrace(d.localPosition)
                            : null,
                        onPanUpdate: (d) {
                          if (_traceMode && !_polarMode) {
                            updateTrace(d.localPosition);
                          } else {
                            setState(() {
                              _centerX -= d.delta.dx / _scale;
                              _centerY += d.delta.dy / _scale;
                            });
                          }
                        },
                        child: CustomPaint(
                          size: Size.infinite,
                          painter: _GraphPainter(
                            fn1: _fn1Ctrl.text,
                            fn2: _fn2Ctrl.text,
                            polarMode: _polarMode,
                            showDerivative: _showDerivative,
                            shadeIntegral: _shadeIntegral,
                            traceX: _traceX,
                            centerX: _centerX,
                            centerY: _centerY,
                            scale: _scale,
                            evalFn: _evalFn,
                            ac: ac,
                          ),
                        ),
                      ),
                      if (_traceX != null && traceY != null)
                        Positioned(
                          left: 10,
                          top: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: ac.surf.withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: ac.primary),
                            ),
                            child: Text(
                              'x = ${_traceX!.toStringAsFixed(2)},  f(x) = ${traceY.toStringAsFixed(2)}',
                              style: GoogleFonts.lora(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: ac.txt,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        SizedBox(
          height: 58,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: 11,
            itemBuilder: (_, idx) {
              final x = idx - 5.0;
              final y = _evalFn(_fn1Ctrl.text, x);
              return Container(
                margin: const EdgeInsets.only(right: 8, bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: ac.surf,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: ac.bdr),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'x = ${x.toInt()}',
                      style: GoogleFonts.lora(
                        fontSize: 10.5,
                        fontStyle: FontStyle.italic,
                        color: ac.muted,
                      ),
                    ),
                    Text(
                      y == null ? '—' : y.toStringAsFixed(2),
                      style: GoogleFonts.lora(
                        color: ac.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _GraphPainter extends CustomPainter {
  final String fn1;
  final String fn2;
  final bool polarMode;
  final bool showDerivative;
  final bool shadeIntegral;
  final double? traceX;
  final double centerX;
  final double centerY;
  final double scale;
  final double? Function(String, double) evalFn;
  final AppColors ac;

  _GraphPainter({
    required this.fn1,
    required this.fn2,
    required this.polarMode,
    required this.showDerivative,
    required this.shadeIntegral,
    required this.traceX,
    required this.centerX,
    required this.centerY,
    required this.scale,
    required this.evalFn,
    required this.ac,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final ox = w / 2 - centerX * scale;
    final oy = h / 2 + centerY * scale;

    final gridPaint = Paint()
      ..color = ac.bdr2
      ..strokeWidth = 1;
    final axisPaint = Paint()
      ..color = ac.muted
      ..strokeWidth = 1.4;

    final tickStep = scale < 22 ? 2 : 1;
    final tickStyle = TextStyle(
      fontSize: 10,
      color: ac.muted,
      fontWeight: FontWeight.w500,
    );

    final minX = ((0 - ox) / scale).floor() - 1;
    final maxX = ((w - ox) / scale).ceil() + 1;
    for (var gx = minX; gx <= maxX; gx++) {
      final px = ox + gx * scale;
      canvas.drawLine(Offset(px, 0), Offset(px, h), gridPaint);
      if (gx != 0 && gx % tickStep == 0) {
        final labelY = oy.clamp(12.0, h - 18.0);
        final tp = TextPainter(
          text: TextSpan(text: '$gx', style: tickStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(px - tp.width / 2, labelY + 3));
      }
    }

    final minY = ((oy - h) / scale).floor() - 1;
    final maxY = (oy / scale).ceil() + 1;
    for (var gy = minY; gy <= maxY; gy++) {
      final py = oy - gy * scale;
      canvas.drawLine(Offset(0, py), Offset(w, py), gridPaint);
      if (gy != 0 && gy % tickStep == 0) {
        final labelX = ox.clamp(6.0, w - 26.0);
        final tp = TextPainter(
          text: TextSpan(text: '$gy', style: tickStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(labelX + 4, py - tp.height / 2));
      }
    }

    canvas.drawLine(Offset(0, oy), Offset(w, oy), axisPaint);
    canvas.drawLine(Offset(ox, 0), Offset(ox, h), axisPaint);

    if (polarMode) {
      _drawPolar(canvas, size, ox, oy, fn1, ac.primary);
      _drawPolar(canvas, size, ox, oy, fn2, ac.org);
      return;
    }

    if (shadeIntegral && fn1.trim().isNotEmpty) {
      final shade = Path();
      var started = false;
      for (var x = -2.0; x <= 2.0; x += 0.05) {
        final y = evalFn(fn1, x);
        if (y == null) continue;
        final px = ox + x * scale;
        final py = oy - y * scale;
        if (!started) {
          shade.moveTo(px, oy);
          shade.lineTo(px, py);
          started = true;
        } else {
          shade.lineTo(px, py);
        }
      }
      if (started) {
        shade.lineTo(ox + 2.0 * scale, oy);
        shade.close();
        canvas.drawPath(
            shade, Paint()..color = ac.primary.withValues(alpha: 0.16));
      }
    }

    _drawCartesian(canvas, size, ox, oy, fn1, ac.primary);
    _drawCartesian(canvas, size, ox, oy, fn2, ac.org);

    if (showDerivative && fn1.trim().isNotEmpty) {
      _drawDerivative(canvas, size, ox, oy, fn1, ac.grn);
    }

    if (traceX != null) {
      final ty = evalFn(fn1, traceX!);
      if (ty != null) {
        final px = ox + traceX! * scale;
        final py = oy - ty * scale;
        final crossPaint = Paint()
          ..color = ac.primary.withValues(alpha: 0.45)
          ..strokeWidth = 1.1;
        canvas.drawLine(Offset(px, 0), Offset(px, h), crossPaint);
        canvas.drawLine(Offset(0, py), Offset(w, py), crossPaint);
        canvas.drawCircle(Offset(px, py), 5, Paint()..color = ac.primary);
        canvas.drawCircle(
            Offset(px, py),
            5,
            Paint()
              ..color = Colors.white
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.8);
      }
    }
  }

  void _drawCartesian(
      Canvas canvas, Size size, double ox, double oy, String expr, Color color) {
    if (expr.trim().isEmpty) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    final path = Path();
    var penDown = false;
    for (var px = 0.0; px <= size.width; px += 2.0) {
      final x = (px - ox) / scale;
      final y = evalFn(expr, x);
      if (y == null || y.abs() > 1e4) {
        penDown = false;
        continue;
      }
      final py = oy - y * scale;
      if (py < -200 || py > size.height + 200) {
        penDown = false;
        continue;
      }
      if (!penDown) {
        path.moveTo(px, py);
        penDown = true;
      } else {
        path.lineTo(px, py);
      }
    }
    canvas.drawPath(path, paint);
  }

  void _drawDerivative(
      Canvas canvas, Size size, double ox, double oy, String expr, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    final path = Path();
    var penDown = false;
    const h = 1e-4;
    for (var px = 0.0; px <= size.width; px += 3.0) {
      final x = (px - ox) / scale;
      final y1 = evalFn(expr, x + h);
      final y0 = evalFn(expr, x - h);
      if (y1 == null || y0 == null) {
        penDown = false;
        continue;
      }
      final dy = (y1 - y0) / (2 * h);
      final py = oy - dy * scale;
      if (py < -200 || py > size.height + 200) {
        penDown = false;
        continue;
      }
      if (!penDown) {
        path.moveTo(px, py);
        penDown = true;
      } else {
        path.lineTo(px, py);
      }
    }
    canvas.drawPath(path, paint);
  }

  void _drawPolar(
      Canvas canvas, Size size, double ox, double oy, String expr, Color color) {
    if (expr.trim().isEmpty) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    final path = Path();
    var penDown = false;
    for (var t = 0.0; t <= 2 * math.pi + 0.02; t += 0.02) {
      final r = evalFn(expr, t);
      if (r == null) {
        penDown = false;
        continue;
      }
      final px = ox + r * math.cos(t) * scale;
      final py = oy - r * math.sin(t) * scale;
      if (!penDown) {
        path.moveTo(px, py);
        penDown = true;
      } else {
        path.lineTo(px, py);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _GraphPainter old) =>
      old.fn1 != fn1 ||
      old.fn2 != fn2 ||
      old.polarMode != polarMode ||
      old.showDerivative != showDerivative ||
      old.shadeIntegral != shadeIntegral ||
      old.traceX != traceX ||
      old.centerX != centerX ||
      old.centerY != centerY ||
      old.scale != scale;
}
