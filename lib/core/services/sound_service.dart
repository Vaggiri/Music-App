import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import '../design_system/theme_provider.dart';
import '../../features/stems/providers/stem_provider.dart';

class SoundService {
  final SoLoud _soloud = SoLoud.instance;
  final Ref _ref;
  bool _isReady = false;

  SoundService(this._ref);

  bool get isReady => _isReady;

  Future<void> init() async {
    // On web, the SoLoud WASM module needs the plugin JS files to be loaded first.
    // We give the browser a moment to finish loading them.
    if (kIsWeb) {
      await Future.delayed(const Duration(seconds: 1));
    }

    try {
      await _soloud.init();
      _soloud.set3dListenerParameters(
        0.0, 0.0, 0.0, // Pos
        0.0, 0.0, 1.0, // At
        0.0, 1.0, 0.0, // Up
        0.0, 0.0, 0.0, // Velocity
      );
      _isReady = true;
      debugPrint('[Aether] SoLoud initialized successfully');
    } catch (e) {
      debugPrint('[Aether] SoLoud init failed: $e');
      if (kIsWeb) {
        // On web, retry once after a longer delay
        await Future.delayed(const Duration(seconds: 3));
        try {
          await _soloud.init();
          _isReady = true;
          debugPrint('[Aether] SoLoud initialized on retry');
        } catch (retryError) {
          debugPrint('[Aether] SoLoud unavailable on web: $retryError');
          // Don't crash — the UI will still render.
        }
      }
    }
  }

  /// Picks a local audio file and loads it into memory
  Future<void> pickAndLoadFile() async {
    if (!_isReady) {
      debugPrint('[Aether] Audio engine not initialized — skipping file load');
      return;
    }

    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.audio,
      withData: true,
    );

    if (result != null && result.files.single.bytes != null) {
      final bytes = result.files.single.bytes!;
      final name = result.files.single.name;

      // Load into SoLoud
      final audioSource = await _soloud.loadMem(name, bytes);
      final handle = _soloud.play(audioSource);
      
      // Update theme (using a placeholder icon as a seed for now, 
      // in production this would extract album art)
      _ref.read(themeStateProvider.notifier).updateFromImage(
        const AssetImage('assets/images/placeholder_art.png'),
      );
      
      // Update vocal stem handle as a test
      _ref.read(stemProvider.notifier).setHandle('vocals', handle);
    }
  }

  Future<void> startDummySession() async {
    // ... logic for dummy session
  }

  void stopAll() {
    if (_isReady) {
      _soloud.deinit();
    }
  }
}

final soundServiceProvider = Provider<SoundService>((ref) {
  return SoundService(ref);
});
