// lib/features/laboratory/ui/bio_drawing_canvas.dart
// Biology Scientific Drawing & Labelling Studio — lets students sketch
// specimens with clean continuous lines, place labelled callouts with leader
// lines, compute biological drawing magnification (M = Drawing / Actual),
// and save their labelled drawing locally offline.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../storage/lab_local_storage.dart';

class _DrawingLabel {
  final Offset point;
  final String text;
  const _DrawingLabel({required this.point, required this.text});

  Map<String, dynamic> toJson() => {
        'x': point.dx,
        'y': point.dy,
        'text': text,
      };

  factory _DrawingLabel.fromJson(Map<String, dynamic> j) => _DrawingLabel(
        point: Offset(
          (j['x'] as num?)?.toDouble() ?? 60,
          (j['y'] as num?)?.toDouble() ?? 60,
        ),
        text: j['text']?.toString() ?? '',
      );
}

class BioDrawingCanvas extends StatefulWidget {
  final String experimentId;
  final String specimenName;
  final List<String> suggestedLabels;

  const BioDrawingCanvas({
    super.key,
    required this.experimentId,
    required this.specimenName,
    this.suggestedLabels = const [
      'Cell wall',
      'Cell membrane',
      'Cytoplasm',
      'Nucleus',
      'Vacuole',
      'Chloroplast',
    ],
  });

  @override
  State<BioDrawingCanvas> createState() => _BioDrawingCanvasState();
}

class _BioDrawingCanvasState extends State<BioDrawingCanvas> {
  final List<List<Offset>> _strokes = [];
  List<Offset> _activeStroke = [];
  final List<_DrawingLabel> _labels = [];
  bool _labelMode = false;

  final TextEditingController _drawingMmCtrl = TextEditingController(text: '45');
  final TextEditingController _actualMmCtrl = TextEditingController(text: '0.15');

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  @override
  void dispose() {
    _drawingMmCtrl.dispose();
    _actualMmCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSaved() async {
    final data = await LabLocalStorage.instance.loadBioDrawing(widget.experimentId);
    if (!mounted || data == null) return;
    final rawStrokes = (data['strokes'] as List? ?? const []);
    final rawLabels = (data['labels'] as List? ?? const []);
    setState(() {
      _strokes
        ..clear()
        ..addAll(rawStrokes.whereType<List>().map((s) => s
            .whereType<Map>()
            .map((p) => Offset(
                  (p['x'] as num?)?.toDouble() ?? 0,
                  (p['y'] as num?)?.toDouble() ?? 0,
                ))
            .toList()));
      _labels
        ..clear()
        ..addAll(rawLabels
            .whereType<Map>()
            .map((m) => _DrawingLabel.fromJson(Map<String, dynamic>.from(m))));
      if (data['drawingMm'] != null) _drawingMmCtrl.text = data['drawingMm'].toString();
      if (data['actualMm'] != null) _actualMmCtrl.text = data['actualMm'].toString();
    });
  }

  Future<void> _saveDrawing() async {
    HapticFeedback.lightImpact();
    await LabLocalStorage.instance.saveBioDrawing(widget.experimentId, {
      'strokes': _strokes
          .map((s) => s.map((p) => {'x': p.dx, 'y': p.dy}).toList())
          .toList(),
      'labels': _labels.map((l) => l.toJson()).toList(),
      'drawingMm': _drawingMmCtrl.text.trim(),
      'actualMm': _actualMmCtrl.text.trim(),
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        duration: Duration(milliseconds: 1400),
        content: Text('Biological drawing and labels saved offline.'),
      ),
    );
  }

  Future<void> _promptLabelAt(Offset pos) async {
    final ac = AppColors.of(context);
    final ctrl = TextEditingController();
    final chosen = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ac.surf,
        title: Text(
          'Add Structure Label',
          style: GoogleFonts.sora(
              fontSize: 15.5, fontWeight: FontWeight.w700, color: ac.txt),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: ctrl,
              autofocus: true,
              style: GoogleFonts.inter(fontSize: 13.5, color: ac.txt),
              decoration: InputDecoration(
                hintText: 'Structure name (e.g. Nucleus)',
                filled: true,
                fillColor: ac.surf2,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: widget.suggestedLabels
                  .map((s) => ActionChip(
                        label: Text(s, style: GoogleFonts.inter(fontSize: 11.5)),
                        onPressed: () => Navigator.pop(ctx, s),
                      ))
                  .toList(),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Add Label'),
          ),
        ],
      ),
    );
    if (chosen != null && chosen.isNotEmpty && mounted) {
      setState(() {
        _labels.add(_DrawingLabel(point: pos, text: chosen));
      });
    }
  }

  double? get _magnification {
    final d = double.tryParse(_drawingMmCtrl.text.trim());
    final a = double.tryParse(_actualMmCtrl.text.trim());
    if (d == null || a == null || a <= 0) return null;
    return d / a;
  }

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    final mag = _magnification;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Biological Drawing — ${widget.specimenName}',
                style: GoogleFonts.sora(
                    fontSize: 13.5, fontWeight: FontWeight.w700, color: ac.txt),
              ),
            ),
            TextButton(
              onPressed: _saveDrawing,
              child: Text('Save',
                  style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700, color: ac.grn)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            ChoiceChip(
              label: const Text('Draw Line'),
              selected: !_labelMode,
              onSelected: (_) => setState(() => _labelMode = false),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Place Label'),
              selected: _labelMode,
              onSelected: (_) => setState(() => _labelMode = true),
            ),
            const Spacer(),
            IconButton(
              tooltip: 'Undo',
              icon: Icon(Icons.undo_rounded, size: 19, color: ac.txt2),
              onPressed: () {
                setState(() {
                  if (_labelMode && _labels.isNotEmpty) {
                    _labels.removeLast();
                  } else if (_strokes.isNotEmpty) {
                    _strokes.removeLast();
                  } else if (_labels.isNotEmpty) {
                    _labels.removeLast();
                  }
                });
              },
            ),
            IconButton(
              tooltip: 'Clear canvas',
              icon: Icon(Icons.delete_outline_rounded, size: 19, color: ac.red),
              onPressed: () => setState(() {
                _strokes.clear();
                _labels.clear();
              }),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 240,
          width: double.infinity,
          decoration: BoxDecoration(
            color: ac.surf,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ac.bdr),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: GestureDetector(
              onTapUp: _labelMode
                  ? (details) => _promptLabelAt(details.localPosition)
                  : null,
              onPanStart: _labelMode
                  ? null
                  : (details) => setState(() {
                        _activeStroke = [details.localPosition];
                      }),
              onPanUpdate: _labelMode
                  ? null
                  : (details) => setState(() {
                        _activeStroke = [..._activeStroke, details.localPosition];
                      }),
              onPanEnd: _labelMode
                  ? null
                  : (_) => setState(() {
                        if (_activeStroke.length > 1) {
                          _strokes.add(List<Offset>.from(_activeStroke));
                        }
                        _activeStroke = [];
                      }),
              child: CustomPaint(
                painter: _BioSketchPainter(
                  strokes: _strokes,
                  activeStroke: _activeStroke,
                  labels: _labels,
                  inkColor: ac.txt,
                  labelColor: ac.grn,
                  gridColor: ac.bdr2,
                ),
                size: Size.infinite,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Magnification formula row: M = Drawing Size / Actual Size
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _drawingMmCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                style: GoogleFonts.inter(fontSize: 12.5, color: ac.txt),
                decoration: InputDecoration(
                  labelText: 'Drawing size (mm)',
                  labelStyle: GoogleFonts.inter(fontSize: 11.5, color: ac.muted),
                  filled: true,
                  fillColor: ac.surf,
                  isDense: true,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _actualMmCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                style: GoogleFonts.inter(fontSize: 12.5, color: ac.txt),
                decoration: InputDecoration(
                  labelText: 'Actual size (mm)',
                  labelStyle: GoogleFonts.inter(fontSize: 11.5, color: ac.muted),
                  filled: true,
                  fillColor: ac.surf,
                  isDense: true,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: ac.surf2,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: ac.bdr),
              ),
              child: Text(
                mag == null ? 'M = —' : 'M = ×${mag.toStringAsFixed(0)}',
                style: TextStyle(fontFamily: 'monospace', 
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: ac.grn,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BioSketchPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final List<Offset> activeStroke;
  final List<_DrawingLabel> labels;
  final Color inkColor;
  final Color labelColor;
  final Color gridColor;

  const _BioSketchPainter({
    required this.strokes,
    required this.activeStroke,
    required this.labels,
    required this.inkColor,
    required this.labelColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle light framing border
    final guide = Paint()
      ..color = gridColor.withValues(alpha: 0.45)
      ..strokeWidth = 0.6;
    for (double x = 24; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), guide);
    }
    for (double y = 24; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), guide);
    }

    final pen = Paint()
      ..color = inkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void drawStroke(List<Offset> pts) {
      if (pts.length < 2) return;
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (int i = 1; i < pts.length; i++) {
        path.lineTo(pts[i].dx, pts[i].dy);
      }
      canvas.drawPath(path, pen);
    }

    for (final s in strokes) {
      drawStroke(s);
    }
    drawStroke(activeStroke);

    // Draw horizontal scientific callout leader lines + labels
    final leader = Paint()
      ..color = labelColor
      ..strokeWidth = 1.2;
    for (final l in labels) {
      final anchor = l.point;
      final goRight = anchor.dx < size.width * 0.58;
      final endX = goRight ? size.width - 78 : 74.0;
      canvas.drawCircle(anchor, 3.0, Paint()..color = labelColor);
      canvas.drawLine(anchor, Offset(endX, anchor.dy), leader);
      final tp = TextPainter(
        text: TextSpan(
          text: l.text,
          style: TextStyle(
            color: inkColor,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 74);
      final textX = goRight ? endX + 4 : (endX - tp.width - 4).clamp(4.0, endX);
      tp.paint(canvas, Offset(textX, anchor.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _BioSketchPainter oldDelegate) => true;
}
