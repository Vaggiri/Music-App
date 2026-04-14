import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:palette_generator/palette_generator.dart';
import 'app_colors.dart';

class ThemeState {
  final Color primary;
  final Color secondary;

  ThemeState({
    required this.primary,
    required this.secondary,
  });

  factory ThemeState.initial() => ThemeState(
    primary: AppColors.primary,
    secondary: AppColors.secondary,
  );
}

class ThemeNotifier extends Notifier<ThemeState> {
  @override
  ThemeState build() {
    return ThemeState.initial();
  }

  Future<void> updateFromImage(ImageProvider image) async {
    try {
      final palette = await PaletteGenerator.fromImageProvider(image);
      final dominant = palette.dominantColor?.color ?? AppColors.primary;
      final vibrant = palette.vibrantColor?.color ?? AppColors.secondary;

      state = ThemeState(
        primary: dominant,
        secondary: vibrant,
      );
    } catch (e) {
      // Fallback
      state = ThemeState.initial();
    }
  }
}

final themeStateProvider = NotifierProvider<ThemeNotifier, ThemeState>(() {
  return ThemeNotifier();
});
