import React, { useState, useEffect } from 'react';
import { 
  TriangleAlert, Activity, Users, ShieldAlert, Navigation2, 
  CloudRain, Wind, Droplets, RefreshCw
} from 'lucide-react';
import { useStore } from '../store/useStore';
import { useTranslation } from '../i18n/useTranslation';
import { riskLocations } from '../data/mockData';
import { RiskMapComponent } from '../components/RiskMapComponent';
import { fetchWeatherByCoords, type LiveWeatherData } from '../services/weatherService';
import clsx from 'clsx';
import { Link } from 'react-router-dom';

const SPOTLIGHT_STATIONS = [
  { name: 'Wayanad, Kerala', lat: 11.5543, lng: 76.1340, region: 'Western Ghats' },
  { name: 'Joshimath, Uttarakhand', lat: 30.5526, lng: 79.5630, region: 'Western Himalayas' },
  { name: 'Shimla, HP', lat: 31.1048, lng: 77.1734, region: 'Western Himalayas' },
  { name: 'Gangtok, Sikkim', lat: 27.3314, lng: 88.6138, region: 'North-East' },
  { name: 'Ramban, J&K', lat: 33.2427, lng: 75.1951, region: 'Western Himalayas' },
];

export function Dashboard() {
  const { alerts, reports, toggleReportModal, selectedRegion, setSelectedRegion } = useStore();
  const { t } = useTranslation();
  
  const [activeSpotlight, setActiveSpotlight] = useState(SPOTLIGHT_STATIONS[0]);
  const [liveWeather, setLiveWeather] = useState<LiveWeatherData | null>(null);
  const [isLoadingWeather, setIsLoadingWeather] = useState(false);

  // Fetch live weather from OpenWeatherMap for the spotlight station
  useEffect(() => {
    let isCancelled = false;
    async function loadWeather() {
      setIsLoadingWeather(true);
      try {
        const data = await fetchWeatherByCoords(activeSpotlight.lat, activeSpotlight.lng);
        if (!isCancelled && data) {
          setLiveWeather(data);
        }
      } catch (err) {
        console.error(err);
      } finally {
        if (!isCancelled) setIsLoadingWeather(false);
      }
    }
    loadWeather();
    return () => { isCancelled = true; };
  }, [activeSpotlight]);

  // Regional filtering stats
  const activeLocations = selectedRegion === 'All India' 
    ? riskLocations 
    : riskLocations.filter(loc => loc.region === selectedRegion);

  const highRiskCount = activeLocations.filter(loc => loc.riskLevel === 'High' || loc.riskLevel === 'Critical').length;
  const criticalCount = activeLocations.filter(loc => loc.riskLevel === 'Critical').length;
  const activeAlertsCount = alerts.filter(a => !a.isReviewed && (selectedRegion === 'All India' || a.region === selectedRegion)).length;
  const blockedRoadsCount = activeLocations.filter(loc => loc.roadStatus === 'Blocked').length;

  return (
    <div className="flex flex-col min-h-full gap-6 pb-6 select-none">
      
      {/* Top Banner & Quick Controls */}
      <div className="flex flex-col md:flex-row justify-between items-start md:items-center gap-4">
        <div>
          <div className="flex items-center gap-2 mb-1">
            <span className="bg-ner-blue/10 text-ner-blue px-2.5 py-0.5 rounded-full text-xs font-bold uppercase tracking-wider">
              {t('dash.badge_ew', 'National Landslide Early Warning')}
            </span>
            <span className="text-xs text-slate-400 font-medium">
              {t('dash.badge_cmd', 'Geological Survey of India & NDMA Integrated Command')}
            </span>
          </div>
          <h1 className="text-2xl font-bold text-slate-900">
            {t('dash.title', 'Pan-India Disaster Risk Monitoring Dashboard')}
          </h1>
          <p className="text-slate-500 text-sm">
            {t('dash.desc', 'Live multi-sensor geotechnical and OpenWeatherMap satellite surveillance across high-vulnerability hill corridors.')}
          </p>
        </div>

        {/* Region Filter & Report Button */}
        <div className="flex items-center gap-2">
          <button 
            onClick={() => toggleReportModal(true)}
            className="bg-ner-blue hover:bg-blue-700 text-white px-4 py-2 rounded-xl text-sm font-semibold shadow-sm transition-all flex items-center gap-2 cursor-pointer"
          >
            <ShieldAlert className="w-4 h-4 text-red-300" />
            {t('report.incident', 'Report Incident')}
          </button>
        </div>
      </div>

      {/* Region Filter Bar */}
      <div className="flex items-center gap-2 overflow-x-auto py-1 shrink-0 no-scrollbar">
        {['All India', 'Western Himalayas', 'Western Ghats', 'North-East', 'Eastern Ghats'].map((reg) => (
          <button
            key={reg}
            onClick={() => setSelectedRegion(reg as any)}
            className={clsx(
              "px-3 py-1.5 rounded-xl text-xs font-semibold whitespace-nowrap transition-all border cursor-pointer",
              selectedRegion === reg
                ? "bg-ner-navy text-white border-ner-navy shadow-sm"
                : "bg-white text-slate-600 border-slate-200 hover:bg-slate-50"
            )}
          >
            {reg === 'All India' ? `🇮🇳 ${t('region.all_india', 'All India Overview')}` :
             reg === 'Western Himalayas' ? `🏔️ ${t('region.himalayas', 'Western Himalayas')}` :
             reg === 'Western Ghats' ? `🌊 ${t('region.ghats', 'Western Ghats & Konkan')}` :
             reg === 'North-East' ? `🌲 ${t('region.northeast', 'North-Eastern Region')}` : `⛰️ ${t('region.eghats', 'Eastern Ghats')}`}
          </button>
        ))}
      </div>

      {/* Top 5 Key Metrics Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4">
        <StatsCard 
          title={t('dash.stat.critical_high', 'Critical & High Risk')} 
          value={highRiskCount} 
          icon={TriangleAlert} 
          trend={`${criticalCount} ${t('dash.stat.hotspots', 'Critical hotspots')}`} 
          color="text-red-500" 
          bg="bg-red-50" 
        />
        <StatsCard 
          title={t('dash.stat.active_alerts', 'Active Alerts')} 
          value={activeAlertsCount} 
          icon={BellAlertIcon} 
          trend={t('dash.stat.breaches', 'Real-time threshold breaches')} 
          color="text-orange-500" 
          bg="bg-orange-50" 
        />
        <StatsCard 
          title={t('dash.stat.incidents', 'Field Incidents')} 
          value={reports.length} 
          icon={Users} 
          trend={t('dash.stat.reporters', 'Citizens & Field Officers')} 
          color="text-blue-500" 
          bg="bg-blue-50" 
        />
        <StatsCard 
          title={t('dash.stat.blocked_roads', 'Blocked Corridors')} 
          value={blockedRoadsCount} 
          icon={Navigation2} 
          trend={t('dash.stat.clearance', 'Immediate clearance req.')} 
          color="text-amber-500" 
          bg="bg-amber-50" 
        />
        <StatsCard 
          title={t('dash.stat.stations', 'Monitored Stations')} 
          value={activeLocations.length} 
          icon={Activity} 
          trend={t('dash.stat.sensors', 'Telemetry sensors active')} 
          color="text-emerald-500" 
          bg="bg-emerald-50" 
        />
      </div>

      {/* Mid Section: GIS Map + Live Weather & Alert Feed */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6 flex-1 min-h-[460px]">
        
        {/* Left 2 Cols: Interactive Pan-India Map */}
        <div className="lg:col-span-2 bg-slate-900 rounded-2xl shadow-sm border border-slate-200 p-3 flex flex-col relative z-0">
          <div className="flex justify-between items-center px-2 py-1 mb-2 text-white">
            <div className="flex items-center gap-2">
              <h3 className="font-bold text-sm tracking-wide">{t('dash.geospatial_title', 'Pan-India Geospatial Risk Surveillance')}</h3>
              <span className="text-[10px] bg-white/10 px-2 py-0.5 rounded-full text-slate-300 font-medium">
                {selectedRegion}
              </span>
            </div>
            <Link to="/risk-map" className="text-xs text-blue-400 hover:text-blue-300 font-semibold flex items-center gap-1">
              {t('dash.fullscreen_gis', 'Full Screen GIS →')}
            </Link>
          </div>
          <div className="flex-1 rounded-xl overflow-hidden border border-slate-800">
            <RiskMapComponent 
              compact={true}
              selectedRegion={selectedRegion}
              onRegionChange={(reg) => setSelectedRegion(reg as any)}
            />
          </div>
        </div>

        {/* Right Col: Live Weather Telemetry + Active Warning Feed */}
        <div className="flex flex-col gap-5">
          
          {/* Live OpenWeatherMap Telemetry Card */}
          <div className="bg-white rounded-2xl shadow-sm border border-slate-200 p-5">
            <div className="flex items-center justify-between mb-3">
              <div>
                <h3 className="font-bold text-slate-800 text-sm flex items-center gap-1.5">
                  <CloudRain className="w-4 h-4 text-ner-blue" />
                  {t('dash.live_weather', 'Live Weather Feed (OpenWeatherMap)')}
                </h3>
                <span className="text-[11px] text-slate-400">{t('dash.direct_feed', 'Direct satellite sensor feed')}</span>
              </div>
              <div className="flex gap-1">
                {isLoadingWeather && (
                  <RefreshCw className="w-3.5 h-3.5 text-ner-blue animate-spin" />
                )}
              </div>
            </div>

            {/* Quick Station Selector for Weather */}
            <div className="flex gap-1 overflow-x-auto pb-1 mb-3 no-scrollbar">
              {SPOTLIGHT_STATIONS.map((station) => (
                <button
                  key={station.name}
                  onClick={() => setActiveSpotlight(station)}
                  className={clsx(
                    "px-2 py-0.5 rounded-lg text-[11px] font-medium whitespace-nowrap transition-colors cursor-pointer",
                    activeSpotlight.name === station.name
                      ? "bg-ner-blue text-white"
                      : "bg-slate-100 text-slate-600 hover:bg-slate-200"
                  )}
                >
                  {station.name.split(',')[0]}
                </button>
              ))}
            </div>

            {/* Weather Metric Display */}
            {liveWeather ? (
              <div className="space-y-3">
                <div className="flex items-center justify-between bg-slate-50 p-3 rounded-xl border border-slate-100">
                  <div>
                    <span className="text-xs text-slate-500 font-medium">{liveWeather.name}, IN</span>
                    <div className="text-2xl font-black text-slate-900">{liveWeather.temp}°C</div>
                    <span className="text-xs text-slate-600 capitalize">{liveWeather.description}</span>
                  </div>
                  <div className="text-right">
                    <span className="text-[11px] text-slate-400 block">{t('dash.rainfall_telemetry', 'Rainfall Telemetry')}</span>
                    <span className="text-lg font-bold text-blue-600">
                      {liveWeather.rain1h > 0 ? `${liveWeather.rain1h} mm/hr` : t('dash.trace_rain', 'Trace rain')}
                    </span>
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-2 text-xs">
                  <div className="bg-slate-50 p-2 rounded-lg border border-slate-100 flex items-center justify-between">
                    <span className="text-slate-500 flex items-center gap-1"><Droplets className="w-3.5 h-3.5 text-blue-500" /> {t('dash.humidity', 'Humidity')}</span>
                    <span className="font-bold text-slate-800">{liveWeather.humidity}%</span>
                  </div>
                  <div className="bg-slate-50 p-2 rounded-lg border border-slate-100 flex items-center justify-between">
                    <span className="text-slate-500 flex items-center gap-1"><Wind className="w-3.5 h-3.5 text-teal-500" /> {t('dash.wind', 'Wind')}</span>
                    <span className="font-bold text-slate-800">{liveWeather.windSpeed} m/s</span>
                  </div>
                </div>
              </div>
            ) : (
              <div className="py-6 text-center text-xs text-slate-400">
                {t('dash.fetching_telemetry', 'Fetching OpenWeatherMap telemetry...')}
              </div>
            )}
          </div>

          {/* Recent Regional Alerts Feed */}
          <div className="bg-white rounded-2xl shadow-sm border border-slate-200 p-5 flex-1 flex flex-col">
            <div className="flex justify-between items-center mb-3">
              <h3 className="font-bold text-slate-800 text-sm">{t('dash.warning_feed', 'Critical Warning Feed')}</h3>
              <Link to="/alerts" className="text-xs text-ner-blue font-semibold hover:underline">
                {t('dash.view_all', 'View All')} ({alerts.length})
              </Link>
            </div>
            
            <div className="space-y-2.5 flex-1 overflow-y-auto max-h-56 pr-1">
              {alerts.slice(0, 3).map(alert => (
                <div key={alert.id} className="p-3 rounded-xl border border-red-100 bg-red-50/60 flex flex-col gap-1 text-xs">
                  <div className="flex justify-between items-start">
                    <span className="font-bold text-red-700 uppercase tracking-wider">{alert.region} &bull; {alert.level}</span>
                    <span className="text-slate-400">{alert.time}</span>
                  </div>
                  <p className="text-slate-800 font-medium line-clamp-2">{alert.reason}</p>
                </div>
              ))}
            </div>
          </div>

        </div>

      </div>

    </div>
  );
}

function StatsCard({ title, value, icon: Icon, trend, color, bg }: any) {
  return (
    <div className="bg-white p-4 rounded-2xl border border-slate-200/90 shadow-sm flex flex-col hover:shadow-md transition-shadow">
      <div className="flex justify-between items-start mb-1">
        <h3 className="text-slate-500 text-xs font-semibold uppercase tracking-wider">{title}</h3>
        <div className={`p-1.5 rounded-xl ${bg} ${color}`}>
          <Icon className="w-4 h-4" />
        </div>
      </div>
      <div className="mt-1">
        <span className="text-2xl font-black text-slate-800">{value}</span>
      </div>
      <p className="text-[11px] text-slate-400 mt-1 font-medium">{trend}</p>
    </div>
  );
}

function BellAlertIcon(props: any) {
  return <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" {...props}><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 0 1-3.46 0"/><path d="m21 5-4-4"/></svg>;
}
