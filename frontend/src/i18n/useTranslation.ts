import React, { useState, useEffect } from 'react';
import { useStore } from '../store/useStore';
import { translations, LANGUAGES } from './translations';
import { translateWithSarvam, playIndicVoiceAlert, SARVAM_LANG_MAP } from '../services/sarvamService';

// Global subscriber set to trigger updates across all active components when dynamic translations resolve
const subscribers = new Set<() => void>();
const inFlightRequests = new Set<string>();

export function useTranslation() {
  const language = useStore((state) => state.language) || 'en';
  const [, setTick] = useState(0);

  useEffect(() => {
    const rerender = () => setTick(t => t + 1);
    subscribers.add(rerender);
    return () => {
      subscribers.delete(rerender);
    };
  }, []);

  const t = (keyOrText: string, defaultText?: string): string => {
    if (!keyOrText) return '';
    
    // In English, immediately return defaultText or keyOrText
    if (language === 'en') {
      return defaultText || keyOrText;
    }

    const langDict = (translations as any)[language];

    // 1. Direct dictionary match by key
    if (langDict && langDict[keyOrText]) {
      return langDict[keyOrText];
    }

    // 2. Direct dictionary match by defaultText
    if (defaultText && langDict && langDict[defaultText]) {
      return langDict[defaultText];
    }

    // 3. Fallback to English dictionary if key matches
    const textToTranslate = defaultText || keyOrText;

    // 4. Check Sarvam cache (memory + localStorage)
    const targetInfo = SARVAM_LANG_MAP[language];
    const sarvamCode = targetInfo ? targetInfo.sarvamCode : `${language}-IN`;
    const cacheKey = `${sarvamCode}:${textToTranslate.trim()}`;

    try {
      const stored = localStorage.getItem('bharat_lens_sarvam_translations_v1');
      if (stored) {
        const parsed = JSON.parse(stored);
        if (parsed[cacheKey]) {
          return parsed[cacheKey];
        }
      }
    } catch {
      // LocalStorage access fallback
    }

    // 5. If not cached and text has words, schedule background neural translation
    if (textToTranslate.trim().length > 1 && !inFlightRequests.has(cacheKey)) {
      inFlightRequests.add(cacheKey);
      translateWithSarvam(textToTranslate, language)
        .then(translated => {
          inFlightRequests.delete(cacheKey);
          if (translated && translated !== textToTranslate) {
            subscribers.forEach(cb => cb());
          }
        })
        .catch(() => {
          inFlightRequests.delete(cacheKey);
        });
    }

    return textToTranslate;
  };

  const translateDynamic = async (text: string): Promise<string> => {
    return translateWithSarvam(text, language);
  };

  const speak = async (text: string, onEnd?: () => void) => {
    return playIndicVoiceAlert(text, language, onEnd);
  };

  const currentLanguageInfo = LANGUAGES.find(l => l.code === language) || LANGUAGES[0];

  return { t, language, translateDynamic, speak, currentLanguageInfo };
}

/**
 * Universal inline translation component: <T>Any English Text</T>
 */
export function T({ children }: { children: React.ReactNode }) {
  const { t } = useTranslation();
  if (typeof children === 'string') {
    return React.createElement(React.Fragment, null, t(children));
  }
  return React.createElement(React.Fragment, null, children);
}
