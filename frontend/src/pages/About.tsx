import React from 'react';
import { 
  Shield, Target, Cpu, Map, CloudRain, Bell, Rss, ArrowDown, 
  Layers, Navigation, Sparkles 
} from 'lucide-react';
import { useTranslation } from '../i18n/useTranslation';

export function About() {
  const { t } = useTranslation();

  return (
    <div className="max-w-5xl mx-auto pb-12 select-none">
      
      {/* Title */}
      <div className="text-center mb-10">
        <div className="inline-flex items-center gap-2 bg-ner-blue/10 text-ner-blue px-3 py-1 rounded-full text-xs font-bold uppercase tracking-wider mb-2">
          🇮🇳 {t('about.badge', 'National Disaster Management Initiative • SIH 2026')}
        </div>
        <h1 className="text-3xl font-extrabold text-slate-900 tracking-tight mb-2">
          {t('about.title', 'About BHARAT-LENS')}
        </h1>
        <p className="text-base text-slate-600 max-w-2xl mx-auto">
          {t('about.subtitle', 'Pan-India Landslide Early Warning, Geotechnical Susceptibility Prediction & Geospatial Intelligence Architecture')}
        </p>
      </div>

      {/* Problem & Solution */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-10">
        <div className="bg-white p-6 rounded-2xl border border-slate-200 shadow-sm">
          <div className="w-10 h-10 bg-red-50 text-red-600 rounded-xl flex items-center justify-center mb-3">
            <Target className="w-5 h-5" />
          </div>
          <h2 className="text-lg font-bold text-slate-900 mb-2">{t('about.hazard_landscape', 'The Pan-India Hazard Landscape')}</h2>
          <p className="text-xs text-slate-600 leading-relaxed">
            {t('about.hazard_desc', 'Over 12.6% of India\'s landmass (approx. 4.2 lakh sq. km) spanning 19 States and Union Territories is chronically prone to landslides. From catastrophic debris flows in Wayanad & Idukki to extreme slope subsidence in Joshimath and Ramban NH-44, vulnerable mountain communities face severe loss of life.')}
          </p>
        </div>

        <div className="bg-white p-6 rounded-2xl border border-slate-200 shadow-sm">
          <div className="w-10 h-10 bg-blue-50 text-ner-blue rounded-xl flex items-center justify-center mb-3">
            <Shield className="w-5 h-5" />
          </div>
          <h2 className="text-lg font-bold text-slate-900 mb-2">{t('about.solution_title', 'Our Unified National Solution')}</h2>
          <p className="text-xs text-slate-600 leading-relaxed">
            {t('about.solution_desc', 'BHARAT-LENS unifies satellite feeds, live meteorology, and geotechnical AI to deliver actionable early warnings before disaster strikes across all Indian mountain states.')}
          </p>
        </div>
      </div>

      {/* API Integrations Showcase Card */}
      <div className="bg-gradient-to-r from-slate-900 via-ner-navy to-slate-900 text-white rounded-3xl p-8 mb-10 shadow-xl border border-slate-800">
        <div className="flex items-center gap-2 mb-3">
          <Sparkles className="w-5 h-5 text-amber-400" />
          <h2 className="text-lg font-bold text-white uppercase tracking-wider">
            {t('about.ecosystem_title', 'Integrated API Ecosystem & Engines')}
          </h2>
        </div>
        <p className="text-slate-300 text-xs mb-6 max-w-3xl leading-relaxed">
          {t('about.ecosystem_desc', 'The application seamlessly connects multiple live external cloud services and geospatial APIs configured in the environment:')}
        </p>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
          <div className="bg-white/10 backdrop-blur-md rounded-2xl p-4 border border-white/10">
            <div className="flex items-center gap-2 mb-2 text-blue-400 font-bold text-sm">
              <Navigation className="w-4 h-4" />
              {t('about.gmaps_title', 'Google Maps API')}
            </div>
            <p className="text-xs text-slate-300 leading-relaxed">
              {t('about.gmaps_desc', 'Provides interactive Pan-India GIS rendering, terrain & hybrid satellite views, coordinate picking, georeferenced hazard markers, and dynamic route monitoring.')}
            </p>
          </div>

          <div className="bg-white/10 backdrop-blur-md rounded-2xl p-4 border border-white/10">
            <div className="flex items-center gap-2 mb-2 text-sky-400 font-bold text-sm">
              <CloudRain className="w-4 h-4" />
              {t('about.owm_title', 'OpenWeatherMap API')}
            </div>
            <p className="text-xs text-slate-300 leading-relaxed">
              {t('about.owm_desc', 'Supplies real-time meteorological telemetry and live radar precipitation tile overlays.')}
            </p>
          </div>

          <div className="bg-white/10 backdrop-blur-md rounded-2xl p-4 border border-white/10">
            <div className="flex items-center gap-2 mb-2 text-emerald-400 font-bold text-sm">
              <Cpu className="w-4 h-4" />
              {t('about.gsi_title', 'GSI AI/ML Risk Model')}
            </div>
            <p className="text-xs text-slate-300 leading-relaxed">
              {t('about.gsi_desc', 'Calculates dynamic susceptibility using Antecedent Precipitation Index, regolith pore-water saturation, and slope thresholds.')}
            </p>
          </div>

          <div className="bg-white/10 backdrop-blur-md rounded-2xl p-4 border border-white/10">
            <div className="flex items-center gap-2 mb-2 text-amber-400 font-bold text-sm">
              <Layers className="w-4 h-4" />
              {t('about.bhuvan_title', 'ISRO Bhuvan & Broadcast')}
            </div>
            <p className="text-xs text-slate-300 leading-relaxed">
              {t('about.bhuvan_desc', 'Integrates multi-layer topographic base tiles, Web Audio emergency sirens, and multi-language field advisories.')}
            </p>
          </div>
        </div>
      </div>

      {/* System Architecture */}
      <h2 className="text-xl font-bold text-slate-900 mb-5 text-center">
        {t('about.arch_title', 'End-to-End System Architecture')}
      </h2>

      <div className="bg-white rounded-3xl border border-slate-200 shadow-sm p-8 mb-10">
        <div className="flex flex-col items-center">
          
          <div className="grid grid-cols-2 md:grid-cols-4 gap-3 w-full mb-6">
            <ArchNode icon={CloudRain} label={t('about.owm_title', 'OpenWeatherMap API')} desc={t('about.owm_radar', 'Live precipitation & radar')} />
            <ArchNode icon={Map} label={t('about.gmaps_title', 'Google Maps API')} desc={t('about.gis_terrain', 'Hybrid GIS & terrain DEM')} />
            <ArchNode icon={Shield} label={t('about.gsi_title', 'GSI Historical Data')} desc={t('about.gsi_registry', '4.2L sq. km slide registry')} />
            <ArchNode icon={Rss} label={t('about.crowdsource', 'Crowdsourced Reports')} desc={t('about.officers_gps', 'Field officers & mobile GPS')} />
          </div>

          <ArrowDown className="text-slate-300 w-5 h-5 mb-3" />
          
          <div className="bg-slate-800 text-white px-6 py-3 rounded-2xl font-bold w-full max-w-md text-center shadow-md border-b-4 border-ner-blue mb-3 text-xs">
            {t('about.pipeline', 'Geospatial Data Pipeline & Antecedent Moisture Calculator')}
          </div>

          <ArrowDown className="text-slate-300 w-5 h-5 mb-3" />

          <div className="bg-gradient-to-r from-ner-blue to-blue-600 text-white px-8 py-4 rounded-2xl font-bold w-full max-w-md text-center shadow-md mb-3 flex flex-col items-center gap-1">
            <span className="text-sm">{t('about.ml_engine', 'Multi-Variate Heuristic ML Risk Engine')}</span>
            <span className="text-[10px] font-normal text-blue-100">
              {t('about.ml_weights', 'Rainfall Trigger (35%) + Soil Saturation (25%) + Slope Gradient (20%) + Altitude (10%) + History (10%)')}
            </span>
          </div>

          <ArrowDown className="text-slate-300 w-5 h-5 mb-3" />

          <div className="flex flex-wrap justify-center gap-4 w-full max-w-xl text-xs">
            <div className="flex-1 bg-slate-50 border border-slate-200 p-3.5 rounded-2xl text-center font-bold text-slate-800 shadow-xs">
              <Map className="w-5 h-5 text-ner-blue mx-auto mb-1" />
              {t('about.gis_command', 'Pan-India GIS Command Map')}
            </div>
            <div className="flex-1 bg-slate-50 border border-slate-200 p-3.5 rounded-2xl text-center font-bold text-slate-800 shadow-xs">
              <Bell className="w-5 h-5 text-red-500 mx-auto mb-1" />
              {t('about.broadcast_alerts', 'NDRF & SDRF Broadcast Alerts')}
            </div>
          </div>

        </div>
      </div>

      {/* 4 Mountain Corridors Monitored */}
      <h2 className="text-xl font-bold text-slate-900 mb-4 text-center">
        {t('about.corridors_title', 'National Mountain Corridors Under Active Surveillance')}
      </h2>

      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        {[
          {
            title: t('region.himalayas', 'Western Himalayas'),
            states: 'Uttarakhand, Himachal, J&K',
            hotspots: 'Joshimath, Kedarnath, Shimla, Ramban NH-44',
            color: 'border-red-200 bg-red-50/40 text-red-900'
          },
          {
            title: t('region.ghats', 'Western Ghats & Konkan'),
            states: 'Kerala, Maharashtra, Karnataka, TN',
            hotspots: 'Wayanad, Idukki, Irshalwadi, Kodagu, Ooty',
            color: 'border-orange-200 bg-orange-50/40 text-orange-900'
          },
          {
            title: t('region.northeast', 'North-Eastern Region'),
            states: 'Sikkim, WB, Assam, Meghalaya, Mizoram',
            hotspots: 'Gangtok, Darjeeling, Aizawl, Shillong, Tupul',
            color: 'border-amber-200 bg-amber-50/40 text-amber-900'
          },
          {
            title: t('region.eghats', 'Eastern Ghats & Central'),
            states: 'Odisha, Andhra Pradesh',
            hotspots: 'Koraput, Araku Valley, Ananthagiri Ghat',
            color: 'border-emerald-200 bg-emerald-50/40 text-emerald-900'
          }
        ].map((c, i) => (
          <div key={i} className={`p-4 rounded-2xl border ${c.color} shadow-xs`}>
            <h3 className="font-bold text-sm mb-1">{c.title}</h3>
            <p className="text-[11px] font-medium text-slate-600 mb-2">{c.states}</p>
            <div className="text-[10px] text-slate-500">
              <b>{t('about.monitored', 'Monitored')}:</b> {c.hotspots}
            </div>
          </div>
        ))}
      </div>

    </div>
  );
}

function ArchNode({ icon: Icon, label, desc }: { icon: any; label: string; desc: string }) {
  return (
    <div className="flex flex-col items-center bg-slate-50 border border-slate-200 p-3.5 rounded-2xl text-center">
      <Icon className="w-5 h-5 text-ner-blue mb-1" />
      <span className="text-xs font-bold text-slate-800">{label}</span>
      <span className="text-[10px] text-slate-400 mt-0.5">{desc}</span>
    </div>
  );
}
