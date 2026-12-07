import { playIndicVoiceAlert, stopIndicVoiceAlert } from './sarvamService';

// Web Audio API emergency alert tone and advisory chime generator

class SoundService {
  private audioCtx: AudioContext | null = null;

  private getContext(): AudioContext | null {
    if (typeof window === 'undefined') return null;
    if (!this.audioCtx) {
      const AudioContextClass = window.AudioContext || (window as any).webkitAudioContext;
      if (AudioContextClass) {
        this.audioCtx = new AudioContextClass();
      }
    }
    if (this.audioCtx && this.audioCtx.state === 'suspended') {
      this.audioCtx.resume();
    }
    return this.audioCtx;
  }

  /**
   * Plays a distinct dual-tone NDMA emergency broadcast alert chime
   */
  public playEmergencyAlert() {
    try {
      const ctx = this.getContext();
      if (!ctx) return;

      const now = ctx.currentTime;
      const osc1 = ctx.createOscillator();
      const osc2 = ctx.createOscillator();
      const gainNode = ctx.createGain();

      osc1.type = 'sawtooth';
      osc2.type = 'sine';

      // Alternating frequency (high-low warble siren)
      osc1.frequency.setValueAtTime(853, now);
      osc1.frequency.setValueAtTime(960, now + 0.15);
      osc1.frequency.setValueAtTime(853, now + 0.3);
      osc1.frequency.setValueAtTime(960, now + 0.45);

      osc2.frequency.setValueAtTime(440, now);
      osc2.frequency.setValueAtTime(554, now + 0.2);

      gainNode.gain.setValueAtTime(0.08, now);
      gainNode.gain.exponentialRampToValueAtTime(0.001, now + 0.65);

      osc1.connect(gainNode);
      osc2.connect(gainNode);
      gainNode.connect(ctx.destination);

      osc1.start(now);
      osc2.start(now);
      osc1.stop(now + 0.65);
      osc2.stop(now + 0.65);
    } catch (e) {
      console.warn('Audio synthesis disabled or blocked:', e);
    }
  }

  /**
   * Gentle UI confirmation chime for successfully filed reports or synced records
   */
  public playSuccessChime() {
    try {
      const ctx = this.getContext();
      if (!ctx) return;

      const now = ctx.currentTime;
      const osc = ctx.createOscillator();
      const gain = ctx.createGain();

      osc.type = 'triangle';
      osc.frequency.setValueAtTime(523.25, now); // C5
      osc.frequency.exponentialRampToValueAtTime(659.25, now + 0.12); // E5
      osc.frequency.exponentialRampToValueAtTime(783.99, now + 0.24); // G5

      gain.gain.setValueAtTime(0.05, now);
      gain.gain.exponentialRampToValueAtTime(0.001, now + 0.4);

      osc.connect(gain);
      gain.connect(ctx.destination);

      osc.start(now);
      osc.stop(now + 0.4);
    } catch (e) {
      console.warn('Audio synthesis not supported:', e);
    }
  }

  /**
   * Spoken emergency broadcast in the selected Indian language powered by Sarvam AI Bulbul TTS
   */
  public async playVoiceBroadcast(message: string, language: string) {
    this.playEmergencyAlert();
    setTimeout(() => {
      playIndicVoiceAlert(message, language);
    }, 450);
  }

  public stopVoiceBroadcast() {
    stopIndicVoiceAlert();
  }
}

export const soundService = new SoundService();

