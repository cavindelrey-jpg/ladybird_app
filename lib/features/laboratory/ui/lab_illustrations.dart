// lib/features/laboratory/ui/lab_illustrations.dart
// Clean, restrained technical vector illustrations for Academia Laboratory.
// Uses fine-line architectural / scientific diagram styling with zero emojis,
// zero loud gradients, and full light / softened-dark mode support.

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../models/lab_models.dart';

/// Restrained scientific laboratory bench illustration for Laboratory Home.
class LabHeroIllustration extends StatelessWidget {
  final double height;
  const LabHeroIllustration({super.key, this.height = 148});

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: ac.surf,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ac.bdr),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: CustomPaint(
          painter: _LabHeroPainter(
            lineColor: ac.txt.withValues(alpha: 0.78),
            subtleLine: ac.bdr,
            accentPrimary: ac.primary,
            accentSecondary: ac.grn,
            accentWarm: ac.org,
            bgFill: ac.surf2.withValues(alpha: 0.45),
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _LabHeroPainter extends CustomPainter {
  final Color lineColor;
  final Color subtleLine;
  final Color accentPrimary;
  final Color accentSecondary;
  final Color accentWarm;
  final Color bgFill;

  const _LabHeroPainter({
    required this.lineColor,
    required this.subtleLine,
    required this.accentPrimary,
    required this.accentSecondary,
    required this.accentWarm,
    required this.bgFill,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Subtle technical drafting grid
    final gridPaint = Paint()
      ..color = subtleLine.withValues(alpha: 0.45)
      ..strokeWidth = 0.7;
    const step = 22.0;
    for (double x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // 2. Clean horizontal laboratory bench surface line
    final benchY = size.height * 0.80;
    canvas.drawRect(
      Rect.fromLTRB(0, benchY, size.width, size.height),
      Paint()..color = bgFill,
    );
    final stroke = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawLine(Offset(16, benchY), Offset(size.width - 16, benchY), stroke);

    // 3. Left: Retort stand & simple pendulum (Physics)
    final pX = size.width * 0.19;
    canvas.drawLine(Offset(pX - 24, benchY), Offset(pX + 22, benchY),
        stroke..strokeWidth = 2.2);
    canvas.drawLine(Offset(pX - 14, benchY), Offset(pX - 14, benchY - 82),
        stroke..strokeWidth = 1.7);
    canvas.drawLine(Offset(pX - 14, benchY - 74), Offset(pX + 18, benchY - 74),
        stroke..strokeWidth = 1.6);
    // Dashed equilibrium axis
    final dashPaint = Paint()
      ..color = lineColor.withValues(alpha: 0.35)
      ..strokeWidth = 1.0;
    for (double y = benchY - 70; y < benchY - 12; y += 6) {
      canvas.drawLine(Offset(pX + 14, y), Offset(pX + 14, y + 3), dashPaint);
    }
    // Displaced pendulum string & bob
    final bobCenter = Offset(pX + 30, benchY - 24);
    canvas.drawLine(Offset(pX + 14, benchY - 74), bobCenter,
        stroke..strokeWidth = 1.2);
    canvas.drawCircle(
      bobCenter,
      7.5,
      Paint()..color = accentPrimary.withValues(alpha: 0.18),
    );
    canvas.drawCircle(bobCenter, 7.5, stroke..strokeWidth = 1.6);

    // 4. Centre-Left: Conical flask + graduation ticks (Chemistry)
    final fX = size.width * 0.44;
    final flaskPath = Path()
      ..moveTo(fX - 8, benchY - 64)
      ..lineTo(fX - 8, benchY - 44)
      ..lineTo(fX - 24, benchY - 6)
      ..quadraticBezierTo(fX - 26, benchY, fX - 18, benchY)
      ..lineTo(fX + 18, benchY)
      ..quadraticBezierTo(fX + 26, benchY, fX + 24, benchY - 6)
      ..lineTo(fX + 8, benchY - 44)
      ..lineTo(fX + 8, benchY - 64);
    final liquidPath = Path()
      ..moveTo(fX - 16, benchY - 24)
      ..lineTo(fX + 16, benchY - 24)
      ..lineTo(fX + 23, benchY - 5)
      ..quadraticBezierTo(fX + 24, benchY - 1, fX + 17, benchY - 1)
      ..lineTo(fX - 17, benchY - 1)
      ..quadraticBezierTo(fX - 24, benchY - 1, fX - 23, benchY - 5)
      ..close();
    canvas.drawPath(
      liquidPath,
      Paint()..color = accentWarm.withValues(alpha: 0.20),
    );
    canvas.drawPath(flaskPath, stroke..strokeWidth = 1.6);
    canvas.drawLine(Offset(fX - 11, benchY - 64), Offset(fX + 11, benchY - 64),
        stroke..strokeWidth = 1.8);
    // Meniscus
    canvas.drawLine(Offset(fX - 15, benchY - 24), Offset(fX + 15, benchY - 24),
        Paint()
          ..color = accentWarm
          ..strokeWidth = 1.3);

    // 5. Centre-Right: Compound microscope silhouette (Biology)
    final mX = size.width * 0.66;
    canvas.drawLine(Offset(mX - 18, benchY), Offset(mX + 18, benchY),
        stroke..strokeWidth = 2.2);
    // Curved arm
    final arm = Path()
      ..moveTo(mX + 8, benchY)
      ..quadraticBezierTo(mX + 20, benchY - 30, mX + 4, benchY - 58);
    canvas.drawPath(arm, stroke..strokeWidth = 2.0);
    // Stage
    canvas.drawLine(Offset(mX - 14, benchY - 24), Offset(mX + 12, benchY - 24),
        stroke..strokeWidth = 1.8);
    // Angled optical tube
    canvas.save();
    canvas.translate(mX - 2, benchY - 54);
    canvas.rotate(0.32);
    final tube = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-5, -22, 10, 38),
      const Radius.circular(2),
    );
    canvas.drawRRect(tube, Paint()..color = accentSecondary.withValues(alpha: 0.16));
    canvas.drawRRect(tube, stroke..strokeWidth = 1.5);
    canvas.restore();

    // 6. Right: Clean logic / oscilloscope node diagram (Computer Science)
    final cX = size.width * 0.85;
    final cY = benchY - 38;
    final boxRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cX, cY), width: 34, height: 28),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      boxRect,
      Paint()..color = accentPrimary.withValues(alpha: 0.10),
    );
    canvas.drawRRect(boxRect, stroke..strokeWidth = 1.5);
    // Input / output pins
    canvas.drawLine(Offset(cX - 26, cY - 6), Offset(cX - 17, cY - 6), stroke);
    canvas.drawLine(Offset(cX - 26, cY + 6), Offset(cX - 17, cY + 6), stroke);
    canvas.drawLine(Offset(cX + 17, cY), Offset(cX + 27, cY), stroke);
    // Wave / logic pulse inside module
    final pulse = Path()
      ..moveTo(cX - 11, cY + 5)
      ..lineTo(cX - 5, cY + 5)
      ..lineTo(cX - 5, cY - 5)
      ..lineTo(cX + 4, cY - 5)
      ..lineTo(cX + 4, cY + 5)
      ..lineTo(cX + 11, cY + 5);
    canvas.drawPath(
      pulse,
      Paint()
        ..color = accentPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _LabHeroPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor ||
      oldDelegate.accentPrimary != accentPrimary;
}

/// Restrained scientific emblem for each of the 4 Laboratory Home subject cards.
class SubjectEmblemIllustration extends StatelessWidget {
  final LabDiscipline discipline;
  final Color accentColor;
  final double size;

  const SubjectEmblemIllustration({
    super.key,
    required this.discipline,
    required this.accentColor,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SubjectEmblemPainter(
          discipline: discipline,
          accent: accentColor,
          ink: ac.txt.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}

class _SubjectEmblemPainter extends CustomPainter {
  final LabDiscipline discipline;
  final Color accent;
  final Color ink;

  const _SubjectEmblemPainter({
    required this.discipline,
    required this.accent,
    required this.ink,
  });

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = accent.withValues(alpha: 0.16);
    final accentStroke = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;

    final w = s.width;
    final h = s.height;
    switch (discipline) {
      case LabDiscipline.physics:
        // Pendulum arc + bob + suspension beam
        canvas.drawLine(Offset(w * 0.15, h * 0.16), Offset(w * 0.85, h * 0.16), p);
        canvas.drawLine(Offset(w * 0.50, h * 0.16), Offset(w * 0.68, h * 0.72), p);
        canvas.drawArc(
          Rect.fromCircle(center: Offset(w * 0.50, h * 0.16), radius: h * 0.58),
          math.pi * 0.36,
          math.pi * 0.28,
          false,
          accentStroke..strokeWidth = 1.2,
        );
        canvas.drawCircle(Offset(w * 0.68, h * 0.72), w * 0.13, fill);
        canvas.drawCircle(Offset(w * 0.68, h * 0.72), w * 0.13, accentStroke..strokeWidth = 1.7);
        break;

      case LabDiscipline.chemistry:
        // Conical flask with meniscus & titration drop
        final flask = Path()
          ..moveTo(w * 0.38, h * 0.16)
          ..lineTo(w * 0.38, h * 0.38)
          ..lineTo(w * 0.18, h * 0.80)
          ..quadraticBezierTo(w * 0.16, h * 0.86, w * 0.24, h * 0.86)
          ..lineTo(w * 0.76, h * 0.86)
          ..quadraticBezierTo(w * 0.84, h * 0.86, w * 0.82, h * 0.80)
          ..lineTo(w * 0.62, h * 0.38)
          ..lineTo(w * 0.62, h * 0.16);
        final liq = Path()
          ..moveTo(w * 0.29, h * 0.60)
          ..lineTo(w * 0.71, h * 0.60)
          ..lineTo(w * 0.81, h * 0.82)
          ..lineTo(w * 0.19, h * 0.82)
          ..close();
        canvas.drawPath(liq, fill);
        canvas.drawPath(flask, p);
        canvas.drawLine(Offset(w * 0.32, h * 0.16), Offset(w * 0.68, h * 0.16), p);
        canvas.drawLine(Offset(w * 0.29, h * 0.60), Offset(w * 0.71, h * 0.60), accentStroke);
        break;

      case LabDiscipline.biology:
        // Microscope objective & specimen cell cross-section
        canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.36, fill);
        canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.36, p);
        canvas.drawCircle(Offset(w * 0.44, h * 0.46), w * 0.12, accentStroke);
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * 0.62, h * 0.60), width: w * 0.20, height: h * 0.12),
          p..strokeWidth = 1.3,
        );
        // Crosshair calibration ticks
        canvas.drawLine(Offset(w * 0.50, h * 0.08), Offset(w * 0.50, h * 0.18), accentStroke);
        canvas.drawLine(Offset(w * 0.50, h * 0.82), Offset(w * 0.50, h * 0.92), accentStroke);
        break;

      case LabDiscipline.computerScience:
        // Logic gate + connected nodes
        final body = Path()
          ..moveTo(w * 0.28, h * 0.24)
          ..lineTo(w * 0.52, h * 0.24)
          ..arcToPoint(Offset(w * 0.52, h * 0.76),
              radius: Radius.circular(h * 0.26))
          ..lineTo(w * 0.28, h * 0.76)
          ..close();
        canvas.drawPath(body, fill);
        canvas.drawPath(body, p);
        canvas.drawLine(Offset(w * 0.10, h * 0.36), Offset(w * 0.28, h * 0.36), accentStroke);
        canvas.drawLine(Offset(w * 0.10, h * 0.64), Offset(w * 0.28, h * 0.64), accentStroke);
        canvas.drawLine(Offset(w * 0.78, h * 0.50), Offset(w * 0.92, h * 0.50), accentStroke);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _SubjectEmblemPainter oldDelegate) =>
      oldDelegate.discipline != discipline || oldDelegate.accent != accent;
}

/// Technical vector drawing for every item in the Equipment Library and every
/// manipulable node placed inside the Tinkercad-inspired Open Laboratory.
class EquipmentIllustration extends StatelessWidget {
  final String illustrationId;
  final Color accentColor;
  final double size;
  final bool? digitalHigh;
  final Color? liquidTint;
  final String? badgeText;

  const EquipmentIllustration({
    super.key,
    required this.illustrationId,
    required this.accentColor,
    this.size = 56,
    this.digitalHigh,
    this.liquidTint,
    this.badgeText,
  });

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _EquipmentVectorPainter(
          id: illustrationId,
          accent: accentColor,
          ink: ac.txt.withValues(alpha: 0.86),
          muted: ac.muted,
          digitalHigh: digitalHigh,
          liquidTint: liquidTint,
        ),
      ),
    );
  }
}

class _EquipmentVectorPainter extends CustomPainter {
  final String id;
  final Color accent;
  final Color ink;
  final Color muted;
  final bool? digitalHigh;
  final Color? liquidTint;

  const _EquipmentVectorPainter({
    required this.id,
    required this.accent,
    required this.ink,
    required this.muted,
    this.digitalHigh,
    this.liquidTint,
  });

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final h = s.height;
    final p = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final accentP = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final fill = Paint()
      ..color = (liquidTint ?? accent).withValues(alpha: 0.20);

    switch (id) {
      case 'metre_rule':
        final r = Rect.fromLTWH(w * 0.08, h * 0.36, w * 0.84, h * 0.28);
        canvas.drawRect(r, fill);
        canvas.drawRect(r, p);
        for (int i = 1; i < 10; i++) {
          final x = r.left + r.width * (i / 10);
          final tickH = i % 5 == 0 ? r.height * 0.55 : r.height * 0.32;
          canvas.drawLine(Offset(x, r.top), Offset(x, r.top + tickH), p..strokeWidth = 1.1);
        }
        break;

      case 'stopwatch':
        final c = Offset(w * 0.5, h * 0.56);
        final rad = w * 0.33;
        canvas.drawCircle(c, rad, fill);
        canvas.drawCircle(c, rad, p);
        canvas.drawLine(Offset(w * 0.42, h * 0.14), Offset(w * 0.58, h * 0.14), p);
        canvas.drawLine(Offset(w * 0.50, h * 0.14), Offset(w * 0.50, h * 0.23), p);
        canvas.drawLine(c, Offset(c.dx + rad * 0.45, c.dy - rad * 0.55), accentP);
        canvas.drawCircle(c, 2.2, Paint()..color = accent);
        break;

      case 'slotted_masses':
        canvas.drawLine(Offset(w * 0.50, h * 0.12), Offset(w * 0.50, h * 0.30), p);
        for (int i = 0; i < 3; i++) {
          final y = h * (0.30 + i * 0.17);
          final rect = RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.24, y, w * 0.52, h * 0.14),
            const Radius.circular(2),
          );
          canvas.drawRRect(rect, fill);
          canvas.drawRRect(rect, p);
        }
        canvas.drawLine(Offset(w * 0.18, h * 0.82), Offset(w * 0.82, h * 0.82), p..strokeWidth = 2.0);
        break;

      case 'spring':
        final path = Path()..moveTo(w * 0.50, h * 0.10);
        path.lineTo(w * 0.50, h * 0.22);
        for (int i = 0; i < 5; i++) {
          final y1 = h * (0.22 + i * 0.11);
          final y2 = y1 + h * 0.055;
          path.lineTo(w * 0.30, y1 + h * 0.025);
          path.lineTo(w * 0.70, y2 + h * 0.025);
        }
        path.lineTo(w * 0.50, h * 0.80);
        path.lineTo(w * 0.50, h * 0.90);
        canvas.drawPath(path, accentP..strokeWidth = 1.8);
        break;

      case 'retort_stand':
        canvas.drawLine(Offset(w * 0.16, h * 0.86), Offset(w * 0.84, h * 0.86), p..strokeWidth = 2.4);
        canvas.drawLine(Offset(w * 0.32, h * 0.86), Offset(w * 0.32, h * 0.14), p..strokeWidth = 1.9);
        canvas.drawLine(Offset(w * 0.32, h * 0.28), Offset(w * 0.72, h * 0.28), accentP..strokeWidth = 1.8);
        canvas.drawRect(Rect.fromCenter(center: Offset(w * 0.32, h * 0.28), width: 10, height: 10), fill);
        canvas.drawRect(Rect.fromCenter(center: Offset(w * 0.32, h * 0.28), width: 10, height: 10), p..strokeWidth = 1.3);
        break;

      case 'pulley':
        final c = Offset(w * 0.50, h * 0.42);
        canvas.drawCircle(c, w * 0.22, fill);
        canvas.drawCircle(c, w * 0.22, p);
        canvas.drawCircle(c, 3, Paint()..color = accent);
        canvas.drawLine(Offset(c.dx - w * 0.22, c.dy), Offset(c.dx - w * 0.22, h * 0.86), accentP);
        canvas.drawLine(Offset(c.dx + w * 0.22, c.dy), Offset(c.dx + w * 0.22, h * 0.78), accentP);
        canvas.drawLine(Offset(w * 0.50, h * 0.10), c, p);
        break;

      case 'balance':
        final base = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.14, h * 0.50, w * 0.72, h * 0.34),
          const Radius.circular(4),
        );
        canvas.drawRRect(base, fill);
        canvas.drawRRect(base, p);
        canvas.drawLine(Offset(w * 0.22, h * 0.36), Offset(w * 0.78, h * 0.36), p..strokeWidth = 2.0);
        canvas.drawLine(Offset(w * 0.50, h * 0.36), Offset(w * 0.50, h * 0.50), p);
        canvas.drawRect(Rect.fromLTWH(w * 0.26, h * 0.60, w * 0.48, h * 0.14), accentP..strokeWidth = 1.2);
        break;

      case 'thermometer':
        final stem = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.43, h * 0.12, w * 0.14, h * 0.60),
          const Radius.circular(6),
        );
        canvas.drawRRect(stem, p);
        canvas.drawCircle(Offset(w * 0.50, h * 0.78), w * 0.13, fill);
        canvas.drawCircle(Offset(w * 0.50, h * 0.78), w * 0.13, accentP);
        canvas.drawLine(Offset(w * 0.50, h * 0.74), Offset(w * 0.50, h * 0.34), accentP..strokeWidth = 2.2);
        break;

      case 'convex_lens':
        final lens = Path()
          ..moveTo(w * 0.50, h * 0.12)
          ..quadraticBezierTo(w * 0.74, h * 0.50, w * 0.50, h * 0.88)
          ..quadraticBezierTo(w * 0.26, h * 0.50, w * 0.50, h * 0.12);
        canvas.drawPath(lens, fill);
        canvas.drawPath(lens, accentP);
        canvas.drawLine(Offset(w * 0.12, h * 0.50), Offset(w * 0.88, h * 0.50),
            Paint()..color = muted..strokeWidth = 1.0);
        break;

      case 'mirror':
        final blk = Rect.fromLTWH(w * 0.22, h * 0.34, w * 0.56, h * 0.32);
        canvas.drawRect(blk, fill);
        canvas.drawRect(blk, p);
        canvas.drawLine(Offset(w * 0.16, h * 0.16), Offset(w * 0.46, h * 0.34), accentP);
        canvas.drawLine(Offset(w * 0.46, h * 0.34), Offset(w * 0.58, h * 0.66), accentP);
        canvas.drawLine(Offset(w * 0.58, h * 0.66), Offset(w * 0.84, h * 0.84), accentP);
        break;

      case 'power_supply':
        final box = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.14, h * 0.24, w * 0.72, h * 0.54),
          const Radius.circular(5),
        );
        canvas.drawRRect(box, fill);
        canvas.drawRRect(box, p);
        canvas.drawLine(Offset(w * 0.30, h * 0.50), Offset(w * 0.42, h * 0.50), accentP);
        canvas.drawLine(Offset(w * 0.36, h * 0.44), Offset(w * 0.36, h * 0.56), accentP);
        canvas.drawLine(Offset(w * 0.60, h * 0.50), Offset(w * 0.72, h * 0.50), p);
        break;

      case 'resistor':
        canvas.drawLine(Offset(w * 0.08, h * 0.50), Offset(w * 0.24, h * 0.50), p);
        final rect = Rect.fromLTWH(w * 0.24, h * 0.36, w * 0.52, h * 0.28);
        canvas.drawRect(rect, fill);
        canvas.drawRect(rect, p);
        canvas.drawLine(Offset(w * 0.76, h * 0.50), Offset(w * 0.92, h * 0.50), p);
        // Colour bands
        canvas.drawLine(Offset(w * 0.36, h * 0.36), Offset(w * 0.36, h * 0.64), accentP);
        canvas.drawLine(Offset(w * 0.52, h * 0.36), Offset(w * 0.52, h * 0.64), accentP);
        break;

      case 'ammeter':
      case 'voltmeter':
        final c = Offset(w * 0.50, h * 0.50);
        canvas.drawCircle(c, w * 0.34, fill);
        canvas.drawCircle(c, w * 0.34, p);
        canvas.drawLine(Offset(w * 0.06, h * 0.50), Offset(w * 0.16, h * 0.50), p);
        canvas.drawLine(Offset(w * 0.84, h * 0.50), Offset(w * 0.94, h * 0.50), p);
        final letter = id == 'ammeter' ? 'A' : 'V';
        final tp = TextPainter(
          text: TextSpan(
            text: letter,
            style: TextStyle(color: accent, fontSize: w * 0.34, fontWeight: FontWeight.w700),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - tp.height / 2));
        break;

      case 'burette':
        canvas.drawRect(Rect.fromLTWH(w * 0.42, h * 0.10, w * 0.16, h * 0.64), fill);
        canvas.drawRect(Rect.fromLTWH(w * 0.42, h * 0.10, w * 0.16, h * 0.64), p);
        canvas.drawLine(Offset(w * 0.34, h * 0.78), Offset(w * 0.66, h * 0.78), accentP..strokeWidth = 2.2);
        canvas.drawLine(Offset(w * 0.50, h * 0.74), Offset(w * 0.50, h * 0.90), p);
        for (int i = 1; i <= 5; i++) {
          final y = h * (0.14 + i * 0.10);
          canvas.drawLine(Offset(w * 0.42, y), Offset(w * 0.50, y), p..strokeWidth = 1.0);
        }
        break;

      case 'pipette':
        canvas.drawLine(Offset(w * 0.50, h * 0.10), Offset(w * 0.50, h * 0.34), p);
        final bulb = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.38, h * 0.34, w * 0.24, h * 0.30),
          const Radius.circular(10),
        );
        canvas.drawRRect(bulb, fill);
        canvas.drawRRect(bulb, p);
        canvas.drawLine(Offset(w * 0.50, h * 0.64), Offset(w * 0.50, h * 0.90), p);
        canvas.drawLine(Offset(w * 0.42, h * 0.24), Offset(w * 0.58, h * 0.24), accentP);
        break;

      case 'conical_flask':
        final flask = Path()
          ..moveTo(w * 0.40, h * 0.16)
          ..lineTo(w * 0.40, h * 0.38)
          ..lineTo(w * 0.20, h * 0.82)
          ..lineTo(w * 0.80, h * 0.82)
          ..lineTo(w * 0.60, h * 0.38)
          ..lineTo(w * 0.60, h * 0.16);
        final liq = Path()
          ..moveTo(w * 0.30, h * 0.60)
          ..lineTo(w * 0.70, h * 0.60)
          ..lineTo(w * 0.79, h * 0.81)
          ..lineTo(w * 0.21, h * 0.81)
          ..close();
        canvas.drawPath(liq, fill);
        canvas.drawPath(flask, p);
        canvas.drawLine(Offset(w * 0.34, h * 0.16), Offset(w * 0.66, h * 0.16), p);
        break;

      case 'beaker':
        final rect = Rect.fromLTWH(w * 0.22, h * 0.24, w * 0.56, h * 0.60);
        canvas.drawRect(Rect.fromLTWH(w * 0.23, h * 0.48, w * 0.54, h * 0.35), fill);
        canvas.drawLine(rect.topLeft, rect.bottomLeft, p);
        canvas.drawLine(rect.bottomLeft, rect.bottomRight, p);
        canvas.drawLine(rect.bottomRight, rect.topRight, p);
        canvas.drawLine(Offset(w * 0.18, h * 0.24), Offset(w * 0.24, h * 0.24), p);
        break;

      case 'bunsen_burner':
        canvas.drawLine(Offset(w * 0.24, h * 0.86), Offset(w * 0.76, h * 0.86), p..strokeWidth = 2.2);
        canvas.drawRect(Rect.fromLTWH(w * 0.44, h * 0.46, w * 0.12, h * 0.40), p);
        final flame = Path()
          ..moveTo(w * 0.50, h * 0.14)
          ..quadraticBezierTo(w * 0.66, h * 0.34, w * 0.50, h * 0.46)
          ..quadraticBezierTo(w * 0.34, h * 0.34, w * 0.50, h * 0.14);
        canvas.drawPath(flame, Paint()..color = accent.withValues(alpha: 0.28));
        canvas.drawPath(flame, accentP);
        break;

      case 'filter_funnel':
        final cone = Path()
          ..moveTo(w * 0.20, h * 0.22)
          ..lineTo(w * 0.80, h * 0.22)
          ..lineTo(w * 0.54, h * 0.58)
          ..lineTo(w * 0.54, h * 0.86)
          ..lineTo(w * 0.46, h * 0.86)
          ..lineTo(w * 0.46, h * 0.58)
          ..close();
        canvas.drawPath(cone, fill);
        canvas.drawPath(cone, p);
        break;

      case 'distillation':
        canvas.drawCircle(Offset(w * 0.32, h * 0.64), w * 0.18, fill);
        canvas.drawCircle(Offset(w * 0.32, h * 0.64), w * 0.18, p);
        canvas.drawLine(Offset(w * 0.32, h * 0.46), Offset(w * 0.32, h * 0.22), p);
        canvas.drawLine(Offset(w * 0.32, h * 0.30), Offset(w * 0.80, h * 0.56), accentP..strokeWidth = 2.0);
        canvas.drawRect(Rect.fromLTWH(w * 0.68, h * 0.64, w * 0.20, h * 0.20), p);
        break;

      case 'ph_meter':
        final body = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.16, h * 0.18, w * 0.44, h * 0.54),
          const Radius.circular(4),
        );
        canvas.drawRRect(body, fill);
        canvas.drawRRect(body, p);
        canvas.drawLine(Offset(w * 0.60, h * 0.32), Offset(w * 0.78, h * 0.32), p);
        canvas.drawLine(Offset(w * 0.78, h * 0.32), Offset(w * 0.78, h * 0.84), accentP..strokeWidth = 2.0);
        break;

      case 'reagent_bottle':
        final b = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.26, h * 0.34, w * 0.48, h * 0.52),
          const Radius.circular(4),
        );
        canvas.drawRRect(b, fill);
        canvas.drawRRect(b, p);
        canvas.drawRect(Rect.fromLTWH(w * 0.38, h * 0.18, w * 0.24, h * 0.16), p);
        canvas.drawRect(Rect.fromLTWH(w * 0.32, h * 0.50, w * 0.36, h * 0.18), accentP..strokeWidth = 1.2);
        break;

      case 'microscope':
        canvas.drawLine(Offset(w * 0.22, h * 0.86), Offset(w * 0.78, h * 0.86), p..strokeWidth = 2.2);
        final arm = Path()
          ..moveTo(w * 0.64, h * 0.86)
          ..quadraticBezierTo(w * 0.78, h * 0.54, w * 0.56, h * 0.28);
        canvas.drawPath(arm, p..strokeWidth = 2.0);
        canvas.drawLine(Offset(w * 0.26, h * 0.64), Offset(w * 0.60, h * 0.64), accentP);
        canvas.drawRect(Rect.fromLTWH(w * 0.36, h * 0.16, w * 0.16, h * 0.38), fill);
        canvas.drawRect(Rect.fromLTWH(w * 0.36, h * 0.16, w * 0.16, h * 0.38), p);
        break;

      case 'specimen':
        final slide = Rect.fromLTWH(w * 0.12, h * 0.34, w * 0.76, h * 0.32);
        canvas.drawRect(slide, p);
        canvas.drawRect(Rect.fromCenter(center: Offset(w * 0.50, h * 0.50), width: w * 0.32, height: h * 0.24), fill);
        canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.08, accentP);
        break;

      case 'dissection_kit':
        canvas.drawLine(Offset(w * 0.20, h * 0.80), Offset(w * 0.76, h * 0.20), p..strokeWidth = 1.9);
        canvas.drawLine(Offset(w * 0.30, h * 0.82), Offset(w * 0.82, h * 0.34), accentP..strokeWidth = 1.6);
        break;

      case 'respirometer':
        final tube = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.18, h * 0.38, w * 0.28, h * 0.44),
          const Radius.circular(6),
        );
        canvas.drawRRect(tube, fill);
        canvas.drawRRect(tube, p);
        canvas.drawLine(Offset(w * 0.32, h * 0.38), Offset(w * 0.32, h * 0.24), p);
        canvas.drawLine(Offset(w * 0.32, h * 0.24), Offset(w * 0.84, h * 0.24), accentP..strokeWidth = 1.8);
        canvas.drawCircle(Offset(w * 0.64, h * 0.24), 3.5, Paint()..color = accent);
        break;

      case 'quadrat':
        final sq = Rect.fromLTWH(w * 0.18, h * 0.18, w * 0.64, h * 0.64);
        canvas.drawRect(sq, p);
        for (int i = 1; i < 4; i++) {
          final dx = sq.left + sq.width * (i / 4);
          final dy = sq.top + sq.height * (i / 4);
          canvas.drawLine(Offset(dx, sq.top), Offset(dx, sq.bottom), accentP..strokeWidth = 0.9);
          canvas.drawLine(Offset(sq.left, dy), Offset(sq.right, dy), accentP..strokeWidth = 0.9);
        }
        break;

      case 'input_switch':
        final high = digitalHigh == true;
        final box = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.16, h * 0.24, w * 0.64, h * 0.52),
          const Radius.circular(6),
        );
        canvas.drawRRect(box, Paint()..color = (high ? accent : muted).withValues(alpha: 0.22));
        canvas.drawRRect(box, high ? accentP : p);
        canvas.drawLine(Offset(w * 0.80, h * 0.50), Offset(w * 0.94, h * 0.50), high ? accentP : p);
        final tp = TextPainter(
          text: TextSpan(
            text: high ? '1' : '0',
            style: TextStyle(color: high ? accent : ink, fontSize: w * 0.34, fontWeight: FontWeight.w700),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(w * 0.48 - tp.width / 2, h * 0.50 - tp.height / 2));
        break;

      case 'logic_gate':
        final high = digitalHigh == true;
        final gate = Path()
          ..moveTo(w * 0.28, h * 0.24)
          ..lineTo(w * 0.52, h * 0.24)
          ..arcToPoint(Offset(w * 0.52, h * 0.76), radius: Radius.circular(h * 0.26))
          ..lineTo(w * 0.28, h * 0.76)
          ..close();
        canvas.drawPath(gate, Paint()..color = (high ? accent : muted).withValues(alpha: 0.22));
        canvas.drawPath(gate, high ? accentP : p);
        canvas.drawLine(Offset(w * 0.10, h * 0.36), Offset(w * 0.28, h * 0.36), p);
        canvas.drawLine(Offset(w * 0.10, h * 0.64), Offset(w * 0.28, h * 0.64), p);
        canvas.drawLine(Offset(w * 0.78, h * 0.50), Offset(w * 0.92, h * 0.50), high ? accentP : p);
        break;

      case 'led_probe':
        final high = digitalHigh == true;
        final c = Offset(w * 0.54, h * 0.50);
        canvas.drawLine(Offset(w * 0.08, h * 0.50), Offset(w * 0.24, h * 0.50), high ? accentP : p);
        canvas.drawCircle(c, w * 0.26, Paint()..color = (high ? accent : muted).withValues(alpha: high ? 0.38 : 0.12));
        canvas.drawCircle(c, w * 0.26, high ? accentP : p);
        canvas.drawCircle(c, w * 0.10, Paint()..color = high ? accent : muted);
        break;

      case 'code_unit':
      case 'spreadsheet':
      case 'database':
      case 'flowchart':
      default:
        final box = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.16, h * 0.20, w * 0.68, h * 0.60),
          const Radius.circular(5),
        );
        canvas.drawRRect(box, fill);
        canvas.drawRRect(box, p);
        canvas.drawLine(Offset(w * 0.28, h * 0.38), Offset(w * 0.72, h * 0.38), accentP);
        canvas.drawLine(Offset(w * 0.28, h * 0.52), Offset(w * 0.62, h * 0.52), p);
        canvas.drawLine(Offset(w * 0.28, h * 0.66), Offset(w * 0.70, h * 0.66), p);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _EquipmentVectorPainter oldDelegate) =>
      oldDelegate.id != id ||
      oldDelegate.accent != accent ||
      oldDelegate.digitalHigh != digitalHigh ||
      oldDelegate.liquidTint != liquidTint;
}
