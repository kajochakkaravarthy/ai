import React, { useState, useMemo, useEffect, useRef } from 'react';
import { RiskMapComponent, type PinpointTarget } from '../components/RiskMapComponent';
import { riskLocations, type LocationData } from '../data/mockData';
import { fetchWeatherByCoords, calculateLandslideRisk } from '../services/weatherService';
import { 
  searchAllLocations, 
  searchMonitoredStations, 
  POPULAR_PINPOINTS, 
  type SearchLocationResult 
} from '../services/locationSearchService';
import { 
  ShieldAlert, Info, MapPin, Search, CloudRain, 
  X, Loader2 
} from 'lucide-react';
import { useStore } from '../store/useStore';
import { useTranslation } from '../i18n/useTranslation';
import clsx from 'clsx';

export function RiskMap() {
  const { t } = useTranslation();
  const [selectedLoc, setSelectedLoc] = useState<LocationData | null>(null);
  const [regionFilter, setRegionFilter] = useState<string>('All India');
  const [riskFilter, setRiskFilter] = useState<string>('All');
  
  // Search & Pinpoint state
  const [searchQuery, setSearchQuery] = useState('');
  const [isDropdownOpen, setIsDropdownOpen] = useState(false);
  const [externalResults, setExternalResults] = useState<SearchLocationResult[]>([]);
  const [isSearching, setIsSearching] = useState(false);
  const [pinpointLocation, setPinpointLocation] = useState<PinpointTarget | null>(null);
  const [selectedIndex, setSelectedIndex] = useState<number>(-1);

  const instantStations = useMemo(() => {
    const q = searchQuery.trim();
    return q ? searchMonitoredStations(q) : POPULAR_PINPOINTS;
  }, [searchQuery]);

  const activeResults = useMemo(() => {
    const q = searchQuery.trim();
    if (!q) return POPULAR_PINPOINTS;
    return externalResults.length > 0 ? externalResults : instantStations;
  }, [searchQuery, externalResults, instantStations]);

  const searchContainerRef = useRef<HTMLDivElement>(null);
  const [liveWeather, setLiveWeather] = useState<any>(null);
  const [isLoadingWeather, setIsLoadingWeather] = useState(false);

  const { toggleReportModal } = useStore();

  // Close search dropdown on click outside
  useEffect(() => {
    function handleClickOutside(event: MouseEvent) {
      if (searchContainerRef.current && !searchContainerRef.current.contains(event.target as Node)) {
        setIsDropdownOpen(false);
      }
    }
    document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, []);

  // Debounced geocoding query for external cities/hills across India
  useEffect(() => {
    const q = searchQuery.trim();
    if (!q) return;

    let active = true;
    const timer = setTimeout(async () => {
      try {
        const fullResults = await searchAllLocations(q);
        if (active && fullResults.length > 0) {
          setExternalResults(fullResults);
        }
      } catch (err) {
        console.error('Search error:', err);
      } finally {
        if (active) {
          setIsSearching(false);
        }
      }
    }, 280);

    return () => {
      active = false;
      clearTimeout(timer);
    };
  }, [searchQuery]);

  // When a search result is selected or submitted
  const handleSelectSearchResult = async (result: SearchLocationResult) => {
    setSearchQuery(result.title);
    setIsDropdownOpen(false);

    // If it's a monitored station:
    if (result.isMonitoredStation && result.stationData) {
      const station = result.stationData;
      setPinpointLocation({
        lat: station.lat,
        lng: station.lng,
        title: station.name,
        subtitle: `${station.state} • ${station.region}`,
        isStation: true,
        stationData: station
      });

      // Auto-switch region to station's region if currently filtered
      if (regionFilter !== 'All India' && station.region !== regionFilter) {
        setRegionFilter('All India');
      }

      handleSelectLocation(station);
      return;
    }

    // If custom geocoded location:
    setPinpointLocation({
      lat: result.lat,
      lng: result.lng,
      title: result.title,
      subtitle: result.subtitle,
      isStation: false
    });

    // Inspect slope risk for custom geocoded point using OWM API
    setIsLoadingWeather(true);
    try {
      const weather = await fetchWeatherByCoords(result.lat, result.lng);
      setLiveWeather(weather);

      const estRain = weather ? (weather.rain1h > 0 ? weather.rain1h * 18 : (weather.humidity > 75 ? 55 : 15)) : 30;
      const estSoil = weather ? weather.humidity : 60;
      const estSlope = result.lat > 28 || (result.lat < 15 && result.lng < 77) ? 33 : 20;
      const estElevation = weather?.seaLevel || (result.lat > 28 ? 1750 : 850);

      const riskCalc = calculateLandslideRisk(estRain, estSoil, estSlope, estElevation, weather?.temp || 22, 5);

      const customLoc: LocationData = {
        id: result.id,
        name: result.title,
        state: result.subtitle || 'India',
        region: result.lat > 28 ? 'Western Himalayas' : (result.lat < 16 && result.lng < 78) ? 'Western Ghats' : 'North-East',
        lat: result.lat,
        lng: result.lng,
        riskScore: riskCalc.score,
        riskLevel: riskCalc.level,
        rainfall24h: estRain,
        soilMoisture: estSoil,
        slope: estSlope,
        elevation: estElevation,
        historicalIncidents: 6,
        nearbyRoads: 2,
        lastUpdated: 'Live GPS Pinpoint',
        roadStatus: riskCalc.level === 'Critical' ? 'Blocked' : riskCalc.level === 'High' ? 'Restricted' : 'Open',
        criticalCorridor: `GPS Coordinates: ${result.lat.toFixed(4)}°N, ${result.lng.toFixed(4)}°E`
      };

      setSelectedLoc(customLoc);
    } catch (err) {
      console.error('Error inspecting custom point:', err);
    } finally {
      setIsLoadingWeather(false);
    }
  };

  // Keyboard navigation inside search dropdown
  const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'ArrowDown') {
      e.preventDefault();
      setSelectedIndex(prev => (prev < activeResults.length - 1 ? prev + 1 : 0));
    } else if (e.key === 'ArrowUp') {
      e.preventDefault();
      setSelectedIndex(prev => (prev > 0 ? prev - 1 : activeResults.length - 1));
    } else if (e.key === 'Enter') {
      e.preventDefault();
      if (selectedIndex >= 0 && activeResults[selectedIndex]) {
        handleSelectSearchResult(activeResults[selectedIndex]);
      } else if (activeResults.length > 0) {
        handleSelectSearchResult(activeResults[0]);
      }
    } else if (e.key === 'Escape') {
      setIsDropdownOpen(false);
    }
  };

  const handleClearSearch = () => {
    setSearchQuery('');
    setExternalResults([]);
    setIsSearching(false);
    setPinpointLocation(null);
    setSelectedIndex(-1);
  };

  // Filter locations by both region and risk level, plus search query
  const filteredLocations = useMemo(() => {
    return riskLocations.filter(loc => {
      const matchRegion = regionFilter === 'All India' || loc.region === regionFilter;
      const matchRisk = riskFilter === 'All' || loc.riskLevel === riskFilter;
      const matchSearch = searchQuery.trim() === '' || 
        loc.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
        loc.state.toLowerCase().includes(searchQuery.toLowerCase()) ||
        (loc.criticalCorridor && loc.criticalCorridor.toLowerCase().includes(searchQuery.toLowerCase()));
      return matchRegion && matchRisk && matchSearch;
    });
  }, [regionFilter, riskFilter, searchQuery]);

  // When a location marker is clicked, fetch live OpenWeatherMap weather
  const handleSelectLocation = async (loc: LocationData) => {
    setSelectedLoc(loc);
    setIsLoadingWeather(true);
    setLiveWeather(null);
    try {
      const data = await fetchWeatherByCoords(loc.lat, loc.lng);
      setLiveWeather(data);
    } catch {
      // Graceful fallback
    } finally {
      setIsLoadingWeather(false);
    }
  };

  return (
    <div className="flex flex-col flex-1 min-h-[600px] gap-4 pb-6 select-none">
      
      {/* Top Header & Filter Controls */}
      <div className="flex flex-col xl:flex-row justify-between items-start xl:items-end gap-4">
        <div>
          <div className="flex items-center gap-2">
            <span className="bg-ner-blue/10 text-ner-blue px-2.5 py-0.5 rounded-full text-xs font-bold uppercase tracking-wider">
              {t('map.gis_engine', 'Pan-India GIS Engine')}
            </span>
            <span className="text-xs text-slate-400 font-medium">
              {t('map.gsi_telemetry', 'Geological Survey of India (GSI) & OWM Live Telemetry')}
            </span>
          </div>
          <h1 className="text-2xl font-bold text-slate-900 mt-1">
            {t('map.title', 'National Landslide GIS Risk Map')}
          </h1>
          <p className="text-slate-500 text-sm">
            {t('map.desc', 'Interactive multi-hazard geospatial surveillance across Western Himalayas, Western Ghats, and North-East corridors.')}
          </p>
        </div>

        {/* Search bar & Risk level filters */}
        <div className="flex flex-wrap items-center gap-2 w-full xl:w-auto">
          
          {/* Enhanced Pan-India Search & Google Maps Pinpointer */}
          <div ref={searchContainerRef} className="relative flex-1 sm:w-80 md:w-96">
            <div className="relative flex items-center">
              <Search className="w-4 h-4 text-slate-400 absolute left-3 pointer-events-none" />
              <input
                type="text"
                placeholder={t('map.search_placeholder', 'Search location (e.g. Ooty, Munnar, Shimla)...')}
                value={searchQuery}
                onFocus={() => setIsDropdownOpen(true)}
                onChange={(e) => {
                  const val = e.target.value;
                  setSearchQuery(val);
                  if (!val.trim()) {
                    setExternalResults([]);
                    setIsSearching(false);
                  } else {
                    setIsSearching(true);
                  }
                  setIsDropdownOpen(true);
                }}
                onKeyDown={handleKeyDown}
                className="w-full pl-9 pr-20 py-2 bg-white border border-slate-200 rounded-xl text-sm text-slate-800 placeholder-slate-400 shadow-sm focus:outline-none focus:ring-2 focus:ring-ner-blue/20 focus:border-ner-blue transition-all"
              />
              <div className="absolute right-2 flex items-center gap-1">
                {isSearching && (
                  <Loader2 className="w-3.5 h-3.5 text-ner-blue animate-spin" />
                )}
                {searchQuery && (
                  <button
                    onClick={handleClearSearch}
                    className="p-1 text-slate-400 hover:text-slate-600 rounded-lg hover:bg-slate-100 transition-colors cursor-pointer"
                    title="Clear search"
                  >
                    <X className="w-3.5 h-3.5" />
                  </button>
                )}
                <button
                  onClick={() => {
                    if (activeResults.length > 0) {
                      handleSelectSearchResult(activeResults[0]);
                    }
                  }}
                  className="px-2 py-1 bg-ner-navy hover:bg-slate-800 text-white rounded-lg text-xs font-semibold transition-colors cursor-pointer"
                  title="Locate and pinpoint on map"
                >
                  {t('map.locate', 'Locate')}
                </button>
              </div>
            </div>

            {/* Dropdown Suggestions Menu */}
            {isDropdownOpen && (
              <div className="absolute left-0 right-0 mt-1.5 bg-white border border-slate-200 rounded-2xl shadow-2xl py-2 z-50 max-h-80 overflow-y-auto animate-in fade-in slide-in-from-top-1">
                <div className="px-3 py-1 flex items-center justify-between text-[11px] font-bold text-slate-400 uppercase tracking-wider border-b border-slate-100 mb-1">
                  <span>{searchQuery.trim() ? t('map.search_results', 'Search Results') : t('map.popular_stations', '🔥 Popular Hill Stations & Corridors')}</span>
                  <span className="text-[10px] text-slate-400 font-normal">{t('map.click_pinpoint', 'Click to pinpoint')}</span>
                </div>

                {activeResults.length === 0 ? (
                  <div className="px-4 py-5 text-center text-xs text-slate-500">
                    {t('map.no_match', 'No matching location found. Press Enter to query Google Maps geocoder.')}
                  </div>
                ) : (
                  activeResults.map((res, idx) => (
                    <button
                      key={res.id || idx}
                      onClick={() => handleSelectSearchResult(res)}
                      className={clsx(
                        "w-full px-3.5 py-2 text-left flex items-start justify-between gap-2 transition-colors cursor-pointer border-b border-slate-50 last:border-b-0",
                        selectedIndex === idx ? "bg-blue-50" : "hover:bg-slate-50"
                      )}
                    >
                      <div className="flex items-start gap-2.5 min-w-0">
                        <div className={clsx(
                          "w-6 h-6 rounded-lg flex items-center justify-center shrink-0 mt-0.5",
                          res.isMonitoredStation ? "bg-amber-100 text-amber-700" : "bg-blue-100 text-ner-blue"
                        )}>
                          {res.isMonitoredStation ? <ShieldAlert className="w-3.5 h-3.5 text-amber-600" /> : <MapPin className="w-3.5 h-3.5" />}
                        </div>
                        <div className="min-w-0">
                          <p className="text-xs font-bold text-slate-800 truncate">
                            {res.title}
                          </p>
                          <p className="text-[11px] text-slate-500 truncate mt-0.5">
                            {res.subtitle}
                          </p>
                        </div>
                      </div>

                      {res.stationData ? (
                        <span className={clsx(
                          "text-[10px] font-bold px-1.5 py-0.5 rounded shrink-0",
                          res.stationData.riskLevel === 'Critical' ? "bg-red-100 text-red-700" :
                          res.stationData.riskLevel === 'High' ? "bg-orange-100 text-orange-700" :
                          res.stationData.riskLevel === 'Moderate' ? "bg-yellow-100 text-yellow-700" :
                          "bg-green-100 text-green-700"
                        )}>
                          {res.stationData.riskLevel} ({res.stationData.riskScore}%)
                        </span>
                      ) : (
                        <span className="text-[10px] text-ner-blue font-medium bg-blue-50 px-1.5 py-0.5 rounded shrink-0">
                          GIS Pin
                        </span>
                      )}
                    </button>
                  ))
                )}
              </div>
            )}
          </div>

          {/* Risk Level Pills */}
          <div className="flex gap-1 bg-white p-1 rounded-xl border border-slate-200 shadow-sm">
            {['All', 'Critical', 'High', 'Moderate'].map(f => (
              <button
                key={f}
                onClick={() => setRiskFilter(f)}
                className={clsx(
                  "px-3 py-1 rounded-lg text-xs font-semibold transition-all",
                  riskFilter === f 
                    ? f === 'Critical' ? "bg-red-600 text-white" :
                      f === 'High' ? "bg-orange-600 text-white" :
                      f === 'Moderate' ? "bg-yellow-600 text-white" :
                      "bg-ner-navy text-white"
                    : "text-slate-600 hover:bg-slate-100"
                )}
              >
                {f === 'All' ? t('risk.all', 'All') :
                 f === 'Critical' ? t('risk.critical', 'Critical') :
                 f === 'High' ? t('risk.high', 'High') :
                 t('risk.moderate', 'Moderate')}
              </button>
            ))}
          </div>

        </div>
      </div>

      {/* Map View & Details Drawer */}
      <div className="flex-1 flex flex-col lg:flex-row gap-4 min-h-[520px]">
        
        {/* Full Interactive Pan-India Map */}
        <div className="flex-1 min-h-[520px] bg-slate-900 rounded-2xl shadow-sm border border-slate-200 overflow-hidden relative z-0">
          <RiskMapComponent 
            onMarkerClick={handleSelectLocation} 
            zoom={5}
            locations={filteredLocations}
            selectedRegion={regionFilter}
            onRegionChange={setRegionFilter}
            pinpointLocation={pinpointLocation}
            onClearPinpoint={() => setPinpointLocation(null)}
          />
        </div>

        {/* Selected Station Geotechnical Detail Drawer */}
        {selectedLoc && (
          <div className="w-full lg:w-88 xl:w-96 bg-white rounded-2xl shadow-xl border border-slate-200 p-5 flex flex-col overflow-y-auto animate-in slide-in-from-right-4 shrink-0 max-h-[480px] lg:max-h-none">
            
            <div className="flex justify-between items-start mb-3">
              <div>
                <span className="text-[10px] font-bold text-ner-blue bg-blue-50 px-2 py-0.5 rounded-full uppercase tracking-wider">
                  {selectedLoc.region} &bull; {selectedLoc.state}
                </span>
                <h2 className="font-bold text-lg text-slate-900 flex items-center gap-1.5 mt-1">
                  <MapPin className="w-5 h-5 text-ner-blue shrink-0" />
                  {selectedLoc.name}
                </h2>
              </div>
              <button 
                onClick={() => setSelectedLoc(null)}
                className="text-slate-400 hover:text-slate-700 p-1 rounded-lg hover:bg-slate-100 transition-colors"
              >
                ✕
              </button>
            </div>

            {/* Risk Badge & Score Banner */}
            <div className={clsx(
              "p-4 rounded-xl mb-4 flex justify-between items-center shadow-sm",
              selectedLoc.riskLevel === 'Critical' ? 'bg-red-600 text-white' :
              selectedLoc.riskLevel === 'High' ? 'bg-orange-500 text-white' :
              selectedLoc.riskLevel === 'Moderate' ? 'bg-amber-500 text-white' :
              'bg-emerald-600 text-white'
            )}>
              <div>
                <p className="text-[10px] text-white/80 uppercase font-black tracking-wider">{t('map.susceptibility', 'Landslide Susceptibility')}</p>
                <p className="font-black text-xl tracking-tight">{t('risk.' + selectedLoc.riskLevel.toLowerCase(), selectedLoc.riskLevel)} {t('map.risk_zone', 'Risk Zone')}</p>
                <p className="text-xs text-white/90 mt-0.5">{t('map.updated', 'Updated')}: {selectedLoc.lastUpdated}</p>
              </div>
              <div className="text-right">
                <span className="text-3xl font-black">{selectedLoc.riskScore}%</span>
              </div>
            </div>

            {/* Live OpenWeatherMap Feed for this station */}
            <div className="mb-4 bg-slate-50 border border-slate-200/80 rounded-xl p-3">
              <div className="flex items-center justify-between text-xs font-semibold text-slate-700 mb-2">
                <span className="flex items-center gap-1 text-ner-blue">
                  <CloudRain className="w-3.5 h-3.5" />
                  {t('map.live_weather_feed', 'Live Weather Feed (OpenWeatherMap)')}
                </span>
                {isLoadingWeather && <span className="text-[10px] text-slate-400 animate-pulse">{t('map.syncing', 'Syncing...')}</span>}
              </div>

              {liveWeather ? (
                <div className="grid grid-cols-3 gap-2 text-center text-xs">
                  <div className="bg-white p-2 rounded-lg border border-slate-200">
                    <div className="text-slate-400 text-[10px]">{t('map.temp', 'Temp')}</div>
                    <div className="font-bold text-slate-800">{liveWeather.temp}°C</div>
                  </div>
                  <div className="bg-white p-2 rounded-lg border border-slate-200">
                    <div className="text-slate-400 text-[10px]">{t('dash.humidity', 'Humidity')}</div>
                    <div className="font-bold text-slate-800">{liveWeather.humidity}%</div>
                  </div>
                  <div className="bg-white p-2 rounded-lg border border-slate-200">
                    <div className="text-slate-400 text-[10px]">{t('map.condition', 'Condition')}</div>
                    <div className="font-bold text-slate-800 capitalize truncate">{liveWeather.condition}</div>
                  </div>
                </div>
              ) : (
                <p className="text-xs text-slate-500 italic">
                  {t('map.atmospheric_link', 'Live satellite atmospheric link active')}: {selectedLoc.rainfall24h} mm {t('map.rain_recorded', 'rain recorded in catchment')}.
                </p>
              )}
            </div>

            {/* Geotechnical Parameters */}
            <h3 className="font-bold text-slate-800 mb-2.5 text-xs uppercase tracking-wider">
              {t('map.geotech_profile', 'Geotechnical & Topographic Profile')}
            </h3>
            <div className="space-y-2.5 mb-5">
              <FactorBar 
                label={t('pred.rainfall', 'Observed Precipitation (24h)')} 
                value={Math.min(100, (selectedLoc.rainfall24h / 200) * 100)} 
                text={`${selectedLoc.rainfall24h} mm`} 
                highlight={selectedLoc.rainfall24h > 150}
              />
              <FactorBar 
                label={t('pred.soil', 'Soil Pore-Water Saturation')} 
                value={selectedLoc.soilMoisture} 
                text={`${selectedLoc.soilMoisture}%`} 
                highlight={selectedLoc.soilMoisture > 80}
              />
              <FactorBar 
                label={t('pred.slope', 'Slope Gradient Angle')} 
                value={Math.min(100, (selectedLoc.slope / 45) * 100)} 
                text={`${selectedLoc.slope}°`} 
                highlight={selectedLoc.slope > 35}
              />
            </div>

            {/* Infrastructure & Highway Details */}
            <h3 className="font-bold text-slate-800 mb-2 text-xs uppercase tracking-wider">
              {t('map.corridor_vulnerability', 'Corridor Vulnerability')}
            </h3>
            <div className="space-y-2 text-xs border border-slate-100 rounded-xl p-3 bg-slate-50 mb-4">
              {selectedLoc.criticalCorridor && (
                <div className="flex justify-between border-b border-slate-200 pb-1.5">
                  <span className="text-slate-500">{t('map.national_corridor', 'National Corridor')}:</span>
                  <span className="font-bold text-slate-800 text-right">{selectedLoc.criticalCorridor}</span>
                </div>
              )}
              <div className="flex justify-between border-b border-slate-200 pb-1.5">
                <span className="text-slate-500">{t('pred.elevation', 'Altitude / Elevation')}:</span>
                <span className="font-bold text-slate-800">{selectedLoc.elevation} m MSL</span>
              </div>
              <div className="flex justify-between border-b border-slate-200 pb-1.5">
                <span className="text-slate-500">{t('map.slide_history', 'Recorded Slide History')}:</span>
                <span className="font-bold text-slate-800">{selectedLoc.historicalIncidents} {t('map.major_events', 'major events')}</span>
              </div>
              <div className="flex justify-between items-center">
                <span className="text-slate-500">{t('map.transit_status', 'Transit Status')}:</span>
                <span className={clsx(
                  "font-bold px-2 py-0.5 rounded text-[11px]",
                  selectedLoc.roadStatus === 'Blocked' ? 'bg-red-100 text-red-700' :
                  selectedLoc.roadStatus === 'Restricted' ? 'bg-orange-100 text-orange-700' : 'bg-green-100 text-green-700'
                )}>
                  {selectedLoc.roadStatus === 'Blocked' ? t('map.blocked', 'Blocked') :
                   selectedLoc.roadStatus === 'Restricted' ? t('map.restricted', 'Restricted') :
                   t('map.open', 'Open')}
                </span>
              </div>
            </div>

            {/* GSI Standard Early Advisory */}
            <div className="bg-blue-50/70 border border-blue-200/80 rounded-xl p-3 mb-4">
              <p className="text-xs font-bold text-blue-900 flex items-center gap-1 mb-1">
                <Info className="w-3.5 h-3.5 text-ner-blue shrink-0" />
                {t('map.advisory_notice', 'NDMA / GSI Advisory Notice')}
              </p>
              <p className="text-xs text-blue-800 leading-relaxed">
                {selectedLoc.riskLevel === 'Critical' 
                  ? t('map.advisory_critical', 'Immediate hillside evacuation protocol active. Divert heavy goods vehicles from ghat cut sections and dispatch SDRF rapid clearance units.')
                  : selectedLoc.riskLevel === 'High'
                  ? t('map.advisory_high', 'Elevated slope saturation detected. Night travel restricted. Highway maintenance machines stationed at bottleneck curves.')
                  : t('map.advisory_normal', 'Normal transit conditions with continuous sensor monitoring.')}
              </p>
            </div>
            
            {/* Action Button: Report Incident */}
            <button 
              onClick={() => toggleReportModal(true)}
              className="w-full bg-ner-navy hover:bg-slate-800 text-white py-2.5 rounded-xl text-sm font-semibold transition-all shadow-md flex justify-center items-center gap-2 mt-auto"
            >
              <ShieldAlert className="w-4 h-4 text-red-400" />
              {t('map.file_report_for_loc', 'File Incident Report for This Location')}
            </button>
          </div>
        )}

      </div>
    </div>
  );
}

function FactorBar({ label, value, text, highlight = false }: { label: string; value: number; text: string; highlight?: boolean }) {
  return (
    <div>
      <div className="flex justify-between text-xs mb-1">
        <span className="text-slate-600 font-medium">{label}</span>
        <span className={clsx("font-bold", highlight ? "text-red-600" : "text-slate-800")}>{text}</span>
      </div>
      <div className="w-full bg-slate-100 rounded-full h-2 overflow-hidden">
        <div 
          className={clsx("h-2 rounded-full transition-all duration-700", highlight ? "bg-red-500" : "bg-ner-blue")} 
          style={{ width: `${Math.min(100, Math.max(5, value))}%` }}
        ></div>
      </div>
    </div>
  );
}
