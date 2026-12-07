import React, { useState } from 'react';
import { BarChart3, TrendingUp, AlertTriangle } from 'lucide-react';
import { 
  BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer,
  AreaChart, Area
} from 'recharts';
import { riskLocations } from '../data/mockData';
import { useTranslation } from '../i18n/useTranslation';
import clsx from 'clsx';

export function Analytics() {
  const { t } = useTranslation();
  const [selectedRegion, setSelectedRegion] = useState<string>('All India');

  // State-by-state vulnerability ranking
  const stateHazardData = [
    { state: 'Kerala', score: 93, slides: 28 },
    { state: 'Uttarakhand', score: 91, slides: 24 },
    { state: 'J&K', score: 88, slides: 31 },
    { state: 'Sikkim', score: 87, slides: 23 },
    { state: 'Himachal', score: 86, slides: 21 },
    { state: 'Maharashtra', score: 83, slides: 18 },
    { state: 'Meghalaya', score: 81, slides: 16 },
    { state: 'Karnataka', score: 79, slides: 16 },
    { state: 'Tamil Nadu', score: 77, slides: 12 },
  ];

  // Monsoon seasonal incidence across Indian mountain corridors
  const seasonalDynamics = [
    { month: 'Jan', 'Western Himalayas': 6, 'Western Ghats': 1, 'North-East': 2 },
    { month: 'Feb', 'Western Himalayas': 8, 'Western Ghats': 1, 'North-East': 3 },
    { month: 'Mar', 'Western Himalayas': 9, 'Western Ghats': 2, 'North-East': 5 },
    { month: 'Apr', 'Western Himalayas': 7, 'Western Ghats': 4, 'North-East': 12 },
    { month: 'May', 'Western Himalayas': 11, 'Western Ghats': 12, 'North-East': 24 },
    { month: 'Jun', 'Western Himalayas': 28, 'Western Ghats': 46, 'North-East': 54 },
    { month: 'Jul', 'Western Himalayas': 58, 'Western Ghats': 64, 'North-East': 62 },
    { month: 'Aug', 'Western Himalayas': 52, 'Western Ghats': 58, 'North-East': 56 },
    { month: 'Sep', 'Western Himalayas': 32, 'Western Ghats': 38, 'North-East': 40 },
    { month: 'Oct', 'Western Himalayas': 12, 'Western Ghats': 24, 'North-East': 18 },
    { month: 'Nov', 'Western Himalayas': 7, 'Western Ghats': 16, 'North-East': 6 },
    { month: 'Dec', 'Western Himalayas': 9, 'Western Ghats': 3, 'North-East': 3 },
  ];

  // Dynamic rainfall vs risk scores for top Indian hill stations
  const rainfallVsRisk = riskLocations
    .filter(l => selectedRegion === 'All India' || l.region === selectedRegion)
    .slice(0, 6)
    .map(loc => ({
      name: loc.name.split('(')[0].split(',')[0].trim(),
      rainfall: loc.rainfall24h,
      risk: loc.riskScore,
    }));

  const topCriticalHotspots = [...riskLocations]
    .filter(l => selectedRegion === 'All India' || l.region === selectedRegion)
    .sort((a, b) => b.riskScore - a.riskScore)
    .slice(0, 5);

  return (
    <div className="flex flex-col gap-6 pb-8">
      
      {/* Header & Controls */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-3">
        <div>
          <div className="flex items-center gap-2 mb-1">
            <span className="bg-ner-blue/10 text-ner-blue px-2.5 py-0.5 rounded-full text-xs font-bold uppercase tracking-wider">
              {t('ana.badge', 'National Geomorphic Analytics')}
            </span>
          </div>
          <h1 className="text-2xl font-bold text-slate-900 flex items-center gap-2">
            <BarChart3 className="text-ner-blue" />
            {t('ana.title', 'Pan-India Landslide Analytics & Trends')}
          </h1>
          <p className="text-slate-500 text-sm mt-0.5">
            {t('ana.desc', 'Geospatial correlation of precipitation triggers, regolith shear failure, and historical slide recurrence.')}
          </p>
        </div>

        {/* Region filter */}
        <div className="flex bg-white p-1 rounded-xl border border-slate-200 shadow-sm text-xs">
          {['All India', 'Western Himalayas', 'Western Ghats', 'North-East'].map(r => (
            <button
              key={r}
              onClick={() => setSelectedRegion(r)}
              className={clsx(
                "px-3 py-1.5 rounded-lg font-semibold transition-all",
                selectedRegion === r ? "bg-ner-navy text-white" : "text-slate-600 hover:bg-slate-100"
              )}
            >
              {r === 'All India' ? `🇮🇳 ${t('region.all_india', 'All India')}` :
               r === 'Western Himalayas' ? `🏔️ ${t('region.himalayas', 'Western Himalayas')}` :
               r === 'Western Ghats' ? `🌊 ${t('region.ghats', 'Western Ghats')}` :
               `🌲 ${t('region.northeast', 'North-East')}`}
            </button>
          ))}
        </div>
      </div>

      {/* Row 1: Rainfall vs Risk & State Hazard Comparison */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        
        {/* Rainfall vs Landslide Risk Bar Chart */}
        <div className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm flex flex-col">
          <div className="flex justify-between items-center mb-3">
            <div>
              <h3 className="font-bold text-slate-800 text-base">{t('ana.rainfall_vs_risk', 'Rainfall (24h) vs Landslide Susceptibility')}</h3>
              <p className="text-xs text-slate-400">{t('ana.rainfall_vs_risk_sub', 'Comparing observed downpour with ML risk index')}</p>
            </div>
            <span className="text-[11px] bg-blue-50 text-blue-700 font-bold px-2 py-1 rounded-md">
              {selectedRegion}
            </span>
          </div>
          <div className="w-full h-72">
            <ResponsiveContainer width="100%" height={270}>
              <BarChart data={rainfallVsRisk} margin={{ top: 10, right: 10, left: -10, bottom: 0 }}>
                <CartesianGrid strokeDasharray="3 3" vertical={false} stroke="#f1f5f9" />
                <XAxis dataKey="name" axisLine={false} tickLine={false} tick={{fontSize: 11, fill: '#64748b'}} />
                <YAxis yAxisId="left" orientation="left" stroke="#3b82f6" axisLine={false} tickLine={false} tick={{fontSize: 11}} />
                <YAxis yAxisId="right" orientation="right" stroke="#ef4444" axisLine={false} tickLine={false} tick={{fontSize: 11}} />
                <Tooltip 
                  contentStyle={{ backgroundColor: '#1e293b', border: 'none', borderRadius: '12px', color: '#fff', fontSize: '12px' }}
                />
                <Legend wrapperStyle={{ fontSize: '12px', paddingTop: '6px' }} />
                <Bar yAxisId="left" dataKey="rainfall" name="24h Rainfall (mm)" fill="#3b82f6" radius={[6, 6, 0, 0]} />
                <Bar yAxisId="right" dataKey="risk" name="Risk Score (%)" fill="#ef4444" radius={[6, 6, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* State-by-State Hazard Index */}
        <div className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm flex flex-col">
          <div className="flex justify-between items-center mb-3">
            <div>
              <h3 className="font-bold text-slate-800 text-base">{t('ana.state_ranking', 'State Landslide Hazard Ranking')}</h3>
              <p className="text-xs text-slate-400">{t('ana.state_ranking_sub', 'Composite vulnerability across key hill states')}</p>
            </div>
            <span className="text-[11px] bg-slate-100 text-slate-600 font-bold px-2 py-1 rounded-md">
              {t('ana.gsi_baseline', 'GSI National Baseline')}
            </span>
          </div>
          <div className="w-full h-72">
            <ResponsiveContainer width="100%" height={270}>
              <BarChart data={stateHazardData} layout="vertical" margin={{ top: 5, right: 20, left: 10, bottom: 0 }}>
                <CartesianGrid strokeDasharray="3 3" horizontal={false} stroke="#f1f5f9" />
                <XAxis type="number" domain={[0, 100]} axisLine={false} tickLine={false} tick={{fontSize: 11}} />
                <YAxis type="category" dataKey="state" width={75} axisLine={false} tickLine={false} tick={{fontSize: 11, fill: '#334155'}} />
                <Tooltip 
                  contentStyle={{ backgroundColor: '#1e293b', border: 'none', borderRadius: '12px', color: '#fff', fontSize: '12px' }}
                />
                <Bar dataKey="score" name="Hazard Index (%)" fill="#f97316" radius={[0, 6, 6, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </div>

      </div>

      {/* Row 2: Monsoon Seasonal Dynamics & High-Risk Corridors */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        
        {/* Seasonal Dynamics Area Chart (2 Cols) */}
        <div className="lg:col-span-2 bg-white p-5 rounded-2xl border border-slate-200 shadow-sm flex flex-col">
          <div className="flex justify-between items-center mb-3">
            <div>
              <h3 className="font-bold text-slate-800 text-base flex items-center gap-2">
                <TrendingUp className="w-5 h-5 text-ner-blue" />
                {t('ana.monsoon_dynamics', 'Monsoon Seasonal Incidence Curves (India)')}
              </h3>
              <p className="text-xs text-slate-400">
                {t('ana.monsoon_sub', 'Historical seasonal frequency across Indian corridors')}
              </p>
            </div>
          </div>
          <div className="w-full h-72">
            <ResponsiveContainer width="100%" height={270}>
              <AreaChart data={seasonalDynamics} margin={{ top: 10, right: 10, left: -10, bottom: 0 }}>
                <CartesianGrid strokeDasharray="3 3" vertical={false} stroke="#f1f5f9" />
                <XAxis dataKey="month" axisLine={false} tickLine={false} tick={{fontSize: 11}} />
                <YAxis axisLine={false} tickLine={false} tick={{fontSize: 11}} />
                <Tooltip 
                  contentStyle={{ backgroundColor: '#1e293b', border: 'none', borderRadius: '12px', color: '#fff', fontSize: '12px' }}
                />
                <Legend wrapperStyle={{ fontSize: '12px', paddingTop: '6px' }} />
                <Area type="monotone" dataKey="Western Ghats" stroke="#3b82f6" fill="#bfdbfe" fillOpacity={0.6} />
                <Area type="monotone" dataKey="Western Himalayas" stroke="#ef4444" fill="#fecaca" fillOpacity={0.5} />
                <Area type="monotone" dataKey="North-East" stroke="#f59e0b" fill="#fef3c7" fillOpacity={0.5} />
              </AreaChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Highest Risk Mountain Stations List */}
        <div className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm flex flex-col">
          <div className="flex justify-between items-center mb-3">
            <h3 className="font-bold text-slate-800 text-base flex items-center gap-1.5">
              <AlertTriangle className="w-4 h-4 text-red-500" />
              {t('ana.top_hotspots', 'Critical Hill Hotspots')}
            </h3>
            <span className="text-xs text-slate-400">Score &gt;80%</span>
          </div>

          <div className="space-y-2.5 flex-1">
            {topCriticalHotspots.map((loc, idx) => (
              <div key={loc.id} className="p-2.5 rounded-xl border border-slate-100 bg-slate-50 flex items-center justify-between text-xs">
                <div className="flex items-center gap-2.5">
                  <span className="w-5 h-5 rounded-full bg-red-100 text-red-700 font-bold flex items-center justify-center text-[10px]">
                    {idx + 1}
                  </span>
                  <div>
                    <h4 className="font-bold text-slate-800">{loc.name.split(',')[0]}</h4>
                    <span className="text-[10px] text-slate-400">{loc.state} &bull; {loc.slope}° slope</span>
                  </div>
                </div>
                <div className="text-right">
                  <span className="font-black text-sm text-red-600">{loc.riskScore}%</span>
                  <span className="block text-[10px] font-bold text-red-500 uppercase">{loc.riskLevel}</span>
                </div>
              </div>
            ))}
          </div>

          <div className="mt-4 pt-3 border-t border-slate-100 text-[11px] text-slate-500 flex items-center justify-between">
            <span>{t('map.intercept_hwy', 'Critical Highway Intercepts:')}</span>
            <span className="font-bold text-slate-700">NH-44, NH-07, NH-10, NH-66</span>
          </div>
        </div>

      </div>

    </div>
  );
}
