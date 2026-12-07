/**
 * Sarvam AI - Advanced Indic Language & Neural Translation Service
 * Integrates Sarvam AI API for 11+ Indian languages (Translation & Bulbul TTS)
 * Powered by Mayura:v1 & Bulbul:v3
 */

export interface SarvamLanguageInfo {
  code: string;
  sarvamCode: string;
  name: string;
  nativeName: string;
  region: string;
}

export const SARVAM_SUPPORTED_LANGUAGES: SarvamLanguageInfo[] = [
  { code: 'en', sarvamCode: 'en-IN', name: 'English', nativeName: 'English', region: 'Pan-India' },
  { code: 'hi', sarvamCode: 'hi-IN', name: 'Hindi', nativeName: 'हिन्दी', region: 'North / Central India' },
  { code: 'ml', sarvamCode: 'ml-IN', name: 'Malayalam', nativeName: 'മലയാളം', region: 'Kerala & Western Ghats' },
  { code: 'ta', sarvamCode: 'ta-IN', name: 'Tamil', nativeName: 'தமிழ்', region: 'Tamil Nadu & Nilgiris' },
  { code: 'te', sarvamCode: 'te-IN', name: 'Telugu', nativeName: 'తెలుగు', region: 'Andhra Pradesh & Eastern Ghats' },
  { code: 'mr', sarvamCode: 'mr-IN', name: 'Marathi', nativeName: 'मराठी', region: 'Maharashtra & Western Ghats' },
  { code: 'bn', sarvamCode: 'bn-IN', name: 'Bengali', nativeName: 'বাংলা', region: 'West Bengal & North-East' },
  { code: 'kn', sarvamCode: 'kn-IN', name: 'Kannada', nativeName: 'ಕನ್ನಡ', region: 'Karnataka & Western Ghats' },
  { code: 'gu', sarvamCode: 'gu-IN', name: 'Gujarati', nativeName: 'ગુજરાતી', region: 'Gujarat & Western Coast' },
  { code: 'pa', sarvamCode: 'pa-IN', name: 'Punjabi', nativeName: 'ਪੰਜਾਬੀ', region: 'Punjab & Western Himalayas' },
  { code: 'or', sarvamCode: 'od-IN', name: 'Odia', nativeName: 'ଓଡ଼ିଆ', region: 'Odisha & Eastern Ghats' },
];

export const SARVAM_LANG_MAP: Record<string, SarvamLanguageInfo> = Object.fromEntries(
  SARVAM_SUPPORTED_LANGUAGES.map(lang => [lang.code, lang])
);

// Fallback API Key
const DEFAULT_SARVAM_API_KEY = 'sk_cr6cn8m8_236crdGsmAIUQrzFE9G96nz2';

export function getSarvamApiKey(): string {
  return import.meta.env.VITE_SARVAM_API_KEY || DEFAULT_SARVAM_API_KEY;
}

// In-Memory & LocalStorage Translation Cache
const CACHE_STORAGE_KEY = 'bharat_lens_sarvam_translations_v1';
const memoryCache = new Map<string, string>();

// Initialize memory cache from localStorage
try {
  const saved = localStorage.getItem(CACHE_STORAGE_KEY);
  if (saved) {
    const parsed = JSON.parse(saved);
    Object.entries(parsed).forEach(([k, v]) => memoryCache.set(k, v as string));
  }
} catch {
  // Graceful ignore
}

function saveToCache(key: string, value: string) {
  memoryCache.set(key, value);
  try {
    const obj = Object.fromEntries(memoryCache.entries());
    localStorage.setItem(CACHE_STORAGE_KEY, JSON.stringify(obj));
  } catch {
    // LocalStorage quota fallback
  }
}

/**
 * Translates text into target Indian language using Sarvam AI Mayura Translation Engine
 */
export async function translateWithSarvam(
  text: string, 
  targetLangCode: string, 
  sourceLangCode = 'en-IN'
): Promise<string> {
  if (!text || !text.trim()) return text;
  
  const targetInfo = SARVAM_LANG_MAP[targetLangCode];
  if (!targetInfo || targetInfo.code === 'en') {
    return text;
  }

  const targetSarvamCode = targetInfo.sarvamCode;
  const cacheKey = `${targetSarvamCode}:${text.trim()}`;

  // Check cache (instant 0ms)
  if (memoryCache.has(cacheKey)) {
    return memoryCache.get(cacheKey)!;
  }

  const apiKey = getSarvamApiKey();
  if (!apiKey) return text;

  try {
    const response = await fetch('https://api.sarvam.ai/translate', {
      method: 'POST',
      headers: {
        'api-subscription-key': apiKey,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        input: text.trim(),
        source_language_code: sourceLangCode,
        target_language_code: targetSarvamCode,
        model: 'mayura:v1'
      })
    });

    if (!response.ok) {
      console.warn(`Sarvam AI translation warning [${response.status}]:`, await response.text());
      return text;
    }

    const data = await response.json();
    if (data && data.translated_text) {
      const translated = data.translated_text;
      saveToCache(cacheKey, translated);
      return translated;
    }

    return text;
  } catch (error) {
    console.error('Sarvam AI translation error:', error);
    return text;
  }
}

/**
 * Batch translation of multiple strings
 */
export async function translateBatchWithSarvam(
  texts: string[], 
  targetLangCode: string
): Promise<string[]> {
  return Promise.all(texts.map(t => translateWithSarvam(t, targetLangCode)));
}

/**
 * Synthesizes natural Indic human speech using Sarvam Bulbul:v3 TTS
 * Returns base64 audio data URI or null if failed
 */
export async function synthesizeIndicSpeech(
  text: string, 
  langCode: string, 
  speaker = 'aditya'
): Promise<string | null> {
  const targetInfo = SARVAM_LANG_MAP[langCode] || SARVAM_LANG_MAP['hi'];
  const sarvamCode = targetInfo.sarvamCode;
  const apiKey = getSarvamApiKey();

  if (!apiKey || !text) return null;

  try {
    const response = await fetch('https://api.sarvam.ai/text-to-speech', {
      method: 'POST',
      headers: {
        'api-subscription-key': apiKey,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        text: text.slice(0, 450), // Safe TTS length
        language_code: sarvamCode,
        speaker: speaker,
        model: 'bulbul:v3'
      })
    });

    if (!response.ok) {
      console.warn('Sarvam TTS error:', await response.text());
      return null;
    }

    const data = await response.json();
    if (data && data.audios && data.audios.length > 0) {
      return `data:audio/wav;base64,${data.audios[0]}`;
    }
    return null;
  } catch (err) {
    console.error('Sarvam TTS synthesis error:', err);
    return null;
  }
}

/**
 * Plays an emergency spoken audio alert in the chosen Indian language
 */
let currentAudioInstance: HTMLAudioElement | null = null;

export async function playIndicVoiceAlert(
  message: string, 
  langCode: string,
  onEnd?: () => void
): Promise<boolean> {
  try {
    // If English, translate emergency text to the Indian language first
    let localizedText = message;
    if (langCode !== 'en') {
      localizedText = await translateWithSarvam(message, langCode);
    }

    const audioUri = await synthesizeIndicSpeech(localizedText, langCode);
    if (audioUri) {
      if (currentAudioInstance) {
        currentAudioInstance.pause();
        currentAudioInstance = null;
      }
      currentAudioInstance = new Audio(audioUri);
      currentAudioInstance.volume = 0.9;
      if (onEnd) {
        currentAudioInstance.onended = () => {
          onEnd();
          currentAudioInstance = null;
        };
        currentAudioInstance.onerror = () => {
          onEnd();
          currentAudioInstance = null;
        };
      }
      await currentAudioInstance.play();
      return true;
    }
    if (onEnd) onEnd();
    return false;
  } catch (e) {
    console.warn('Indic voice alert play error:', e);
    if (onEnd) onEnd();
    return false;
  }
}

export function stopIndicVoiceAlert(): void {
  if (currentAudioInstance) {
    currentAudioInstance.pause();
    currentAudioInstance = null;
  }
}
