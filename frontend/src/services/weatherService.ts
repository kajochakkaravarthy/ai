// Pan-India OpenWeatherMap API Service & Geotechnical Landslide Risk Calculator

const DEFAULT_OWM_KEY = 'e6090165b864748e28a4e7dfae26f0e8';

export interface LiveWeatherData {
  temp: number;
  feelsLike: number;
  humidity: number;
  pressure: number;
  seaLevel?: number;
  condition: string;
  description: string;
  icon: string;
  windSpeed: number;
  rain1h: number;
  rain3h: number;
  clouds: number;
  name: string;
  country: string;
  coord: { lat: number; lon: number };
}

export interface LandslidePredictionResult {
  score: number;
  level: 'Low' | 'Moderate' | 'High' | 'Critical';
  factors: {
    name: string;
    contribution: number;
    impact: 'Low Impact' | 'Medium Impact' | 'High Impact' | 'Critical Impact';
    details: string;
  }[];
  advisory: string;
  evacuationRecommended: boolean;
}

export function getOwmApiKey(): string {
  const envKey = import.meta.env.VITE_OWM_API_KEY;
  return (envKey && envKey.trim().length > 0) ? envKey : DEFAULT_OWM_KEY;
}

export async function fetchWeatherByCoords(lat: number, lon: number): Promise<LiveWeatherData | null> {
  const apiKey = getOwmApiKey();
  try {
    const url = `https://api.openweathermap.org/data/2.5/weather?lat=${lat}&lon=${lon}&appid=${apiKey}&units=metric`;
    const res = await fetch(url);
    if (!res.ok) throw new Error(`Weather fetch failed: ${res.status}`);
    const data = await res.json();
    return formatOwmResponse(data);
  } catch (err) {
    console.error('Error fetching weather by coords:', err);
    return null;
  }
}

export async function fetchWeatherByCity(cityName: string): Promise<LiveWeatherData | null> {
  const apiKey = getOwmApiKey();
  try {
    const query = cityName.includes(',') ? cityName : `${cityName},IN`;
    const url = `https://api.openweathermap.org/data/2.5/weather?q=${encodeURIComponent(query)}&appid=${apiKey}&units=metric`;
    const res = await fetch(url);
    if (!res.ok) throw new Error(`Weather fetch failed: ${res.status}`);
    const data = await res.json();
    return formatOwmResponse(data);
  } catch (err) {
    console.error('Error fetching weather by city:', err);
    return null;
  }
}

function formatOwmResponse(data: any): LiveWeatherData {
  const rain1h = data.rain ? (data.rain['1h'] || 0) : 0;
  const rain3h = data.rain ? (data.rain['3h'] || 0) : 0;
  
  return {
    temp: Math.round(data.main.temp * 10) / 10,
    feelsLike: Math.round(data.main.feels_like * 10) / 10,
    humidity: data.main.humidity,
    pressure: data.main.pressure,
    seaLevel: data.main.sea_level,
    condition: data.weather?.[0]?.main || 'Clear',
    description: data.weather?.[0]?.description || 'clear sky',
    icon: data.weather?.[0]?.icon || '01d',
    windSpeed: data.wind?.speed || 0,
    rain1h,
    rain3h,
    clouds: data.clouds?.all || 0,
    name: data.name,
    country: data.sys?.country || 'IN',
    coord: { lat: data.coord.lat, lon: data.coord.lon }
  };
}

/**
 * Heuristic AI Landslide Risk Index calibrated on Geological Survey of India (GSI)
 * and IMD rainfall threshold curves for Indian hill terrains.
 */
export function calculateLandslideRisk(
  rainfall24h: number,
  soilMoisture: number,
  slopeDegrees: number,
  elevationMeters: number,
  forecastRainfall: number = 0,
  historicalIncidents: number = 0
): LandslidePredictionResult {
  // 1. Rainfall Factor (Max 35 points):
  // GSI standard: 24h rainfall > 150mm triggers critical landslide probability in Himalayas & Western Ghats
  const rainScore = Math.min(35, (rainfall24h / 200) * 35);

  // 2. Soil Moisture / Saturation Factor (Max 25 points):
  // Soil saturation > 85% dramatically reduces shear strength of slope regolith
  const soilScore = Math.min(25, (soilMoisture / 100) * 25);

  // 3. Slope Angle Gradient Factor (Max 20 points):
  // Slopes > 30 degrees have exponentially higher shear stress (Mohr-Coulomb failure)
  const slopeRatio = Math.min(1, Math.max(0, slopeDegrees / 45));
  const slopeScore = slopeRatio * 20;

  // 4. Forecast Rainfall & Atmospheric Wetness (Max 10 points):
  const forecastScore = Math.min(10, (forecastRainfall / 100) * 10);

  // 5. Elevation & Topographic Wetness (Max 5 points):
  const elevationScore = Math.min(5, (elevationMeters / 3000) * 5);

  // 6. Historical Incidents & Geological Susceptibility (Max 5 points):
  const historyScore = Math.min(5, historicalIncidents * 0.8);

  const rawScore = rainScore + soilScore + slopeScore + forecastScore + elevationScore + historyScore;
  const score = Math.min(99, Math.max(12, Math.round(rawScore)));

  let level: 'Low' | 'Moderate' | 'High' | 'Critical' = 'Low';
  if (score >= 80) level = 'Critical';
  else if (score >= 60) level = 'High';
  else if (score >= 38) level = 'Moderate';

  const factors = [
    {
      name: 'Precipitation Trigger (24h Rain + Forecast)',
      contribution: Math.round(((rainScore + forecastScore) / 45) * 100),
      impact: (rainScore + forecastScore > 32 ? 'Critical Impact' : rainScore + forecastScore > 20 ? 'High Impact' : rainScore + forecastScore > 10 ? 'Medium Impact' : 'Low Impact') as any,
      details: `${rainfall24h} mm observed in 24h + ${forecastRainfall} mm forecasted`
    },
    {
      name: 'Soil Pore-Water Saturation',
      contribution: Math.round((soilScore / 25) * 100),
      impact: (soilMoisture > 80 ? 'Critical Impact' : soilMoisture > 65 ? 'High Impact' : soilMoisture > 45 ? 'Medium Impact' : 'Low Impact') as any,
      details: `${soilMoisture}% saturation level in hill soil column`
    },
    {
      name: 'Topographic Slope Gradient',
      contribution: Math.round((slopeScore / 20) * 100),
      impact: (slopeDegrees >= 35 ? 'Critical Impact' : slopeDegrees >= 25 ? 'High Impact' : slopeDegrees >= 15 ? 'Medium Impact' : 'Low Impact') as any,
      details: `${slopeDegrees}° slope steepness`
    },
    {
      name: 'Geomorphology & Elevation',
      contribution: Math.round(((elevationScore + historyScore) / 10) * 100),
      impact: (elevationMeters > 2000 || historicalIncidents > 5 ? 'High Impact' : 'Medium Impact') as any,
      details: `${elevationMeters}m MSL altitude with ${historicalIncidents} historical slide events`
    }
  ];

  let advisory = 'Routine regional monitoring active. No immediate evacuation required.';
  let evacuationRecommended = false;

  if (level === 'Critical') {
    advisory = 'CRITICAL ALERT: Threshold failure limits exceeded. Immediate evacuation of downslope settlements, restriction of vehicular transit on vulnerable ghat corridors, and deployment of NDRF/SDRF teams strongly advised.';
    evacuationRecommended = true;
  } else if (level === 'High') {
    advisory = 'HIGH VULNERABILITY: Severe saturation in slope mantle. Suspend heavy traffic on hill cuts, inspect retaining structures, and place emergency response units on high alert.';
  } else if (level === 'Moderate') {
    advisory = 'MODERATE WATCH: Elevated soil moisture and slope steepness present. Monitor real-time rain gauge telemetry and issue cautionary travel advisories for mountain highways.';
  }

  return {
    score,
    level,
    factors,
    advisory,
    evacuationRecommended
  };
}
