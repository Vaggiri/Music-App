import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/spatial_provider.dart';

class SpatialSphere extends ConsumerWidget {
  const SpatialSphere({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spatialState = ref.watch(spatialProvider);
    final notifier = ref.read(spatialProvider.notifier);

    return GestureDetector(
      onPanUpdate: (details) {
        HapticFeedback.selectionClick();
        final newPos = spatialState.position + details.delta / 100;
        notifier.updatePosition(Offset(
          newPos.dx.clamp(-1.0, 1.0),
          newPos.dy.clamp(-1.0, 1.0),
        ));
      },
      child: CustomPaint(
        size: const Size(250, 250),
        painter: SpherePainter(position: spatialState.position),
      ),
    );
  }
}

class SpherePainter extends CustomPainter {
  final Offset position;

  SpherePainter({required this.position});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Outer Glow / Atmosphere
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.blueAccent.withValues(alpha: 0.2),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.5));
    canvas.drawCircle(center, radius * 1.5, glowPaint);

    // Sphere Body
    final spherePaint = Paint()
      ..shader = RadialGradient(
        center: Alignment(position.dx, position.dy),
        colors: [
          Colors.white.withValues(alpha: 0.4),
          Colors.white.withValues(alpha: 0.05),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, spherePaint);

    // Border
    final borderPaint = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, radius, borderPaint);

    // Grids (Simulated 3D)
    final gridPath = Path();
    for (int i = 1; i < 4; i++) {
      double r = radius * (i / 4);
      gridPath.addOval(Rect.fromCircle(center: center, radius: r));
    }
    canvas.drawPath(gridPath, borderPaint);

    // Sound Source Indicator
    final sourcePos = center + Offset(position.dx * radius, position.dy * radius);
    final sourcePaint = Paint()
      ..color = Colors.blueAccent
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    
    canvas.drawCircle(sourcePos, 12, sourcePaint);
    canvas.drawCircle(sourcePos, 6, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant SpherePainter oldDelegate) =>
      oldDelegate.position != position;
}
