import 'dart:math' as math;
import 'dart:typed_data';

class DummyStreamEngine {
  static const int sampleRate = 44100;
  
  // Frequencies for our 4 stems
  static const double vocalFreq = 440.0; // A4
  static const double drumFreq = 60.0;   // Low Kick
  static const double bassFreq = 110.0;  // A2
  static const double instFreq = 880.0;  // A5

  /// Generates a buffer of [length] samples for a specific stem.
  /// Used for testing real-time separation logic.
  Float32List generateBuffer(int length, double stemProgress, double frequency) {
    final buffer = Float32List(length);
    for (int i = 0; i < length; i++) {
      double t = (stemProgress + i) / sampleRate;
      // Simple sine wave with some harmonics to make it "sound" distinct
      buffer[i] = math.sin(2 * math.pi * frequency * t) * 0.5 +
                 math.sin(2 * math.pi * (frequency * 1.5) * t) * 0.2;
    }
    return buffer;
  }

  /// Simulates the 4-stem output of the separation engine
  Map<String, Float32List> getNextFrame(int length, int currentFrameIndex) {
    return {
      'vocals': generateBuffer(length, currentFrameIndex.toDouble(), vocalFreq),
      'drums': generateBuffer(length, currentFrameIndex.toDouble(), drumFreq),
      'bass': generateBuffer(length, currentFrameIndex.toDouble(), bassFreq),
      'instruments': generateBuffer(length, currentFrameIndex.toDouble(), instFreq),
    };
  }
}
