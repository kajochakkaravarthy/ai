import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppSettingsState {
  final String language;
  final bool emergencyAudioEnabled;
  final bool isReportModalOpen;

  const AppSettingsState({
    this.language = 'en',
    this.emergencyAudioEnabled = false,
    this.isReportModalOpen = false,
  });

  AppSettingsState copyWith({
    String? language,
    bool? emergencyAudioEnabled,
    bool? isReportModalOpen,
  }) {
    return AppSettingsState(
      language: language ?? this.language,
      emergencyAudioEnabled: emergencyAudioEnabled ?? this.emergencyAudioEnabled,
      isReportModalOpen: isReportModalOpen ?? this.isReportModalOpen,
    );
  }
}

class AppSettingsNotifier extends Notifier<AppSettingsState> {
  @override
  AppSettingsState build() => const AppSettingsState();

  void setLanguage(String lang) {
    state = state.copyWith(language: lang);
  }

  void toggleEmergencyAudio([bool? enabled]) {
    final next = enabled ?? !state.emergencyAudioEnabled;
    state = state.copyWith(emergencyAudioEnabled: next);
  }

  void toggleReportModal([bool? open]) {
    final next = open ?? !state.isReportModalOpen;
    state = state.copyWith(isReportModalOpen: next);
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsNotifier, AppSettingsState>(
  AppSettingsNotifier.new,
);
