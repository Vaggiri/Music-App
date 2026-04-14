import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_colors.dart';
import 'theme_provider.dart';

class LiquidBackground extends ConsumerStatefulWidget {
  const LiquidBackground({super.key});

  @override
  ConsumerState<LiquidBackground> createState() => _LiquidBackgroundState();
}

class _LiquidBackgroundState extends ConsumerState<LiquidBackground> with SingleTickerProviderStateMixin {
  FragmentProgram? _program;
  late Ticker _ticker;
  double _time = 0;

  @override
  void initState() {
    super.initState();
    _loadShader();
    _ticker = createTicker((elapsed) {
      setState(() {
        _time = elapsed.inMilliseconds / 1000.0;
      });
    });
  }

  Future<void> _loadShader() async {
    try {
      final program = await FragmentProgram.fromAsset('assets/shaders/liquid_bg.frag');
      if (mounted) {
        setState(() {
          _program = program;
        });
        _ticker.start();
      }
    } catch (e) {
      debugPrint('Shader load failed (expected on HTML renderer): $e');
      // Fallback: just start the ticker for animation without the shader
      if (mounted) {
        _ticker.start();
      }
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_program == null) return Container(color: AppColors.background);
    
    final themeState = ref.watch(themeStateProvider);

    return CustomPaint(
      painter: LiquidPainter(
        shader: _program!.fragmentShader(),
        time: _time,
        color1: themeState.primary,
        color2: themeState.secondary,
      ),
      child: Container(),
    );
  }
}

class LiquidPainter extends CustomPainter {
  final FragmentShader shader;
  final double time;
  final Color color1;
  final Color color2;

  LiquidPainter({
    required this.shader,
    required this.time,
    required this.color1,
    required this.color2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    shader.setFloat(0, size.width);
    shader.setFloat(1, size.height);
    shader.setFloat(2, time);
    
    // Set colors
    shader.setFloat(3, color1.r);
    shader.setFloat(4, color1.g);
    shader.setFloat(5, color1.b);
    
    shader.setFloat(6, color2.r);
    shader.setFloat(7, color2.g);
    shader.setFloat(8, color2.b);

    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = shader,
    );
  }

  @override
  bool shouldRepaint(covariant LiquidPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.color1 != color1 ||
      oldDelegate.color2 != color2;
}
