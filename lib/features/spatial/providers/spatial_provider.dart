import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../stems/providers/stem_provider.dart';

class SpatialState {
  final Offset position; // X, Y (-1.0 to 1.0)
  final double depth;    // Z (0.0 to 10.0)

  SpatialState({
    this.position = const Offset(0, 0),
    this.depth = 1.0,
  });

  SpatialState copyWith({
    Offset? position,
    double? depth,
  }) {
    return SpatialState(
      position: position ?? this.position,
      depth: depth ?? this.depth,
    );
  }
}

class SpatialNotifier extends Notifier<SpatialState> {
  @override
  SpatialState build() {
    return SpatialState();
  }

  void updatePosition(Offset pos) {
    state = state.copyWith(position: pos);
    _applyToSource();
  }

  void updateDepth(double depth) {
    state = state.copyWith(depth: depth);
    _applyToSource();
  }

  void _applyToSource() {
    final soloud = ref.read(soloudProvider);
    final stems = ref.read(stemProvider);
    final vocalHandle = stems['vocals']?.handle;
    
    if (vocalHandle != null) {
      soloud.set3dSourceParameters(
        vocalHandle,
        state.position.dx * 10,
        state.position.dy * 10,
        state.depth * 10,
        0.0, // velocityX
        0.0, // velocityY
        0.0, // velocityZ
      );
    }
  }
}

final spatialProvider = NotifierProvider<SpatialNotifier, SpatialState>(() {
  return SpatialNotifier();
});
