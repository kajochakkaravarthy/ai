import React, { useState, useCallback, useEffect } from 'react';
import { GoogleMap, useJsApiLoader, MarkerF, InfoWindow, OverlayView } from '@react-google-maps/api';
import { MapContainer, TileLayer, Marker, useMap, useMapEvents } from 'react-leaflet';
import L from 'leaflet';
import { WeatherAnimationOverlay } from './WeatherAnimationOverlay';
import { riskLocations, type LocationData } from '../data/mockData';
import { fetchWeatherByCoords, getOwmApiKey, calculateLandslideRisk } from '../services/weatherService';
import { 
  Layers, CloudRain, Wind, Cloud, Compass, Navigation, 
  Sparkles, RefreshCw, X, ChevronDown, Mountain, CloudLightning
} from 'lucide-react';
import clsx from 'clsx';
import { useTranslation } from '../i18n/useTranslation';
import { REGION_PRESETS, getLocationWeatherCondition } from '../utils/mapConstants';

const containerStyle = {
  width: '100%',
  height: '100%'
};

const getRiskColor = (level: string) => {
  switch (level) {
    case 'Critical': return '#ef4444'; // red-500
    case 'High': return '#f97316';     // orange-500
    case 'Moderate': return '#eab308'; // yellow-500
    case 'Low': return '#22c55e';      // green-500
    default: return '#3b82f6';
  }
};

// Custom Leaflet DivIcon for glowing futuristic risk markers
const createLeafletIcon = (level: string, isSelected: boolean = false) => {
  const color = getRiskColor(level);
  return L.divIcon({
    className: 'custom-landslide-pin',
    html: `
      <div style="position: relative; width: 22px; height: 22px; display: flex; align-items: center; justify-content: center;">
        <span style="position: absolute; width: ${isSelected ? '28px' : '20px'}; height: ${isSelected ? '28px' : '20px'}; border-radius: 50%; background-color: ${color}; opacity: 0.35; animation: ping 2s cubic-bezier(0, 0, 0.2, 1) infinite;"></span>
        <span style="width: ${isSelected ? '16px' : '12px'}; height: ${isSelected ? '16px' : '12px'}; border-radius: 50%; background-color: ${color}; border: 2px solid #ffffff; box-shadow: 0 0 8px rgba(0,0,0,0.4);"></span>
      </div>
    `,
    iconSize: [22, 22],
    iconAnchor: [11, 11]
  });
};

export interface PinpointTarget {
  lat: number;
  lng: number;
  title: string;
  subtitle?: string;
  isStation?: boolean;
  stationData?: LocationData;
}

// Custom Leaflet DivIcon for pinpointed target
const createPinpointLeafletIcon = (title: string) => {
  return L.divIcon({
    className: 'custom-pinpoint-marker',
    html: `
      <div style="position: relative; transform: translate(-50%, -100%); display: flex; flex-direction: column; align-items: center; pointer-events: none;">
        <div style="background: rgba(15, 23, 42, 0.95); backdrop-filter: blur(8px); border: 1.5px solid #ef4444; color: white; padding: 4px 10px; border-radius: 10px; font-size: 11px; font-weight: 700; white-space: nowrap; box-shadow: 0 4px 15px rgba(0,0,0,0.5); display: flex; align-items: center; gap: 5px; margin-bottom: 4px;">
          <span style="display: inline-block; width: 6px; height: 6px; border-radius: 50%; background: #ef4444;"></span>
          <span>📍 ${title}</span>
        </div>
        <div style="position: relative; width: 26px; height: 26px; display: flex; align-items: center; justify-content: center;">
          <span style="position: absolute; width: 26px; height: 26px; border-radius: 50%; background-color: #ef4444; opacity: 0.4; animation: ping 1.5s cubic-bezier(0, 0, 0.2, 1) infinite;"></span>
          <span style="width: 14px; height: 14px; border-radius: 50%; background-color: #ef4444; border: 2.5px solid #ffffff; box-shadow: 0 0 10px rgba(239,68,68,0.9);"></span>
        </div>
      </div>
    `,
    iconSize: [30, 40],
    iconAnchor: [15, 40]
  });
};

// Leaflet DivIcon for live animated weather particles
const createWeatherLeafletIcon = (condition: string) => {
  const isSnowing = condition.includes('Snow');
  const isThunderstorm = condition.includes('Thunderstorm');

  const dropsHtml = isSnowing
    ? `
      <div style="position: absolute; inset: 0; pointer-events: none;">
        <span class="weather-flake" style="left:18%; top:2px; animation-delay:0.1s;"></span>
        <span class="weather-flake" style="left:38%; top:-4px; animation-delay:0.4s;"></span>
        <span class="weather-flake" style="left:58%; top:1px; animation-delay:0.2s;"></span>
        <span class="weather-flake" style="left:78%; top:-5px; animation-delay:0.5s;"></span>
        <span class="weather-flake" style="left:28%; top:4px; animation-delay:0.3s;"></span>
        <span class="weather-flake" style="left:68%; top:-2px; animation-delay:0.6s;"></span>
      </div>
    `
    : `
      <div style="position: absolute; inset: 0; pointer-events: none;" class="${isThunderstorm ? 'weather-lightning' : ''}">
        <span class="weather-drop" style="left:16%; top:2px; animation-delay:0.1s; animation-duration:0.48s;"></span>
        <span class="weather-drop" style="left:34%; top:-4px; animation-delay:0.32s; animation-duration:0.52s;"></span>
        <span class="weather-drop" style="left:50%; top:0px; animation-delay:0.05s; animation-duration:0.44s;"></span>
        <span class="weather-drop" style="left:68%; top:-6px; animation-delay:0.22s; animation-duration:0.54s;"></span>
        <span class="weather-drop" style="left:84%; top:2px; animation-delay:0.4s; animation-duration:0.46s;"></span>
        <span class="weather-drop" style="left:26%; top:-2px; animation-delay:0.15s; animation-duration:0.5s;"></span>
        <span class="weather-drop" style="left:58%; top:-5px; animation-delay:0.35s; animation-duration:0.42s;"></span>
        <span class="weather-drop" style="left:76%; top:1px; animation-delay:0.12s; animation-duration:0.56s;"></span>
      </div>
    `;

  return L.divIcon({
    className: 'leaflet-weather-anim-icon',
    html: `
      <div style="position: relative; width: 88px; height: 88px; pointer-events: none; transform: translate(-50%, -75%);">
        <div style="position: absolute; inset: 0; background: radial-gradient(circle at 50% 45%, rgba(15,23,42,0.55) 0%, rgba(15,23,42,0) 70%); border-radius: 50%;"></div>
        ${dropsHtml}
      </div>
    `,
    iconSize: [88, 88],
    iconAnchor: [44, 66]
  });
};

interface LeafletMapControllerProps {
  targetCenter: [number, number];
  targetZoom: number;
  onMapClick: (lat: number, lng: number) => void;
}

function LeafletMapController({ targetCenter, targetZoom, onMapClick }: LeafletMapControllerProps) {
  const map = useMap();
  useEffect(() => {
    map.flyTo(targetCenter, targetZoom, { duration: 1.2 });
  }, [targetCenter, targetZoom, map]);

  useMapEvents({
    click(e) {
      onMapClick(e.latlng.lat, e.latlng.lng);
    }
  });

  return null;
}

interface RiskMapComponentProps {
  onMarkerClick?: (location: LocationData) => void;
  zoom?: number;
  center?: [number, number];
  locations?: LocationData[];
  selectedRegion?: string;
  onRegionChange?: (region: string) => void;
  pinpointLocation?: PinpointTarget | null;
  onClearPinpoint?: () => void;
  compact?: boolean;
}

export function RiskMapComponent({ 
  onMarkerClick, 
  zoom = 5, 
  center = [22.5937, 78.9629],
  locations = riskLocations,
  selectedRegion = 'All India',
  onRegionChange,
  pinpointLocation = null,
  onClearPinpoint,
  compact = false
}: RiskMapComponentProps) {
  const { t } = useTranslation();
  const googleApiKey = import.meta.env.VITE_GOOGLE_MAPS_API_KEY || '';
  const owmApiKey = getOwmApiKey();

  const { isLoaded, loadError } = useJsApiLoader({
    id: 'google-map-script-pan-india',
    googleMapsApiKey: googleApiKey
  });

  // State
  const [userEngine, setUserEngine] = useState<'google' | 'leaflet'>('google');
  const mapEngine = loadError ? 'leaflet' : userEngine;
  const [mapInstance, setMapInstance] = useState<any>(null);
  const [selectedLocation, setSelectedLocation] = useState<LocationData | null>(null);

  // Weather radar & satellite layer controls (OpenWeatherMap + ISRO Bhuvan / Topo)
  const [activeWeatherLayer, setActiveWeatherLayer] = useState<'precipitation' | 'clouds' | 'wind' | 'topo' | 'imd' | 'none'>('precipitation');
  const [showLiveAnimations, setShowLiveAnimations] = useState(true);
  const [locationsWeather, setLocationsWeather] = useState<Record<string, { condition: string; temp: number; rain: number }>>({});
  const [isFetchingWeather, setIsFetchingWeather] = useState(false);
  const [regionDropdownOpen, setRegionDropdownOpen] = useState(false);

  // Click-to-inspect custom point anywhere in India
  const [inspectedPoint, setInspectedPoint] = useState<{
    lat: number;
    lng: number;
    weather?: any;
    risk?: any;
    loading?: boolean;
  } | null>(null);

  const onGoogleLoad = useCallback((map: any) => {
    setMapInstance(map);
  }, []);

  const onGoogleUnmount = useCallback(() => {
    setMapInstance(null);
  }, []);

  // Update Google Maps tile overlay when activeWeatherLayer changes
  useEffect(() => {
    if (mapEngine === 'google' && mapInstance && window.google) {
      mapInstance.overlayMapTypes.clear();

      if (activeWeatherLayer === 'topo') {
        mapInstance.setMapTypeId('terrain');
      } else {
        mapInstance.setMapTypeId('hybrid');
      }

      if (activeWeatherLayer !== 'none' && activeWeatherLayer !== 'topo') {
        const layerType = activeWeatherLayer === 'clouds' ? 'clouds_new' :
                          activeWeatherLayer === 'wind' ? 'wind_new' : 'precipitation_new';
        
        const timestamp = Math.floor(Date.now() / (1000 * 60 * 10));
        const layer = new window.google.maps.ImageMapType({
          getTileUrl: function(coord: any, z: number) {
            return `https://tile.openweathermap.org/map/${layerType}/${z}/${coord.x}/${coord.y}.png?appid=${owmApiKey}&_=${timestamp}`;
          },
          tileSize: new window.google.maps.Size(256, 256),
          maxZoom: 18,
          name: activeWeatherLayer,
          opacity: activeWeatherLayer === 'imd' ? 0.85 : 0.65
        });

        mapInstance.overlayMapTypes.push(layer);
      }
    }
  }, [activeWeatherLayer, mapEngine, mapInstance, owmApiKey]);

  // Pan to preset when region changes
  const handleRegionSelect = (regionName: string) => {
    const target = REGION_PRESETS[regionName] || REGION_PRESETS['All India'];
    if (onRegionChange) {
      onRegionChange(regionName);
    }
    setRegionDropdownOpen(false);

    if (mapEngine === 'google' && mapInstance) {
      mapInstance.panTo({ lat: target.center[0], lng: target.center[1] });
      mapInstance.setZoom(target.zoom);
    }
  };

  // Smooth camera fly-to when pinpointLocation changes (Google Maps)
  useEffect(() => {
    if (pinpointLocation && mapEngine === 'google' && mapInstance) {
      mapInstance.panTo({ lat: pinpointLocation.lat, lng: pinpointLocation.lng });
      mapInstance.setZoom(13);
    }
  }, [pinpointLocation, mapEngine, mapInstance]);

  // Fetch live OpenWeatherMap data for stations across India
  const refreshWeatherData = useCallback(async () => {
    setIsFetchingWeather(true);
    const newWeatherMap: Record<string, { condition: string; temp: number; rain: number }> = {};

    const fetchPromises = locations.slice(0, 15).map(async (loc) => {
      try {
        const data = await fetchWeatherByCoords(loc.lat, loc.lng);
        if (data) {
          newWeatherMap[loc.id] = {
            condition: data.condition,
            temp: data.temp,
            rain: data.rain1h || (data.humidity > 80 ? Math.round(loc.rainfall24h / 12) : 0)
          };
        }
      } catch {
        // Fallback gracefully
      }
    });

    await Promise.all(fetchPromises);
    setLocationsWeather(newWeatherMap);
    setIsFetchingWeather(false);
  }, [locations]);

  useEffect(() => {
    const timer = setTimeout(() => {
      refreshWeatherData();
    }, 0);
    return () => clearTimeout(timer);
  }, [refreshWeatherData]);

  // Click on arbitrary map point to analyze landslide risk with OpenWeatherMap
  const handleMapClick = async (lat: number, lng: number) => {
    setInspectedPoint({ lat, lng, loading: true });
    try {
      const weather = await fetchWeatherByCoords(lat, lng);
      const estRain = weather ? (weather.rain1h > 0 ? weather.rain1h * 18 : (weather.humidity > 75 ? 45 : 10)) : 30;
      const estSoil = weather ? weather.humidity : 55;
      const estSlope = lat > 28 || (lat < 15 && lng < 77) ? 32 : 18;
      const estElevation = weather?.seaLevel || (lat > 28 ? 1600 : 700);

      const risk = calculateLandslideRisk(estRain, estSoil, estSlope, estElevation, 25, 3);
      setInspectedPoint({
        lat,
        lng,
        weather,
        risk,
        loading: false
      });
    } catch {
      setInspectedPoint(null);
    }
  };

  const activePreset = REGION_PRESETS[selectedRegion] || { center, zoom, shortLabel: '🇮🇳 India', label: 'Selected View' };

  // Determine active camera target (pinpointed target takes priority, otherwise preset)
  const currentCenter: [number, number] = pinpointLocation
    ? [pinpointLocation.lat, pinpointLocation.lng]
    : activePreset.center;
  const currentZoom: number = pinpointLocation ? 13 : activePreset.zoom;

  return (
    <div className="w-full h-full relative rounded-2xl overflow-hidden border border-slate-800 shadow-inner bg-slate-950 flex flex-col z-0 select-none">
      
      {/* ======================================================== */}
      {/* TOP FLOATING BAR: Single Row, No Wrapping, Zero Overlap  */}
      {/* ======================================================== */}
      <div className="absolute top-3 inset-x-3 z-[400] flex items-center justify-between pointer-events-none gap-2">
        
        {/* Left: Minimalist Region Pills (Desktop) / Dropdown (Mobile/Compact) + Pinpoint Badge */}
        <div className="pointer-events-auto flex items-center gap-2 min-w-0">
          <div className="relative shrink-0">
            {/* Desktop Pills (hidden when compact or on screens < xl) */}
            {!compact && (
              <div className="hidden xl:flex items-center gap-1 bg-slate-950/80 backdrop-blur-md p-1 rounded-xl shadow-lg border border-white/10 text-xs">
                {Object.entries(REGION_PRESETS).map(([name, conf]) => (
                  <button
                    key={name}
                    onClick={() => handleRegionSelect(name)}
                    className={clsx(
                      "px-2.5 py-1 rounded-lg font-medium whitespace-nowrap transition-all flex items-center gap-1 text-[11px] cursor-pointer",
                      selectedRegion === name 
                        ? "bg-ner-blue text-white shadow-sm font-semibold" 
                        : "text-slate-300 hover:text-white hover:bg-white/10"
                    )}
                  >
                    <span>{conf.shortLabel}</span>
                  </button>
                ))}
              </div>
            )}

            {/* Compact / Mobile Dropdown Button */}
            <div className={compact ? "block" : "xl:hidden"}>
              <button
                onClick={() => setRegionDropdownOpen(!regionDropdownOpen)}
                className="bg-slate-950/80 backdrop-blur-md px-2.5 py-1.5 rounded-xl shadow-lg border border-white/10 text-xs font-semibold text-white flex items-center gap-1.5 cursor-pointer whitespace-nowrap"
              >
                <span>{activePreset.shortLabel}</span>
                <ChevronDown className="w-3.5 h-3.5 text-slate-400" />
              </button>

              {regionDropdownOpen && (
                <div className="absolute left-0 mt-1.5 w-44 bg-slate-900/95 backdrop-blur-md border border-white/10 rounded-xl shadow-2xl p-1 z-50 text-xs">
                  {Object.entries(REGION_PRESETS).map(([name, conf]) => (
                    <button
                      key={name}
                      onClick={() => handleRegionSelect(name)}
                      className={clsx(
                        "w-full text-left px-3 py-1.5 rounded-lg font-medium transition-colors cursor-pointer",
                        selectedRegion === name ? "bg-ner-blue text-white" : "text-slate-300 hover:bg-white/10"
                      )}
                    >
                      {conf.label}
                    </button>
                  ))}
                </div>
              )}
            </div>
          </div>

          {/* Active Pinpoint Indicator */}
          {pinpointLocation && (
            <div className="flex items-center gap-1.5 bg-red-950/90 backdrop-blur-md px-2.5 py-1 rounded-xl shadow-lg border border-red-500/40 text-xs text-white animate-in fade-in shrink-0">
              <span className="w-2 h-2 rounded-full bg-red-500 animate-ping shrink-0" />
              <span className="font-semibold text-red-200 text-[11px] truncate max-w-[100px] sm:max-w-[140px]">
                📍 {pinpointLocation.title}
              </span>
              {onClearPinpoint && (
                <button
                  onClick={onClearPinpoint}
                  className="text-red-300 hover:text-white p-0.5 rounded cursor-pointer ml-0.5"
                  title="Clear Pinpoint"
                >
                  <X className="w-3 h-3" />
                </button>
              )}
            </div>
          )}
        </div>

        {/* Right: Engine Switcher + Refresh Telemetry */}
        <div className="pointer-events-auto flex items-center gap-1.5 shrink-0">
          
          {/* Engine Segmented Control */}
          <div className="bg-slate-950/80 backdrop-blur-md p-1 rounded-xl shadow-lg border border-white/10 flex items-center gap-0.5 sm:gap-1 text-xs font-medium">
            <button
              onClick={() => setUserEngine('google')}
              disabled={!isLoaded}
              className={clsx(
                "px-2 sm:px-2.5 py-1 rounded-lg transition-colors flex items-center gap-1 text-[11px] cursor-pointer whitespace-nowrap",
                mapEngine === 'google' 
                  ? "bg-blue-600 text-white font-semibold shadow-xs" 
                  : "text-slate-300 hover:text-white hover:bg-white/10 disabled:opacity-40"
              )}
              title="Google Maps API (Terrain & Hybrid)"
            >
              <Navigation className="w-3 h-3 text-blue-300 shrink-0" />
              <span>Google</span>
            </button>
            <button
              onClick={() => setUserEngine('leaflet')}
              className={clsx(
                "px-2 sm:px-2.5 py-1 rounded-lg transition-colors flex items-center gap-1 text-[11px] cursor-pointer whitespace-nowrap",
                mapEngine === 'leaflet' 
                  ? "bg-emerald-600 text-white font-semibold shadow-xs" 
                  : "text-slate-300 hover:text-white hover:bg-white/10"
              )}
              title="Esri Satellite & Topographic GIS"
            >
              <Layers className="w-3 h-3 text-emerald-300 shrink-0" />
              <span>Satellite</span>
            </button>
          </div>

          {/* Quick Refresh */}
          <button
            onClick={refreshWeatherData}
            disabled={isFetchingWeather}
            className="bg-slate-950/80 backdrop-blur-md p-1.5 rounded-xl shadow-lg border border-white/10 text-slate-300 hover:text-white hover:bg-white/10 transition-colors disabled:opacity-50 cursor-pointer shrink-0"
            title="Refresh Real-time OpenWeatherMap Telemetry"
          >
            <RefreshCw className={clsx("w-3.5 h-3.5", isFetchingWeather && "animate-spin text-blue-400")} />
          </button>
        </div>

      </div>

      {/* ======================================================== */}
      {/* MAIN MAP CANVAS: Google Maps or Leaflet Satellite GIS    */}
      {/* ======================================================== */}
      <div className="flex-1 w-full h-full relative">
        {mapEngine === 'google' && isLoaded && !loadError ? (
          <GoogleMap
            mapContainerStyle={containerStyle}
            center={{ lat: currentCenter[0], lng: currentCenter[1] }}
            zoom={currentZoom}
            onLoad={onGoogleLoad}
            onUnmount={onGoogleUnmount}
            onClick={(e) => {
              if (e.latLng) {
                handleMapClick(e.latLng.lat(), e.latLng.lng());
              }
            }}
            options={{
              mapTypeId: 'hybrid',
              mapTypeControl: false,     // Disabled to prevent duplicate overlapping Google top bar!
              streetViewControl: false,
              fullscreenControl: false,
              zoomControl: false,        // Keep viewport clean & uncluttered
              disableDefaultUI: true,
            }}
          >
            {/* Monitored Incident Markers */}
            {locations.map((loc) => (
              <MarkerF
                key={loc.id}
                position={{ lat: loc.lat, lng: loc.lng }}
                onClick={() => {
                  if (onMarkerClick) {
                    onMarkerClick(loc);
                  } else {
                    setSelectedLocation(loc);
                  }
                }}
                icon={{
                  path: window.google?.maps?.SymbolPath?.CIRCLE || 0,
                  fillColor: getRiskColor(loc.riskLevel),
                  fillOpacity: 0.95,
                  strokeColor: '#ffffff',
                  strokeWeight: 2,
                  scale: loc.riskLevel === 'Critical' ? 9 : loc.riskLevel === 'High' ? 7.5 : 6,
                }}
              />
            ))}

            {/* Weather animations on all marked locations */}
            {showLiveAnimations && locations.map(loc => {
              const live = locationsWeather[loc.id];
              const condition = getLocationWeatherCondition(loc, live?.condition);
              return (
                <OverlayView
                  key={`weather-anim-${loc.id}`}
                  position={{ lat: loc.lat, lng: loc.lng }}
                  mapPaneName={OverlayView.OVERLAY_LAYER}
                >
                  <div className="relative pointer-events-none" style={{ width: 96, height: 96, transform: 'translate(-50%, -75%)' }}>
                    <WeatherAnimationOverlay condition={condition} />
                  </div>
                </OverlayView>
              );
            })}

            {/* Target Pinpoint Marker (Google Maps) */}
            {pinpointLocation && (
              <>
                <MarkerF
                  position={{ lat: pinpointLocation.lat, lng: pinpointLocation.lng }}
                  zIndex={9999}
                  icon={{
                    path: window.google?.maps?.SymbolPath?.CIRCLE || 0,
                    fillColor: '#ef4444',
                    fillOpacity: 1,
                    strokeColor: '#ffffff',
                    strokeWeight: 2.5,
                    scale: 9,
                  }}
                />
                <OverlayView
                  position={{ lat: pinpointLocation.lat, lng: pinpointLocation.lng }}
                  mapPaneName={OverlayView.OVERLAY_MOUSE_TARGET}
                >
                  <div className="relative -translate-x-1/2 -translate-y-full pointer-events-auto cursor-pointer z-[500]">
                    <div className="mb-2 bg-slate-950/95 backdrop-blur-md text-white px-3 py-1.5 rounded-xl shadow-2xl border border-red-500/60 flex items-center gap-2 whitespace-nowrap">
                      <span className="w-2 h-2 rounded-full bg-red-500 animate-pulse" />
                      <div>
                        <p className="text-xs font-bold leading-tight flex items-center gap-1 text-red-300">
                          <span>📍</span> {pinpointLocation.title}
                        </p>
                        <p className="text-[10px] text-slate-300 leading-tight">
                          Pinpointed &bull; {pinpointLocation.lat.toFixed(3)}°N, {pinpointLocation.lng.toFixed(3)}°E
                        </p>
                      </div>
                    </div>
                    <div className="relative w-7 h-7 mx-auto flex items-center justify-center">
                      <span className="absolute w-7 h-7 rounded-full bg-red-500 opacity-40 animate-ping" />
                      <span className="w-3.5 h-3.5 rounded-full bg-red-600 border-2 border-white shadow-[0_0_12px_rgba(239,68,68,0.9)]" />
                    </div>
                  </div>
                </OverlayView>
              </>
            )}

            {/* Clicked point marker */}
            {inspectedPoint && (
              <MarkerF
                position={{ lat: inspectedPoint.lat, lng: inspectedPoint.lng }}
                icon={{
                  path: window.google?.maps?.SymbolPath?.BACKWARD_CLOSED_ARROW || 0,
                  fillColor: '#a855f7',
                  fillOpacity: 1,
                  strokeColor: '#ffffff',
                  strokeWeight: 2,
                  scale: 5,
                }}
              />
            )}

            {/* Selected Location InfoWindow */}
            {selectedLocation && !onMarkerClick && (
              <InfoWindow
                position={{ lat: selectedLocation.lat, lng: selectedLocation.lng }}
                onCloseClick={() => setSelectedLocation(null)}
              >
                <div className="p-1 min-w-[190px] max-w-[240px] text-slate-800 text-xs">
                  <div className="flex items-center justify-between mb-1">
                    <span className="text-[10px] font-bold text-slate-400 uppercase">{selectedLocation.state}</span>
                    <span className={clsx(
                      "text-[10px] font-bold px-2 py-0.5 rounded",
                      selectedLocation.riskLevel === 'Critical' ? 'bg-red-100 text-red-700' :
                      selectedLocation.riskLevel === 'High' ? 'bg-orange-100 text-orange-700' :
                      'bg-green-100 text-green-700'
                    )}>
                      {selectedLocation.riskLevel}
                    </span>
                  </div>
                  <h4 className="font-bold text-sm text-slate-900 mb-1">{selectedLocation.name}</h4>
                  <div className="grid grid-cols-2 gap-1 text-[11px] text-slate-600 bg-slate-50 p-1.5 rounded">
                    <div>{t('map.score', 'Score')}: <b>{selectedLocation.riskScore}%</b></div>
                    <div>{t('map.rain', 'Rain')}: <b>{selectedLocation.rainfall24h} mm</b></div>
                    <div>{t('pred.slope', 'Slope')}: <b>{selectedLocation.slope}°</b></div>
                    <div>{t('map.alt', 'Alt')}: <b>{selectedLocation.elevation}m</b></div>
                  </div>
                </div>
              </InfoWindow>
            )}
          </GoogleMap>
        ) : (
          /* Leaflet GIS Satellite Canvas */
          <MapContainer
            center={currentCenter}
            zoom={currentZoom}
            className="w-full h-full"
            zoomControl={false}
            attributionControl={false}
          >
            <LeafletMapController 
              targetCenter={currentCenter} 
              targetZoom={currentZoom} 
              onMapClick={handleMapClick}
            />

            <TileLayer
              attribution=""
              url="https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}"
              maxZoom={18}
            />

            {activeWeatherLayer === 'topo' && (
              <TileLayer
                attribution="OpenTopoMap"
                url="https://{s}.tile.opentopomap.org/{z}/{x}/{y}.png"
                opacity={0.8}
                maxZoom={17}
              />
            )}

            {['precipitation', 'clouds', 'wind', 'imd'].includes(activeWeatherLayer) && (
              <TileLayer
                key={`owm-leaflet-${activeWeatherLayer}`}
                url={`https://tile.openweathermap.org/map/${
                  activeWeatherLayer === 'clouds' ? 'clouds_new' :
                  activeWeatherLayer === 'wind' ? 'wind_new' : 'precipitation_new'
                }/{z}/{x}/{y}.png?appid=${owmApiKey}`}
                opacity={activeWeatherLayer === 'imd' ? 0.85 : 0.65}
                maxZoom={18}
              />
            )}

            {/* Target Pinpoint Marker (Leaflet) */}
            {pinpointLocation && (
              <Marker
                position={[pinpointLocation.lat, pinpointLocation.lng]}
                icon={createPinpointLeafletIcon(pinpointLocation.title)}
                zIndexOffset={1000}
              />
            )}

            {/* Weather animations on all marked locations (Leaflet Satellite GIS) */}
            {showLiveAnimations && locations.map((loc) => {
              const live = locationsWeather[loc.id];
              const condition = getLocationWeatherCondition(loc, live?.condition);
              return (
                <Marker
                  key={`leaflet-weather-anim-${loc.id}`}
                  position={[loc.lat, loc.lng]}
                  icon={createWeatherLeafletIcon(condition)}
                  interactive={false}
                  zIndexOffset={200}
                />
              );
            })}

            {locations.map((loc) => (
              <Marker
                key={loc.id}
                position={[loc.lat, loc.lng]}
                icon={createLeafletIcon(loc.riskLevel, selectedLocation?.id === loc.id)}
                zIndexOffset={500}
                eventHandlers={{
                  click: () => {
                    if (onMarkerClick) {
                      onMarkerClick(loc);
                    } else {
                      setSelectedLocation(loc);
                    }
                  }
                }}
              />
            ))}
          </MapContainer>
        )}
      </div>

      {/* ======================================================== */}
      {/* INSPECTED POINT CARD (Shows when user clicks any slope)  */}
      {/* ======================================================== */}
      {inspectedPoint && (
        <div className="absolute top-14 right-3 z-[410] w-72 bg-slate-950/90 backdrop-blur-md text-white rounded-2xl shadow-2xl border border-white/10 p-3.5 animate-in slide-in-from-top-2">
          <div className="flex justify-between items-start mb-1.5">
            <div className="flex items-center gap-1.5">
              <Compass className="w-4 h-4 text-purple-400" />
              <h4 className="font-bold text-xs">{t('map.slope_inspection', 'Slope Risk Inspection')}</h4>
            </div>
            <button 
              onClick={() => setInspectedPoint(null)}
              className="text-slate-400 hover:text-white p-0.5 rounded cursor-pointer"
            >
              <X className="w-3.5 h-3.5" />
            </button>
          </div>
          
          <div className="text-[10px] text-slate-400 mb-2 font-mono">
            GPS: {inspectedPoint.lat.toFixed(3)}°N, {inspectedPoint.lng.toFixed(3)}°E
          </div>

          {inspectedPoint.loading ? (
            <div className="py-4 flex flex-col items-center justify-center gap-1.5">
              <div className="w-5 h-5 border-2 border-blue-400 border-t-transparent rounded-full animate-spin"></div>
              <p className="text-[11px] text-slate-300">{t('map.fetching_telemetry', 'Fetching live atmospheric telemetry...')}</p>
            </div>
          ) : inspectedPoint.risk ? (
            <div className="space-y-2 text-xs">
              <div className={clsx(
                "p-2 rounded-xl flex items-center justify-between",
                inspectedPoint.risk.level === 'Critical' ? 'bg-red-500/20 text-red-300 border border-red-500/30' :
                inspectedPoint.risk.level === 'High' ? 'bg-orange-500/20 text-orange-300 border border-orange-500/30' :
                'bg-yellow-500/20 text-yellow-300 border border-yellow-500/30'
              )}>
                <div>
                  <div className="text-[9px] font-bold uppercase tracking-wider text-slate-400">{t('map.susceptibility', 'Susceptibility')}</div>
                  <div className="text-base font-black">{t('risk.' + inspectedPoint.risk.level.toLowerCase(), inspectedPoint.risk.level)} ({inspectedPoint.risk.score}%)</div>
                </div>
                <div className="text-xl">
                  {inspectedPoint.risk.level === 'Critical' ? '⚠️' : '⚡'}
                </div>
              </div>

              {inspectedPoint.weather && (
                <div className="bg-white/5 p-2 rounded-xl border border-white/5 text-[11px] space-y-1">
                  <div className="flex justify-between text-slate-300">
                    <span className="text-slate-400">{t('map.live_weather', 'Live Weather')}:</span>
                    <b className="capitalize text-white">{inspectedPoint.weather.description}</b>
                  </div>
                  <div className="flex justify-between text-slate-300">
                    <span className="text-slate-400">{t('map.temp_humidity', 'Temp / Humidity')}:</span>
                    <b className="text-white">{inspectedPoint.weather.temp}°C &bull; {inspectedPoint.weather.humidity}%</b>
                  </div>
                </div>
              )}
            </div>
          ) : null}
        </div>
      )}

      {/* ======================================================== */}
      {/* BOTTOM FLOATING BAR: Single Row, Justify-Between, ZERO Collisions */}
      {/* ======================================================== */}
      <div className="absolute bottom-4 inset-x-3 z-[400] flex items-center justify-between pointer-events-none gap-2">
        
        {/* Bottom Left: Micro Legend Strip (Single Line, Ultra-Minimalist) */}
        <div className="pointer-events-auto flex items-center gap-1.5 sm:gap-2 bg-slate-950/85 backdrop-blur-md px-2.5 sm:px-3 py-1.5 rounded-xl shadow-lg border border-white/10 text-[11px] text-slate-300 shrink-0">
          <span className="text-[10px] uppercase font-bold text-slate-400 tracking-wider hidden xs:inline">{t('map.risk_label', 'Risk')}:</span>
          <span className="flex items-center gap-1" title="Critical Risk (>75%)">
            <span className="w-2 h-2 rounded-full bg-red-500 shadow-xs shadow-red-500/60 shrink-0"></span>
            <span className={compact ? "text-[10px] text-slate-200" : "hidden sm:inline text-slate-200"}>{compact ? t('risk.critical', 'Crit') : t('risk.critical', 'Critical')}</span>
          </span>
          <span className="flex items-center gap-1" title="High Risk (50-75%)">
            <span className="w-2 h-2 rounded-full bg-orange-500 shadow-xs shadow-orange-500/60 shrink-0"></span>
            <span className="text-[10px] sm:text-[11px] text-slate-200">{t('risk.high', 'High')}</span>
          </span>
          <span className="flex items-center gap-1" title="Moderate Risk (25-50%)">
            <span className="w-2 h-2 rounded-full bg-yellow-500 shadow-xs shadow-yellow-500/60 shrink-0"></span>
            <span className={compact ? "text-[10px] text-slate-200" : "hidden sm:inline text-slate-200"}>{compact ? t('risk.moderate', 'Mod') : t('risk.moderate', 'Moderate')}</span>
          </span>
          <span className="flex items-center gap-1" title="Low Risk (<25%)">
            <span className="w-2 h-2 rounded-full bg-green-500 shadow-xs shadow-green-500/60 shrink-0"></span>
            <span className="text-[10px] sm:text-[11px] text-slate-200">{t('risk.low', 'Low')}</span>
          </span>
        </div>

        {/* Bottom Right: Sleek Weather Radar Dock */}
        <div className="pointer-events-auto flex items-center gap-0.5 sm:gap-1 bg-slate-950/85 backdrop-blur-md px-1.5 sm:px-2 py-1 rounded-xl shadow-lg border border-white/10 text-xs shrink-0">
          <span className={clsx("text-[10px] uppercase font-bold text-slate-400 px-1", compact ? "hidden" : "hidden md:inline")}>
            {t('map.radar', 'Radar')}:
          </span>
          
          <button
            onClick={() => setActiveWeatherLayer(activeWeatherLayer === 'precipitation' ? 'none' : 'precipitation')}
            className={clsx(
              "px-2 py-1 rounded-lg font-medium transition-all flex items-center gap-1 text-[11px] cursor-pointer whitespace-nowrap",
              activeWeatherLayer === 'precipitation' 
                ? "bg-blue-600 text-white font-semibold shadow-xs" 
                : "text-slate-400 hover:text-white hover:bg-white/10"
            )}
            title="Toggle Precipitation Tile Radar (Rain)"
          >
            <CloudRain className="w-3.5 h-3.5 text-blue-400 shrink-0" />
            <span className={compact ? (activeWeatherLayer === 'precipitation' ? "inline" : "hidden") : (activeWeatherLayer === 'precipitation' ? "inline" : "hidden xl:inline")}>
              {t('map.rain', 'Rain')}
            </span>
          </button>

          <button
            onClick={() => setActiveWeatherLayer(activeWeatherLayer === 'clouds' ? 'none' : 'clouds')}
            className={clsx(
              "px-2 py-1 rounded-lg font-medium transition-all flex items-center gap-1 text-[11px] cursor-pointer whitespace-nowrap",
              activeWeatherLayer === 'clouds' 
                ? "bg-slate-700 text-white font-semibold shadow-xs" 
                : "text-slate-400 hover:text-white hover:bg-white/10"
            )}
            title="Toggle Cloud Satellite Layer"
          >
            <Cloud className="w-3.5 h-3.5 text-slate-300 shrink-0" />
            <span className={compact ? (activeWeatherLayer === 'clouds' ? "inline" : "hidden") : (activeWeatherLayer === 'clouds' ? "inline" : "hidden xl:inline")}>
              {t('map.clouds', 'Clouds')}
            </span>
          </button>

          <button
            onClick={() => setActiveWeatherLayer(activeWeatherLayer === 'wind' ? 'none' : 'wind')}
            className={clsx(
              "px-2 py-1 rounded-lg font-medium transition-all flex items-center gap-1 text-[11px] cursor-pointer whitespace-nowrap",
              activeWeatherLayer === 'wind' 
                ? "bg-teal-600 text-white font-semibold shadow-xs" 
                : "text-slate-400 hover:text-white hover:bg-white/10"
            )}
            title="Toggle Wind Vector Layer"
          >
            <Wind className="w-3.5 h-3.5 text-teal-300 shrink-0" />
            <span className={compact ? (activeWeatherLayer === 'wind' ? "inline" : "hidden") : (activeWeatherLayer === 'wind' ? "inline" : "hidden xl:inline")}>
              {t('map.wind', 'Wind')}
            </span>
          </button>

          <button
            onClick={() => setActiveWeatherLayer(activeWeatherLayer === 'topo' ? 'none' : 'topo')}
            className={clsx(
              "px-2 py-1 rounded-lg font-medium transition-all flex items-center gap-1 text-[11px] cursor-pointer whitespace-nowrap",
              activeWeatherLayer === 'topo' 
                ? "bg-emerald-600 text-white font-semibold shadow-xs" 
                : "text-slate-400 hover:text-white hover:bg-white/10"
            )}
            title="Toggle ISRO Bhuvan / Topographic Base Map"
          >
            <Mountain className="w-3.5 h-3.5 text-emerald-400 shrink-0" />
            <span className={compact ? (activeWeatherLayer === 'topo' ? "inline" : "hidden") : (activeWeatherLayer === 'topo' ? "inline" : "hidden xl:inline")}>
              {compact ? t('map.bhuvan_short', 'Bhuvan') : t('map.bhuvan', 'Bhuvan/Topo')}
            </span>
          </button>

          <button
            onClick={() => setActiveWeatherLayer(activeWeatherLayer === 'imd' ? 'none' : 'imd')}
            className={clsx(
              "px-2 py-1 rounded-lg font-medium transition-all flex items-center gap-1 text-[11px] cursor-pointer whitespace-nowrap",
              activeWeatherLayer === 'imd' 
                ? "bg-rose-600 text-white font-semibold shadow-xs" 
                : "text-slate-400 hover:text-white hover:bg-white/10"
            )}
            title="Toggle IMD High-Resolution Doppler Radar Reflectivity"
          >
            <CloudLightning className="w-3.5 h-3.5 text-rose-400 shrink-0" />
            <span className={compact ? (activeWeatherLayer === 'imd' ? "inline" : "hidden") : (activeWeatherLayer === 'imd' ? "inline" : "hidden xl:inline")}>
              {compact ? t('map.imd_short', 'IMD') : t('map.imd', 'IMD Doppler')}
            </span>
          </button>

          <div className="w-[1px] h-3.5 bg-white/15 mx-0.5 shrink-0" />

          <button
            onClick={() => setShowLiveAnimations(!showLiveAnimations)}
            className={clsx(
              "p-1 rounded-lg font-medium transition-all cursor-pointer shrink-0",
              showLiveAnimations 
                ? "text-amber-300 hover:bg-white/10" 
                : "text-slate-500 hover:text-white hover:bg-white/10"
            )}
            title={showLiveAnimations ? "Weather Particle Animation: On" : "Weather Particle Animation: Off"}
          >
            <Sparkles className="w-3.5 h-3.5" />
          </button>
        </div>

      </div>

    </div>
  );
}
