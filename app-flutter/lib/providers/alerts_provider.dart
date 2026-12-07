import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/services.dart';

class AlertsState {
  final List<Alert> alerts;
  final String levelFilter;
  final String regionFilter;
  final String? playingAlertId;
  final bool isSynthesizing;

  const AlertsState({
    this.alerts = const [],
    this.levelFilter = 'All',
    this.regionFilter = 'All India',
    this.playingAlertId,
    this.isSynthesizing = false,
  });

  List<Alert> get filteredAlerts {
    return alerts.where((a) {
      final matchLevel =
          levelFilter == 'All' || a.level.label.toLowerCase() == levelFilter.toLowerCase();
      final matchRegion =
          regionFilter == 'All India' || a.region.label.toLowerCase() == regionFilter.toLowerCase();
      return matchLevel && matchRegion;
    }).toList();
  }

  int get criticalCount =>
      alerts.where((a) => a.level == RiskLevel.critical).length;
  int get highCount => alerts.where((a) => a.level == RiskLevel.high).length;
  int get reviewedCount => alerts.where((a) => a.isReviewed).length;

  AlertsState copyWith({
    List<Alert>? alerts,
    String? levelFilter,
    String? regionFilter,
    String? Function()? playingAlertId,
    bool? isSynthesizing,
  }) {
    return AlertsState(
      alerts: alerts ?? this.alerts,
      levelFilter: levelFilter ?? this.levelFilter,
      regionFilter: regionFilter ?? this.regionFilter,
      playingAlertId:
          playingAlertId != null ? playingAlertId() : this.playingAlertId,
      isSynthesizing: isSynthesizing ?? this.isSynthesizing,
    );
  }
}

class AlertsNotifier extends Notifier<AlertsState> {
  static const String _storageKey = 'bharat-lens-storage';
  static const String _alertsSubKey = 'alerts';

  AudioPlayer? _audioPlayer;
  Timer? _simulatedVoiceTimer;
  SarvamService? _sarvamService;

  @override
  AlertsState build() {
    _loadPersistedAlerts();
    ref.onDispose(() {
      _simulatedVoiceTimer?.cancel();
      _audioPlayer?.dispose();
    });
    return const AlertsState(alerts: MockData.initialAlerts);
  }

  void setSarvamService(SarvamService service) {
    _sarvamService = service;
  }

  void setAudioPlayer(AudioPlayer player) {
    _audioPlayer = player;
  }

  Future<void> _loadPersistedAlerts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final stateMap = decoded['state'] as Map<String, dynamic>? ?? decoded;
        final alertsRaw = stateMap[_alertsSubKey] as List<dynamic>?;

        if (alertsRaw != null && alertsRaw.isNotEmpty) {
          final loaded = alertsRaw
              .map((a) => Alert.fromJson(a as Map<String, dynamic>))
              .toList();
          state = state.copyWith(alerts: loaded);
        }
      }
    } catch (_) {}
  }

  Future<void> _persistAlerts(List<Alert> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      Map<String, dynamic> root = {};
      if (raw != null && raw.isNotEmpty) {
        try {
          root = jsonDecode(raw) as Map<String, dynamic>;
        } catch (_) {}
      }

      final stateMap = root['state'] as Map<String, dynamic>? ?? root;
      stateMap[_alertsSubKey] = list.map((a) => a.toJson()).toList();
      root['state'] = stateMap;

      await prefs.setString(_storageKey, jsonEncode(root));
    } catch (_) {}
  }

  void setLevelFilter(String level) {
    state = state.copyWith(levelFilter: level);
  }

  void setRegionFilter(String region) {
    state = state.copyWith(regionFilter: region);
  }

  Future<void> markAlertReviewed(String id) async {
    soundService.playSuccessChime();
    final updated = state.alerts.map((a) {
      if (a.id == id) {
        return a.copyWith(isReviewed: true);
      }
      return a;
    }).toList();

    state = state.copyWith(alerts: updated);
    await _persistAlerts(updated);
  }

  Future<void> toggleVoiceAlert({
    required String alertId,
    required String speechText,
    required String languageCode,
  }) async {
    // If currently playing this alert, stop it
    if (state.playingAlertId == alertId) {
      await stopVoiceAlert();
      return;
    }

    // Stop any existing voice
    await stopVoiceAlert();

    state = state.copyWith(
      playingAlertId: () => alertId,
      isSynthesizing: true,
    );

    final sarvam = _sarvamService ?? SarvamService();
    String? base64Audio;
    String localizedText = speechText;

    try {
      if (languageCode != 'en') {
        localizedText = await sarvam.translate(
          text: speechText,
          targetLangCode: languageCode,
        );
      }

      base64Audio = await sarvam.synthesizeSpeech(
        text: localizedText,
        langCode: languageCode,
      );
    } catch (_) {
      // Fallback to simulated playback if API key absent / network failure
    }

    state = state.copyWith(isSynthesizing: false);

    if (base64Audio != null && base64Audio.isNotEmpty) {
      try {
        final bytes = base64Decode(base64Audio);
        _audioPlayer ??= AudioPlayer();
        await _audioPlayer!.stop();

        _audioPlayer!.onPlayerComplete.first.then((_) {
          if (state.playingAlertId == alertId) {
            state = state.copyWith(playingAlertId: () => null);
          }
        });

        await _audioPlayer!.play(BytesSource(Uint8List.fromList(bytes)));
        return;
      } catch (_) {
        // Fallback to timer simulation if audio device unavailable
      }
    }

    // Realistic voice playback simulation (approx 3.2s)
    _simulatedVoiceTimer?.cancel();
    _simulatedVoiceTimer = Timer(const Duration(milliseconds: 3200), () {
      if (state.playingAlertId == alertId) {
        state = state.copyWith(playingAlertId: () => null);
      }
    });
  }

  Future<void> stopVoiceAlert() async {
    _simulatedVoiceTimer?.cancel();
    _simulatedVoiceTimer = null;
    try {
      await _audioPlayer?.stop();
    } catch (_) {}
    state = state.copyWith(
      playingAlertId: () => null,
      isSynthesizing: false,
    );
  }
}

final alertsProvider =
    NotifierProvider<AlertsNotifier, AlertsState>(AlertsNotifier.new);
