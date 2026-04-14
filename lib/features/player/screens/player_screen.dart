import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/design_system/glass_container.dart';
import '../../../core/design_system/liquid_background.dart';
import '../../../core/design_system/liquid_button.dart';
import '../../stems/widgets/stem_mixer.dart';
import '../../spatial/widgets/spatial_sphere.dart';
import '../widgets/frequency_map.dart';

class PlayerModeNotifier extends Notifier<String> {
  @override
  String build() => 'STEMS';

  void setMode(String mode) => state = mode;
}

final playerModeProvider = NotifierProvider<PlayerModeNotifier, String>(() {
  return PlayerModeNotifier();
});

class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(playerModeProvider);

    return Scaffold(
      body: Stack(
        children: [
          const LiquidBackground(), // Uses dynamic colors from themeStateProvider
          
          SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.keyboard_arrow_down, size: 32),
                      ),
                      const Text(
                        'NOW PLAYING',
                        style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.more_vert),
                      ),
                    ],
                  ),
                ),
                
                const Spacer(),
                
                // Mode Content
                Expanded(
                  flex: 12,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _buildModeContent(mode),
                    ),
                  ),
                ),

                const Spacer(),
                
                // Track Info
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    children: [
                      Text(
                        'Midnight Atmosphere',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),
                      const SizedBox(height: 8),
                      Text(
                        'Aether Originals',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white60,
                        ),
                      ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2),
                    ],
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Controls Area
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _ModeButton(
                            icon: Icons.graphic_eq, 
                            label: 'EQ', 
                            active: mode == 'EQ',
                            onTap: () => ref.read(playerModeProvider.notifier).setMode('EQ'),
                          ),
                          _ModeButton(
                            icon: Icons.layers, 
                            label: 'STEMS', 
                            active: mode == 'STEMS',
                            onTap: () => ref.read(playerModeProvider.notifier).setMode('STEMS'),
                          ),
                          _ModeButton(
                            icon: Icons.spatial_audio_off, 
                            label: '3D', 
                            active: mode == '3D',
                            onTap: () => ref.read(playerModeProvider.notifier).setMode('3D'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      GlassContainer(
                        borderRadius: 40,
                        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                        child: Column(
                          children: [
                            const LinearProgressIndicator(
                              value: 0.4,
                              backgroundColor: Colors.white10,
                              valueColor: AlwaysStoppedAnimation(Colors.white70),
                              minHeight: 6,
                            ),
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.skip_previous, color: Colors.white60, size: 32),
                                  onPressed: () {},
                                ),
                                const SizedBox(width: 32),
                                LiquidButton(
                                  width: 70,
                                  height: 70,
                                  onTap: () {},
                                  child: const Icon(Icons.play_arrow, color: Colors.white, size: 40),
                                ),
                                const SizedBox(width: 32),
                                IconButton(
                                  icon: const Icon(Icons.skip_next, color: Colors.white60, size: 32),
                                  onPressed: () {},
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.3),
                
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeContent(String mode) {
    switch (mode) {
      case 'STEMS':
        return const StemMixer();
      case '3D':
        return const Center(child: SpatialSphere());
      case 'EQ':
        return const FrequencyMap();
      default:
        return const SizedBox.shrink();
    }
  }
}

class _ModeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ModeButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: active ? Colors.white : Colors.white24, size: 28),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: active ? Colors.white : Colors.white24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
