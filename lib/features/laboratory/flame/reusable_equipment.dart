// lib/features/laboratory/flame/reusable_equipment.dart
// Reusable Flame interactive equipment components & vector apparatus painters
// shared across Physics, Chemistry, Biology, and Computer Science workspaces.

import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';

/// Reusable Flame draggable handle component with generous mobile hit target
/// (>= 48x48 dp) so students can drag bobs, clamps, lenses, lamps, pistons,
/// and wire loops effortlessly on any Android touchscreen.
class LabDraggableHandle extends PositionComponent with DragCallbacks {
  final void Function(Vector2 canvasPos, Vector2 delta) onMoved;
  final VoidCallback? onDragBegin;
  final VoidCallback? onDragFinished;
  final void Function(Canvas canvas, Size size, bool active)? customRender;

  LabDraggableHandle({
    required Vector2 position,
    required Vector2 size,
    required this.onMoved,
    this.onDragBegin,
    this.onDragFinished,
    this.customRender,
  }) : super(position: position, size: size, anchor: Anchor.center);

  @override
  bool containsLocalPoint(Vector2 point) {
    // Expand hit area slightly for comfortable touch ergonomics on small phones
    final padX = math.max(0.0, (48.0 - size.x) / 2.0);
    final padY = math.max(0.0, (48.0 - size.y) / 2.0);
    return point.x >= -padX &&
        point.x <= size.x + padX &&
        point.y >= -padY &&
        point.y <= size.y + padY;
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    onDragBegin?.call();
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    onMoved(event.canvasEndPosition, event.canvasDelta);
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    onDragFinished?.call();
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    onDragFinished?.call();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    customRender?.call(canvas, Size(size.x, size.y), isDragged);
  }
}

/// Reusable Flame tap pad component for on-bench buttons (stopwatch, circuit
/// knife switch, burette stopcock, binary input switches, CPU step button).
class LabTapPad extends PositionComponent with TapCallbacks {
  final VoidCallback onTapped;
  final void Function(Canvas canvas, Size size)? customRender;

  LabTapPad({
    required Vector2 position,
    required Vector2 size,
    required this.onTapped,
    this.customRender,
    Anchor anchor = Anchor.center,
  }) : super(position: position, size: size, anchor: anchor);

  @override
  bool containsLocalPoint(Vector2 point) {
    final padX = math.max(0.0, (44.0 - size.x) / 2.0);
    final padY = math.max(0.0, (44.0 - size.y) / 2.0);
    return point.x >= -padX &&
        point.x <= size.x + padX &&
        point.y >= -padY &&
        point.y <= size.y + padY;
  }

  @override
  void onTapDown(TapDownEvent event) {
    onTapped();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    customRender?.call(canvas, Size(size.x, size.y));
  }
}

/// Shared procedural vector drawing utilities for standard laboratory apparatus
/// (retort stands, rulers, burettes, conical flasks, Bunsen flames, gauges).
class LabEquipmentArt {
  LabEquipmentArt._();

  /// Draws a sturdy retort stand with heavy iron base, vertical steel rod,
  /// and adjustable clamp arm at `clampY`.
  static void drawRetortStand(
    Canvas canvas, {
    required double baseCenterX,
    required double benchY,
    required double rodTopY,
    required double clampY,
    required double armEndX,
    required bool isDark,
    bool clampActive = false,
  }) {
    final rodColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);
    final baseColor = isDark ? const Color(0xFF334155) : const Color(0xFF1E293B);

    // Base plate
    final baseRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(baseCenterX - 38, benchY - 10, 76, 10),
      const Radius.circular(3),
    );
    canvas.drawRRect(baseRect, Paint()..color = baseColor);

    // Vertical stainless steel rod
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(baseCenterX - 3.5, rodTopY, 7, benchY - rodTopY - 8),
        const Radius.circular(3),
      ),
      Paint()..color = rodColor,
    );

    // Horizontal clamp arm
    final armLeft = math.min(baseCenterX, armEndX);
    final armWidth = (armEndX - baseCenterX).abs();
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(armLeft, clampY - 3, armWidth + 6, 6),
        const Radius.circular(3),
      ),
      Paint()..color = rodColor,
    );

    // Bosshead clamp knob (glowing blue when dragged)
    final bossRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(baseCenterX, clampY), width: 22, height: 16),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      bossRect,
      Paint()
        ..color = clampActive
            ? const Color(0xFF1A56DB)
            : (isDark ? const Color(0xFF475569) : const Color(0xFF334155)),
    );
    canvas.drawCircle(
      Offset(baseCenterX - 11, clampY),
      4,
      Paint()..color = const Color(0xFFC9A227),
    );
  }

  /// Draws a vertical metric ruler with graduated ticks.
  static void drawVerticalRuler(
    Canvas canvas, {
    required double x,
    required double topY,
    required double bottomY,
    required int majorTicks,
    required bool isDark,
    String Function(int index)? tickLabel,
  }) {
    final bg = isDark ? const Color(0xFF1E293B) : const Color(0xFFFEF9C3);
    final border = isDark ? const Color(0xFF475569) : const Color(0xFFCA8A04);
    final tickColor = isDark ? const Color(0xFFCBD5E1) : const Color(0xFF713F12);

    final rect = Rect.fromLTRB(x, topY, x + 22, bottomY);
    canvas.drawRect(rect, Paint()..color = bg);
    canvas.drawRect(
      rect,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    final span = bottomY - topY;
    final totalSub = majorTicks * 5;
    for (var i = 0; i <= totalSub; i++) {
      final y = topY + (span * i / totalSub);
      final isMajor = i % 5 == 0;
      canvas.drawLine(
        Offset(x, y),
        Offset(x + (isMajor ? 11 : 6), y),
        Paint()
          ..color = tickColor
          ..strokeWidth = isMajor ? 1.2 : 0.7,
      );
      if (isMajor && tickLabel != null) {
        final label = tickLabel(i ~/ 5);
        final tp = TextPainter(
          text: TextSpan(
            text: label,
            style: TextStyle(fontSize: 8.5, color: tickColor, fontWeight: FontWeight.w600),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x + 25, y - tp.height / 2));
      }
    }
  }

  /// Draws a clean laboratory conical (Erlenmeyer) flask with live tinted liquid.
  static void drawConicalFlask(
    Canvas canvas, {
    required Offset baseCenter,
    required double height,
    required double baseRadius,
    required double fillFraction,
    required Color liquidColor,
    required bool isDark,
  }) {
    final neckW = baseRadius * 0.42;
    final neckH = height * 0.30;
    final topY = baseCenter.dy - height;
    final shoulderY = topY + neckH;

    final flaskPath = Path()
      ..moveTo(baseCenter.dx - neckW / 2, topY)
      ..lineTo(baseCenter.dx - neckW / 2, shoulderY)
      ..lineTo(baseCenter.dx - baseRadius, baseCenter.dy - 6)
      ..quadraticBezierTo(
          baseCenter.dx - baseRadius, baseCenter.dy, baseCenter.dx - baseRadius + 8, baseCenter.dy)
      ..lineTo(baseCenter.dx + baseRadius - 8, baseCenter.dy)
      ..quadraticBezierTo(
          baseCenter.dx + baseRadius, baseCenter.dy, baseCenter.dx + baseRadius, baseCenter.dy - 6)
      ..lineTo(baseCenter.dx + neckW / 2, shoulderY)
      ..lineTo(baseCenter.dx + neckW / 2, topY);

    // Clip to flask interior to render liquid cleanly
    canvas.save();
    canvas.clipPath(flaskPath);
    final liqHeight = (height * 0.65) * fillFraction.clamp(0.05, 0.95);
    final liqTop = baseCenter.dy - liqHeight;
    canvas.drawRect(
      Rect.fromLTRB(
        baseCenter.dx - baseRadius - 4,
        liqTop,
        baseCenter.dx + baseRadius + 4,
        baseCenter.dy + 2,
      ),
      Paint()..color = liquidColor,
    );
    // Meniscus highlight
    canvas.drawLine(
      Offset(baseCenter.dx - baseRadius, liqTop),
      Offset(baseCenter.dx + baseRadius, liqTop),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..strokeWidth = 2,
    );
    canvas.restore();

    // Glass outline
    canvas.drawPath(
      flaskPath,
      Paint()
        ..color = isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    // Rim lip
    canvas.drawLine(
      Offset(baseCenter.dx - neckW / 2 - 4, topY),
      Offset(baseCenter.dx + neckW / 2 + 4, topY),
      Paint()
        ..color = isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155)
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
  }

  /// Draws an animated roaring Bunsen burner flame with customizable emission colour.
  static void drawBunsenBurner(
    Canvas canvas, {
    required Offset baseCenter,
    required double timeSec,
    required Color outerFlameColor,
    required bool isDark,
    double flameScale = 1.0,
  }) {
    final metal = isDark ? const Color(0xFF64748B) : const Color(0xFF334155);
    // Burner base & chimney
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(baseCenter.dx - 24, baseCenter.dy - 10, 48, 10),
        const Radius.circular(3),
      ),
      Paint()..color = metal,
    );
    canvas.drawRect(
      Rect.fromLTWH(baseCenter.dx - 7, baseCenter.dy - 58, 14, 48),
      Paint()..color = isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
    );

    // Animated outer flame cone
    final flicker = math.sin(timeSec * 16.0) * 3.0;
    final tipY = baseCenter.dy - 58 - (58 * flameScale) + flicker;
    final outerPath = Path()
      ..moveTo(baseCenter.dx - 11 * flameScale, baseCenter.dy - 58)
      ..quadraticBezierTo(
        baseCenter.dx - 18 * flameScale,
        baseCenter.dy - 88 * flameScale,
        baseCenter.dx + flicker * 0.4,
        tipY,
      )
      ..quadraticBezierTo(
        baseCenter.dx + 18 * flameScale,
        baseCenter.dy - 88 * flameScale,
        baseCenter.dx + 11 * flameScale,
        baseCenter.dy - 58,
      )
      ..close();
    canvas.drawPath(
      outerPath,
      Paint()..color = outerFlameColor.withValues(alpha: 0.82),
    );

    // Inner blue hot cone
    final innerPath = Path()
      ..moveTo(baseCenter.dx - 5.5, baseCenter.dy - 58)
      ..quadraticBezierTo(
        baseCenter.dx - 6,
        baseCenter.dy - 78,
        baseCenter.dx,
        baseCenter.dy - 88 + flicker * 0.3,
      )
      ..quadraticBezierTo(
        baseCenter.dx + 6,
        baseCenter.dy - 78,
        baseCenter.dx + 5.5,
        baseCenter.dy - 58,
      )
      ..close();
    canvas.drawPath(
      innerPath,
      Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.92),
    );
  }

  /// Draws a crisp analog laboratory meter dial (Ammeter, Voltmeter, Pressure).
  static void drawAnalogMeter(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required String symbol,
    required String readingText,
    required double fraction,
    required Color accent,
    required bool isDark,
  }) {
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = isDark ? const Color(0xFF1E293B) : Colors.white,
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    // Scale arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 6),
      math.pi * 1.15,
      math.pi * 0.70,
      false,
      Paint()
        ..color = isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Needle
    final needleAngle = math.pi * 1.15 + math.pi * 0.70 * fraction.clamp(0.0, 1.0);
    canvas.drawLine(
      center,
      Offset(
        center.dx + math.cos(needleAngle) * (radius - 8),
        center.dy + math.sin(needleAngle) * (radius - 8),
      ),
      Paint()
        ..color = const Color(0xFFDC2626)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center, 3.0, Paint()..color = accent);

    // Symbol & reading
    final symTp = TextPainter(
      text: TextSpan(
        text: symbol,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: accent),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    symTp.paint(canvas, Offset(center.dx - symTp.width / 2, center.dy + 4));

    final valTp = TextPainter(
      text: TextSpan(
        text: readingText,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF0F172A),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    valTp.paint(canvas, Offset(center.dx - valTp.width / 2, center.dy + radius + 4));
  }

  /// Draws a vector arrow (used for velocity, restoring force, tension, rays).
  static void drawVectorArrow(
    Canvas canvas,
    Offset start,
    Offset end, {
    required Color color,
    double strokeWidth = 2.2,
    double headSize = 7.5,
  }) {
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    if (dx * dx + dy * dy < 9.0) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(start, end, paint);

    final angle = math.atan2(dy, dx);
    final p1 = Offset(
      end.dx - headSize * math.cos(angle - 0.45),
      end.dy - headSize * math.sin(angle - 0.45),
    );
    final p2 = Offset(
      end.dx - headSize * math.cos(angle + 0.45),
      end.dy - headSize * math.sin(angle + 0.45),
    );
    canvas.drawLine(end, p1, paint);
    canvas.drawLine(end, p2, paint);
  }
}
