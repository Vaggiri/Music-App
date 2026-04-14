import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppSettings {
  final bool highQualityModel;
  final bool enable3D;
  final bool lowLatencyMode;

  AppSettings({
    this.highQualityModel = false,
    this.enable3D = true,
    this.lowLatencyMode = true,
  });

  AppSettings copyWith({
    bool? highQualityModel,
    bool? enable3D,
    bool? lowLatencyMode,
  }) {
    return AppSettings(
      highQualityModel: highQualityModel ?? this.highQualityModel,
      enable3D: enable3D ?? this.enable3D,
      lowLatencyMode: lowLatencyMode ?? this.lowLatencyMode,
    );
  }
}

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    return AppSettings();
  }

  void toggleHighQuality() {
    state = state.copyWith(highQualityModel: !state.highQualityModel);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(() {
  return SettingsNotifier();
});
