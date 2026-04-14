import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

final soloudProvider = Provider<SoLoud>((ref) {
  return SoLoud.instance;
});

class StemState {
  final double volume;
  final bool isMuted;
  final bool isSolo;
  final SoundHandle? handle;

  StemState({
    required this.volume,
    this.isMuted = false,
    this.isSolo = false,
    this.handle,
  });

  StemState copyWith({
    double? volume,
    bool? isMuted,
    bool? isSolo,
    SoundHandle? handle,
  }) {
    return StemState(
      volume: volume ?? this.volume,
      isMuted: isMuted ?? this.isMuted,
      isSolo: isSolo ?? this.isSolo,
      handle: handle ?? this.handle,
    );
  }
}

class StemNotifier extends Notifier<Map<String, StemState>> {
  @override
  Map<String, StemState> build() {
    return {
      'vocals': StemState(volume: 1.0),
      'drums': StemState(volume: 1.0),
      'bass': StemState(volume: 1.0),
      'instruments': StemState(volume: 1.0),
    };
  }

  void updateVolume(String stem, double volume) {
    state = {
      ...state,
      stem: state[stem]!.copyWith(volume: volume),
    };
    final handle = state[stem]!.handle;
    if (handle != null) {
      ref.read(soloudProvider).setVolume(handle, volume);
    }
  }

  void toggleMute(String stem) {
    final current = state[stem]!;
    state = {
      ...state,
      stem: current.copyWith(isMuted: !current.isMuted),
    };
    final handle = current.handle;
    if (handle != null) {
      ref.read(soloudProvider).setVolume(handle, state[stem]!.isMuted ? 0 : current.volume);
    }
  }

  void setHandle(String stem, SoundHandle handle) {
    state = {
      ...state,
      stem: state[stem]!.copyWith(handle: handle),
    };
  }
}

final stemProvider = NotifierProvider<StemNotifier, Map<String, StemState>>(() {
  return StemNotifier();
});
