import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/design_system/liquid_button.dart';
import '../../../core/design_system/liquid_background.dart';
import '../../../core/services/sound_service.dart';
import '../../player/screens/player_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Stack(
        children: [
          const LiquidBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 60),
                  Text(
                    'AETHER',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 8,
                    ),
                  ),
                  Text(
                    'IMMERSIVE MUSIC STUDIO',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white24,
                      letterSpacing: 4,
                    ),
                  ),
                  const Spacer(),
                  Center(
                    child: LiquidButton(
                      width: 200,
                      height: 200,
                      onTap: () async {
                        await ref.read(soundServiceProvider).pickAndLoadFile();
                        if (context.mounted) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const PlayerScreen()),
                          );
                        }
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.blur_on, size: 48, color: Colors.white),
                          const SizedBox(height: 12),
                          Text(
                            'ENTER STUDIO',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              letterSpacing: 2,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
