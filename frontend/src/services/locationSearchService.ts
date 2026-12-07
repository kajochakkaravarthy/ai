// Pan-India Location Search & Geocoding Service (Google Maps + GSI Stations + Nominatim Fallback)
import { riskLocations, type LocationData } from '../data/mockData';

export interface SearchLocationResult {
  id: string;
  title: string;
  subtitle: string;
  lat: number;
  lng: number;
  isMonitoredStation: boolean;
  stationData?: LocationData;
  source: 'monitored_station' | 'google_geocoder' | 'osm_geocoder';
}

export const POPULAR_PINPOINTS: SearchLocationResult[] = [
  {
    id: 'IND-WG-008',
    title: 'Ooty & Nilgiris Ghats',
    subtitle: 'Tamil Nadu • Western Ghats • NH-181',
    lat: 11.4102,
    lng: 76.6950,
    isMonitoredStation: true,
    stationData: riskLocations.find(l => l.id === 'IND-WG-008'),
    source: 'monitored_station'
  },
  {
    id: 'IND-WG-001',
    title: 'Wayanad (Chooralmala / Meppadi)',
    subtitle: 'Kerala • Western Ghats • High Critical Zone',
    lat: 11.5543,
    lng: 76.1340,
    isMonitoredStation: true,
    stationData: riskLocations.find(l => l.id === 'IND-WG-001'),
    source: 'monitored_station'
  },
  {
    id: 'IND-WG-002',
    title: 'Munnar (Gap Road / Idukki)',
    subtitle: 'Kerala • Western Ghats • NH-85',
    lat: 10.0889,
    lng: 77.0595,
    isMonitoredStation: true,
    stationData: riskLocations.find(l => l.id === 'IND-WG-002'),
    source: 'monitored_station'
  },
  {
    id: 'IND-WH-001',
    title: 'Joshimath (Chamoli)',
    subtitle: 'Uttarakhand • Western Himalayas • NH-07',
    lat: 30.5526,
    lng: 79.5630,
    isMonitoredStation: true,
    stationData: riskLocations.find(l => l.id === 'IND-WH-001'),
    source: 'monitored_station'
  },
  {
    id: 'IND-WH-003',
    title: 'Shimla (Dhalli / Sanjauli Ridge)',
    subtitle: 'Himachal Pradesh • Western Himalayas • NH-05',
    lat: 31.1048,
    lng: 77.1734,
    isMonitoredStation: true,
    stationData: riskLocations.find(l => l.id === 'IND-WH-003'),
    source: 'monitored_station'
  },
  {
    id: 'IND-WH-002',
    title: 'Kedarnath / Rudraprayag',
    subtitle: 'Uttarakhand • Western Himalayas • NH-107',
    lat: 30.7346,
    lng: 79.0669,
    isMonitoredStation: true,
    stationData: riskLocations.find(l => l.id === 'IND-WH-002'),
    source: 'monitored_station'
  }
];

/**
 * Searches local monitored risk stations first (instant, 0ms latency)
 */
export function searchMonitoredStations(query: string): SearchLocationResult[] {
  const q = query.trim().toLowerCase();
  if (!q) return [];

  return riskLocations
    .filter(loc => {
      const matchName = loc.name.toLowerCase().includes(q);
      const matchState = loc.state.toLowerCase().includes(q);
      const matchRegion = loc.region.toLowerCase().includes(q);
      const matchCorridor = loc.criticalCorridor ? loc.criticalCorridor.toLowerCase().includes(q) : false;
      
      // Also match aliases like ooty -> nilgiris
      const isOoty = (q.includes('ooty') || q.includes('udhaga')) && loc.name.toLowerCase().includes('nilgiri');
      const isCoonoor = q.includes('coonoor') && loc.name.toLowerCase().includes('nilgiri');

      return matchName || matchState || matchRegion || matchCorridor || isOoty || isCoonoor;
    })
    .map(loc => ({
      id: loc.id,
      title: loc.name,
      subtitle: `${loc.state} • ${loc.region} • ${loc.riskLevel} Risk (${loc.riskScore}%)`,
      lat: loc.lat,
      lng: loc.lng,
      isMonitoredStation: true,
      stationData: loc,
      source: 'monitored_station'
    }));
}

let googleGeocodingDisabled = false;

/**
 * Client-side Google Maps Geocoder search
 */
async function searchGoogleGeocoder(query: string): Promise<SearchLocationResult[]> {
  if (googleGeocodingDisabled || typeof window === 'undefined' || !(window as any).google?.maps?.Geocoder) {
    return [];
  }

  return new Promise((resolve) => {
    try {
      const geocoder = new (window as any).google.maps.Geocoder();
      geocoder.geocode(
        { 
          address: query,
          componentRestrictions: { country: 'IN' }
        },
        (results: any[], status: string) => {
          if (status === 'OK' && results && results.length > 0) {
            const mapped: SearchLocationResult[] = results.slice(0, 4).map((res, idx) => ({
              id: `gmap-${idx}-${res.place_id || Date.now()}`,
              title: res.formatted_address.split(',')[0] || res.formatted_address,
              subtitle: res.formatted_address,
              lat: res.geometry.location.lat(),
              lng: res.geometry.location.lng(),
              isMonitoredStation: false,
              source: 'google_geocoder'
            }));
            resolve(mapped);
          } else {
            if (status === 'REQUEST_DENIED') {
              // Billing not enabled on Google Cloud project; smoothly switch to Nominatim fallback
              googleGeocodingDisabled = true;
            }
            resolve([]);
          }
        }
      );
    } catch {
      resolve([]);
    }
  });
}

/**
 * OpenStreetMap Nominatim Geocoding fallback for 100% reliability across India
 */
async function searchNominatimGeocoder(query: string): Promise<SearchLocationResult[]> {
  try {
    const url = `https://nominatim.openstreetmap.org/search?format=json&countrycodes=in&limit=4&q=${encodeURIComponent(query)}`;
    const res = await fetch(url, {
      headers: {
        'Accept-Language': 'en'
      }
    });
    if (!res.ok) return [];
    const data = await res.json();
    return data.map((item: any) => {
      const parts = (item.display_name || '').split(',');
      const title = parts[0] || query;
      const subtitle = parts.slice(1, 4).join(',').trim() || 'India';
      return {
        id: `osm-${item.place_id}`,
        title,
        subtitle,
        lat: parseFloat(item.lat),
        lng: parseFloat(item.lon),
        isMonitoredStation: false,
        source: 'osm_geocoder'
      };
    });
  } catch {
    return [];
  }
}

/**
 * Unified Search: Combines Monitored Stations + Google Maps Geocoder + OSM fallback
 */
export async function searchAllLocations(query: string): Promise<SearchLocationResult[]> {
  const clean = query.trim();
  if (!clean) return [];

  // 1. Station matches (instant)
  const stationResults = searchMonitoredStations(clean);

  // If query is short, return station matches
  if (clean.length < 3) {
    return stationResults;
  }

  // 2. Perform online geocoding in parallel
  const [googleResults, osmResults] = await Promise.all([
    searchGoogleGeocoder(clean),
    searchNominatimGeocoder(clean)
  ]);

  const externalResults = googleResults.length > 0 ? googleResults : osmResults;

  // Deduplicate results based on close proximity (< 10km) to stations
  const filteredExternal = externalResults.filter(ext => {
    return !stationResults.some(st => {
      const dLat = Math.abs(st.lat - ext.lat);
      const dLng = Math.abs(st.lng - ext.lng);
      return dLat < 0.08 && dLng < 0.08;
    });
  });

  return [...stationResults, ...filteredExternal].slice(0, 8);
}
