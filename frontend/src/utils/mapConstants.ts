import { type LocationData } from '../data/mockData';

export const REGION_PRESETS: Record<string, { center: [number, number]; zoom: number; shortLabel: string; label: string }> = {
  'All India': { center: [22.5937, 78.9629], zoom: 5, shortLabel: '🇮🇳 All India', label: '🇮🇳 Pan-India' },
  'Western Himalayas': { center: [31.5404, 77.5758], zoom: 7, shortLabel: '🏔️ Himalayas', label: '🏔️ Western Himalayas' },
  'North-East': { center: [25.8000, 92.5000], zoom: 7, shortLabel: '🌲 North-East', label: '🌲 North-East' },
  'Western Ghats': { center: [14.0000, 75.5000], zoom: 7, shortLabel: '🌊 W-Ghats', label: '🌊 Western Ghats' },
  'Eastern Ghats': { center: [18.5000, 82.8000], zoom: 7, shortLabel: '⛰️ E-Ghats', label: '⛰️ Eastern Ghats' },
};

// Weather condition resolver for every marked location across India
export function getLocationWeatherCondition(loc: LocationData, liveCondition?: string): string {
  if (liveCondition && ['Rain', 'Drizzle', 'Thunderstorm', 'Snow'].some(c => liveCondition.includes(c))) {
    return liveCondition;
  }
  if (loc.elevation >= 3200 && loc.region === 'Western Himalayas') {
    return 'Snow';
  }
  if (loc.riskLevel === 'Critical' || loc.rainfall24h >= 140) {
    return 'Thunderstorm';
  }
  if (loc.riskLevel === 'High' || loc.rainfall24h >= 75) {
    return 'Heavy Rain';
  }
  if (loc.riskLevel === 'Moderate' || loc.rainfall24h >= 30) {
    return 'Rain';
  }
  return 'Drizzle';
}
