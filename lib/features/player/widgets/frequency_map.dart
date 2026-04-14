import 'dart:math' as math;
import 'package:flutter/material.dart';

class FrequencyMap extends StatefulWidget {
  final List<double>? fftData;
  const FrequencyMap({super.key, this.fftData});

  @override
  State<FrequencyMap> createState() => _FrequencyMapState();
}

class _FrequencyMapState extends State<FrequencyMap> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(double.infinity, 120),
          painter: HeatmapPainter(
            time: _controller.value,
            fftData: widget.fftData,
          ),
        );
      },
    );
  }
}

class HeatmapPainter extends CustomPainter {
  final double time;
  final List<double>? fftData;

  HeatmapPainter({required this.time, this.fftData});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;

    const rows = 8;
    const cols = 24;
    final cellWidth = size.width / cols;
    final cellHeight = size.height / rows;

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        // Use real FFT data if available, otherwise fallback to animation
        double intensity;
        if (fftData != null && fftData!.length > c) {
          intensity = fftData![c].clamp(0.0, 1.0);
        } else {
          intensity = (math.sin(time * 2 * math.pi + (c * 0.2) + (r * 0.5)) + 1) / 2;
          intensity *= (math.cos(time * math.pi + (c * 0.1)) + 1) / 2;
        }

        paint.color = HSLColor.fromAHSL(
          0.3 + (intensity * 0.5), // Alpha
          260 + (intensity * 40),   // Hue (Purple to Pink)
          0.8,                     // Saturation
          0.5 + (intensity * 0.2), // Lightness
        ).toColor();

        final rect = Rect.fromLTWH(
          c * cellWidth + 2,
          r * cellHeight + 2,
          cellWidth - 4,
          cellHeight - 4,
        );

        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(4)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant HeatmapPainter oldDelegate) => true;
}
