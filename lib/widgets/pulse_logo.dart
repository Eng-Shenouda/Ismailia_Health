import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The app mark: a heartbeat trace inside two slow, expanding rings.
class PulseLogo extends StatefulWidget {
  final double size;
  final Color color;
  final bool animate;

  const PulseLogo({
    super.key,
    this.size = 46,
    this.color = Colors.white,
    this.animate = true,
  });

  @override
  State<PulseLogo> createState() => _PulseLogoState();
}

class _PulseLogoState extends State<PulseLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return SizedBox(
      width: s,
      height: s,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          return CustomPaint(
            painter: _PulsePainter(widget.color, _c.value),
            child: Center(
              child: Icon(
                Icons.favorite_rounded,
                size: s * 0.30,
                color: widget.color,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PulsePainter extends CustomPainter {
  final Color color;
  final double t;
  _PulsePainter(this.color, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxR = size.width / 2;
    for (var i = 0; i < 2; i++) {
      final phase = (t + i * 0.5) % 1.0;
      final r = maxR * (0.45 + phase * 0.55);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = color.withValues(alpha: (1 - phase) * 0.45);
      canvas.drawCircle(center, r, paint);
    }
    // heartbeat trace
    final path = Path();
    final w = size.width, h = size.height;
    final mid = center.dy;
    path.moveTo(w * 0.16, mid);
    path.lineTo(w * 0.32, mid);
    path.lineTo(w * 0.40, mid - h * 0.16);
    path.lineTo(w * 0.50, mid + h * 0.20);
    path.lineTo(w * 0.58, mid);
    path.lineTo(w * 0.84, mid);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color.withValues(alpha: 0.75);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _PulsePainter old) =>
      old.t != t || old.color != color;
}

/// Small rotating gradient blob used behind the header.
class DriftBlob extends StatefulWidget {
  final double size;
  final Color color;
  final Duration period;
  final Offset travel;

  const DriftBlob({
    super.key,
    required this.size,
    required this.color,
    this.period = const Duration(seconds: 14),
    this.travel = const Offset(24, -18),
  });

  @override
  State<DriftBlob> createState() => _DriftBlobState();
}

class _DriftBlobState extends State<DriftBlob>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.period,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final v = Curves.easeInOut.transform(_c.value);
        return Transform.translate(
          offset: Offset(widget.travel.dx * v, widget.travel.dy * v),
          child: Transform.rotate(
            angle: math.pi * 0.12 * v,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    widget.color.withValues(alpha: 0.55),
                    widget.color.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
