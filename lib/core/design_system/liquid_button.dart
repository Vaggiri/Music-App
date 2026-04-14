import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';

class LiquidButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final double width;
  final double height;
  final Color? color;

  const LiquidButton({
    super.key,
    required this.child,
    required this.onTap,
    this.width = 80,
    this.height = 80,
    this.color,
  });

  @override
  State<LiquidButton> createState() => _LiquidButtonState();
}

class _LiquidButtonState extends State<LiquidButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    HapticFeedback.lightImpact();
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    _controller.reverse();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            size: Size(widget.width, widget.height),
            painter: LiquidButtonPainter(
              animationValue: _controller.value,
              color: widget.color ?? AppColors.primary,
            ),
            child: SizedBox(
              width: widget.width,
              height: widget.height,
              child: Center(child: widget.child),
            ),
          );
        },
      ),
    );
  }
}

class LiquidButtonPainter extends CustomPainter {
  final double animationValue;
  final Color color;

  LiquidButtonPainter({required this.animationValue, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width / 2;
    
    // Liquid morphing path
    final path = Path();
    final points = 8;
    final angleStep = (2 * math.pi) / points;

    for (int i = 0; i < points; i++) {
      double angle = i * angleStep;
      // Vary radius based on animation value and position
      double variance = 10 * animationValue * math.sin(angle * 3);
      double r = baseRadius + variance - (animationValue * 5);
      
      double x = center.dx + r * math.cos(angle);
      double y = center.dy + r * math.sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        // Use quadratic bezier for smoother "liquid" curves
        double prevAngle = (i - 1) * angleStep;
        double prevR = baseRadius + (10 * animationValue * math.sin(prevAngle * 3)) - (animationValue * 5);
        double prevX = center.dx + prevR * math.cos(prevAngle);
        double prevY = center.dy + prevR * math.sin(prevAngle);
        
        double midAngle = (prevAngle + angle) / 2;
        double midR = baseRadius + (15 * animationValue * math.sin(midAngle * 3)) - (animationValue * 5);
        double midX = center.dx + midR * math.cos(midAngle);
        double midY = center.dy + midR * math.sin(midAngle);

        path.quadraticBezierTo(prevX, prevY, midX, midY);
      }
    }
    path.close();

    // Shadow/Glow
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15),
    );

    canvas.drawPath(path, paint);
    
    // Gloss/Highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(path, highlightPaint);
  }

  @override
  bool shouldRepaint(covariant LiquidButtonPainter oldDelegate) =>
      oldDelegate.animationValue != animationValue;
}
