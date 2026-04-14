import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/design_system/glass_container.dart';
import '../providers/stem_provider.dart';

class StemMixer extends ConsumerWidget {
  const StemMixer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stems = ref.watch(stemProvider);
    final notifier = ref.read(stemProvider.notifier);

    return GlassContainer(
      borderRadius: 40,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'STEM MIXER',
            style: TextStyle(letterSpacing: 4, fontWeight: FontWeight.bold, fontSize: 12),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStemSlider(context, 'VOCAL', stems['vocals']!.volume, Colors.blue, (v) => notifier.updateVolume('vocals', v)),
              _buildStemSlider(context, 'DRUMS', stems['drums']!.volume, Colors.red, (v) => notifier.updateVolume('drums', v)),
              _buildStemSlider(context, 'BASS', stems['bass']!.volume, Colors.green, (v) => notifier.updateVolume('bass', v)),
              _buildStemSlider(context, 'INST', stems['instruments']!.volume, Colors.purple, (v) => notifier.updateVolume('instruments', v)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStemSlider(BuildContext context, String label, double value, Color color, ValueChanged<double> onChanged) {
    return Column(
      children: [
        SizedBox(
          height: 150,
          child: RotatedBox(
            quarterTurns: 3,
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 12,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10, elevation: 10),
                activeTrackColor: color.withValues(alpha: 0.8),
                inactiveTrackColor: Colors.white10,
                overlayColor: color.withValues(alpha: 0.2),
              ),
              child: Slider(
                value: value,
                onChanged: (v) {
                  HapticFeedback.selectionClick();
                  onChanged(v);
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white60),
        ),
      ],
    );
  }
}
