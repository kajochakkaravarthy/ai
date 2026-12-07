import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';

/// SoundService generates synthesized emergency warning warbles and confirmation
/// chimes as in-memory PCM WAV audio without relying on external asset files.
/// Matches behavior of frontend/src/services/soundService.ts.
class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  /// Can be set to false in test environments to bypass platform channel calls
  static bool isAudioEnabled = true;

  AudioPlayer? _player;

  AudioPlayer get _audioPlayer {
    _player ??= AudioPlayer();
    return _player!;
  }

  /// Synthesizes and plays a dual-tone NDMA emergency warble siren
  /// (853Hz / 960Hz alternating tone with 440Hz base).
  Future<void> playEmergencyAlert() async {
    if (!isAudioEnabled) return;
    try {
      final wavBytes = _generateEmergencySirenWav();
      await _audioPlayer.stop();
      await _audioPlayer.play(BytesSource(wavBytes));
    } catch (_) {
      // Audio playback silently guarded in headless or restricted test runners
    }
  }

  /// Synthesizes and plays a rising triad confirmation chime (C5 -> E5 -> G5).
  Future<void> playSuccessChime() async {
    if (!isAudioEnabled) return;
    try {
      final wavBytes = _generateSuccessChimeWav();
      await _audioPlayer.stop();
      await _audioPlayer.play(BytesSource(wavBytes));
    } catch (_) {
      // Audio playback silently guarded in headless or restricted test runners
    }
  }

  /// Stops any actively playing tone.
  Future<void> stop() async {
    try {
      await _player?.stop();
    } catch (_) {}
  }

  void dispose() {
    _player?.dispose();
    _player = null;
  }

  // --- WAV Generation Utilities ---

  static Uint8List _generateEmergencySirenWav() {
    const sampleRate = 44100;
    const durationSec = 0.65;
    final totalSamples = (sampleRate * durationSec).toInt();
    final pcmData = Int16List(totalSamples);

    for (int i = 0; i < totalSamples; i++) {
      final t = i / sampleRate;

      // Frequency alternation: 853Hz for [0, 0.15) and [0.3, 0.45), 960Hz elsewhere
      final double freq1;
      if (t < 0.15 || (t >= 0.3 && t < 0.45)) {
        freq1 = 853.0;
      } else {
        freq1 = 960.0;
      }

      final freq2 = t < 0.2 ? 440.0 : 554.0;

      // Exponential decay envelope
      final envelope = exp(-3.5 * t);

      final sample1 = sin(2 * pi * freq1 * t);
      final sample2 = sin(2 * pi * freq2 * t);
      final mixed = (sample1 * 0.6 + sample2 * 0.4) * envelope;

      pcmData[i] = (mixed * 16000).clamp(-32768, 32767).toInt();
    }

    return _encodePcmToWav(pcmData, sampleRate);
  }

  static Uint8List _generateSuccessChimeWav() {
    const sampleRate = 44100;
    const durationSec = 0.38;
    final totalSamples = (sampleRate * durationSec).toInt();
    final pcmData = Int16List(totalSamples);

    for (int i = 0; i < totalSamples; i++) {
      final t = i / sampleRate;

      // Triad: C5 (523.25Hz), E5 (659.25Hz), G5 (783.99Hz)
      final double freq;
      if (t < 0.12) {
        freq = 523.25;
      } else if (t < 0.24) {
        freq = 659.25;
      } else {
        freq = 783.99;
      }

      final envelope = exp(-4.0 * (t % 0.12));
      final sample = sin(2 * pi * freq * t) * envelope;

      pcmData[i] = (sample * 14000).clamp(-32768, 32767).toInt();
    }

    return _encodePcmToWav(pcmData, sampleRate);
  }

  static Uint8List _encodePcmToWav(Int16List pcmData, int sampleRate) {
    final byteDataLength = pcmData.length * 2;
    final buffer = ByteData(44 + byteDataLength);

    // RIFF Header
    buffer.setUint8(0, 0x52); // 'R'
    buffer.setUint8(1, 0x49); // 'I'
    buffer.setUint8(2, 0x46); // 'F'
    buffer.setUint8(3, 0x46); // 'F'
    buffer.setUint32(4, 36 + byteDataLength, Endian.little);
    buffer.setUint8(8, 0x57);  // 'W'
    buffer.setUint8(9, 0x41);  // 'A'
    buffer.setUint8(10, 0x56); // 'V'
    buffer.setUint8(11, 0x45); // 'E'

    // fmt subchunk
    buffer.setUint8(12, 0x66); // 'f'
    buffer.setUint8(13, 0x6D); // 'm'
    buffer.setUint8(14, 0x74); // 't'
    buffer.setUint8(15, 0x20); // ' '
    buffer.setUint32(16, 16, Endian.little); // Subchunk1Size (16 for PCM)
    buffer.setUint16(20, 1, Endian.little);  // AudioFormat (1 = PCM)
    buffer.setUint16(22, 1, Endian.little);  // NumChannels (1 = Mono)
    buffer.setUint32(24, sampleRate, Endian.little); // SampleRate
    buffer.setUint32(28, sampleRate * 2, Endian.little); // ByteRate
    buffer.setUint16(32, 2, Endian.little);  // BlockAlign
    buffer.setUint16(34, 16, Endian.little); // BitsPerSample

    // data subchunk
    buffer.setUint8(36, 0x64); // 'd'
    buffer.setUint8(37, 0x61); // 'a'
    buffer.setUint8(38, 0x74); // 't'
    buffer.setUint8(39, 0x61); // 'a'
    buffer.setUint32(40, byteDataLength, Endian.little);

    int offset = 44;
    for (int i = 0; i < pcmData.length; i++) {
      buffer.setInt16(offset, pcmData[i], Endian.little);
      offset += 2;
    }

    return buffer.buffer.asUint8List();
  }
}

final soundService = SoundService();
