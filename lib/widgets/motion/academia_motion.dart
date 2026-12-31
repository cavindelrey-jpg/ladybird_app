// lib/widgets/motion/academia_motion.dart
// Shared, lightweight, reduced-motion-aware animation primitives (Phases B & C).
// Targets smooth 60 FPS on low-end Android devices with zero external packages.

import 'dart:math' as math;
import 'package:flutter/material.dart';

class AcademiaMotion {
  AcademiaMotion._();

  static const Duration fast = Duration(milliseconds: 140);
  static const Duration normal = Duration(milliseconds: 220);
  static const Duration emphasized = Duration(milliseconds: 320);

  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve easeInOut = Curves.easeInOutCubic;

  static bool reduceMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  static Duration duration(BuildContext context, Duration target) =>
      reduceMotion(context) ? Duration.zero : target;
}

/// Tactile press-scale wrapper with touch & hover parity.
class AcademiaPressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final String? semanticsLabel;

  const AcademiaPressScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.97,
    this.semanticsLabel,
  });

  @override
  State<AcademiaPressScale> createState() => _AcademiaPressScaleState();
}

class _AcademiaPressScaleState extends State<AcademiaPressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final dur = AcademiaMotion.duration(context, AcademiaMotion.fast);
    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticsLabel,
      child: GestureDetector(
        onTapDown: widget.onTap == null ? null : (_) => setState(() => _pressed = true),
        onTapUp: widget.onTap == null ? null : (_) => setState(() => _pressed = false),
        onTapCancel: widget.onTap == null ? null : () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? widget.pressedScale : 1.0,
          duration: dur,
          curve: AcademiaMotion.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Smooth icon state transition (e.g. theme toggle, bookmark, mute).
class AcademiaIconSwap extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final double size;

  const AcademiaIconSwap({
    super.key,
    required this.icon,
    this.color,
    this.size = 22,
  });

  @override
  Widget build(BuildContext context) {
    final dur = AcademiaMotion.duration(context, AcademiaMotion.fast);
    return AnimatedSwitcher(
      duration: dur,
      switchInCurve: AcademiaMotion.easeOut,
      switchOutCurve: AcademiaMotion.easeOut,
      transitionBuilder: (child, anim) => ScaleTransition(
        scale: Tween<double>(begin: 0.82, end: 1.0).animate(anim),
        child: FadeTransition(opacity: anim, child: child),
      ),
      child: Icon(icon, key: ValueKey(icon), color: color, size: size),
    );
  }
}

/// Animated numeric pop-in for real statistics (scores, counts, XP).
class AcademiaNumberPopIn extends StatelessWidget {
  final int value;
  final TextStyle? style;
  final String suffix;

  const AcademiaNumberPopIn({
    super.key,
    required this.value,
    this.style,
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) {
    final dur = AcademiaMotion.duration(context, AcademiaMotion.emphasized);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: dur,
      curve: AcademiaMotion.easeOut,
      builder: (_, v, __) => Text('${v.round()}$suffix', style: style),
    );
  }
}

/// Self-drawing checkbox with reduced-motion fallback and accessibility label.
class AcademiaSelfDrawingCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color activeColor;
  final Color borderColor;
  final String? semanticsLabel;

  const AcademiaSelfDrawingCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.activeColor,
    required this.borderColor,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final dur = AcademiaMotion.duration(context, AcademiaMotion.normal);
    return Semantics(
      checked: value,
      label: semanticsLabel,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: AnimatedContainer(
          duration: dur,
          curve: AcademiaMotion.easeOut,
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: value ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: value ? activeColor : borderColor,
              width: 1.8,
            ),
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: value ? 1 : 0),
            duration: dur,
            curve: AcademiaMotion.easeOut,
            builder: (_, progress, __) => CustomPaint(
              painter: _CheckPainter(progress: progress, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  final double progress;
  final Color color;
  _CheckPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(size.width * 0.22, size.height * 0.52)
      ..lineTo(size.width * 0.42, size.height * 0.72)
      ..lineTo(size.width * 0.78, size.height * 0.30);

    final metric = path.computeMetrics().first;
    canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.progress != progress;
}

/// Damped horizontal shake for invalid form input (sparingly used).
class AcademiaErrorShake extends StatefulWidget {
  final Widget child;
  final int shakeTrigger;

  const AcademiaErrorShake({
    super.key,
    required this.child,
    required this.shakeTrigger,
  });

  @override
  State<AcademiaErrorShake> createState() => _AcademiaErrorShakeState();
}

class _AcademiaErrorShakeState extends State<AcademiaErrorShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
  }

  @override
  void didUpdateWidget(AcademiaErrorShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeTrigger != oldWidget.shakeTrigger &&
        !AcademiaMotion.reduceMotion(context)) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) {
        final offset = math.sin(_ctrl.value * math.pi * 4) *
            6.0 *
            (1.0 - _ctrl.value);
        return Transform.translate(offset: Offset(offset, 0), child: child);
      },
      child: widget.child,
    );
  }
}
