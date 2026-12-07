import React, { useState } from 'react';
import { useStore } from '../store/useStore';
import { useTranslation } from '../i18n/useTranslation';
import { Bell, Map, CheckCircle2, ShieldAlert, Volume2, VolumeX, Sparkles, Radio } from 'lucide-react';
import { riskLocations } from '../data/mockData';
import { useNavigate } from 'react-router-dom';
import clsx from 'clsx';
import { playIndicVoiceAlert, stopIndicVoiceAlert } from '../services/sarvamService';

export function Alerts() {
  const { alerts, markAlertReviewed } = useStore();
  const { t, language, currentLanguageInfo } = useTranslation();
  const [levelFilter, setLevelFilter] = useState('All');
  const [regionFilter, setRegionFilter] = useState('All India');
  const [playingAlertId, setPlayingAlertId] = useState<string | null>(null);
  const navigate = useNavigate();

  const handleToggleVoice = async (alertId: string, alertText: string) => {
    if (playingAlertId === alertId) {
      stopIndicVoiceAlert();
      setPlayingAlertId(null);
      return;
    }

    stopIndicVoiceAlert();
    setPlayingAlertId(alertId);

    await playIndicVoiceAlert(alertText, language, () => {
      setPlayingAlertId(null);
    });
  };

  const filteredAlerts = alerts.filter(a => {
    const matchLevel = levelFilter === 'All' || a.level === levelFilter;
    const matchRegion = regionFilter === 'All India' || a.region === regionFilter;
    return matchLevel && matchRegion;
  });

  return (
    <div className="max-w-5xl mx-auto flex flex-col gap-5 pb-8 select-none">
      
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4">
        <div>
          <div className="flex items-center gap-2 mb-1">
            <span className="bg-red-50 text-red-600 px-2.5 py-0.5 rounded-full text-xs font-bold uppercase tracking-wider">
              {t('alt.badge', 'National Early Warning Broadcast')}
            </span>
          </div>
          <h1 className="text-2xl font-bold text-slate-900 flex items-center gap-2">
            <Bell className="text-ner-blue w-6 h-6" />
            {t('alt.title', 'Pan-India Landslide Alerts & Warnings')}
          </h1>
          <p className="text-slate-500 text-sm mt-0.5">
            {t('alt.desc', 'Real-time threshold breaches across Himalayan, Western Ghats, and North-Eastern corridors.')}
          </p>
        </div>

        {/* Region & Level Filters */}
        <div className="flex flex-wrap items-center gap-2">
          
          {/* Region selector */}
          <select
            value={regionFilter}
            onChange={(e) => setRegionFilter(e.target.value)}
            className="px-3 py-1.5 bg-white border border-slate-200 rounded-xl text-xs font-semibold text-slate-700 outline-none shadow-sm cursor-pointer"
          >
            <option value="All India">🇮🇳 {t('region.all_india', 'All India')}</option>
            <option value="Western Himalayas">🏔️ {t('region.himalayas', 'Western Himalayas')}</option>
            <option value="Western Ghats">🌊 {t('region.ghats', 'Western Ghats')}</option>
            <option value="North-East">🌲 {t('region.northeast', 'North-East')}</option>
          </select>

          {/* Level selector */}
          <div className="flex bg-white rounded-xl border border-slate-200 p-1 shadow-sm text-xs">
            {['All', 'Critical', 'High'].map(level => (
              <button
                key={level}
                onClick={() => setLevelFilter(level)}
                className={clsx(
                  "px-3 py-1 rounded-lg font-semibold transition-colors cursor-pointer",
                  levelFilter === level
                    ? level === 'Critical' ? "bg-red-600 text-white" :
                      level === 'High' ? "bg-orange-600 text-white" : "bg-ner-navy text-white"
                    : "text-slate-600 hover:bg-slate-100"
                )}
              >
                {level === 'All' ? t('risk.all', 'All') :
                 level === 'Critical' ? t('risk.critical', 'Critical') :
                 t('risk.high', 'High')}
              </button>
            ))}
          </div>

        </div>
      </div>

      {/* Indic Audio Grid Banner */}
      <div className="bg-gradient-to-r from-slate-900 via-indigo-950 to-blue-950 rounded-2xl p-4 text-white shadow-md border border-indigo-800/40 flex flex-col sm:flex-row items-start sm:items-center justify-between gap-3">
        <div className="flex items-center gap-3">
          <div className="p-2.5 bg-blue-500/20 border border-blue-400/30 rounded-xl text-blue-300 shrink-0">
            <Radio className="w-5 h-5 text-blue-400 animate-pulse" />
          </div>
          <div>
            <div className="flex items-center gap-2">
              <span className="text-xs font-bold text-blue-300 uppercase tracking-wider flex items-center gap-1.5">
                <Sparkles className="w-3.5 h-3.5 text-amber-400" />
                {t('alt.voice_grid_title', 'Indic Voice Advisory Grid')}
              </span>
              <span className="text-[10px] bg-indigo-500/30 border border-indigo-400/30 text-indigo-200 px-2 py-0.5 rounded-full font-mono">
                Sarvam Bulbul:v3
              </span>
            </div>
            <p className="text-xs text-slate-300 mt-0.5">
              {t('alt.voice_grid_desc', 'Natural speech advisories ready in')} <strong>{currentLanguageInfo.nativeName} ({currentLanguageInfo.name})</strong> {t('alt.voice_grid_desc_tail', 'for first-responders and disaster control rooms across 11 Indian languages.')}
            </p>
          </div>
        </div>

        <div className="shrink-0 flex items-center gap-2 self-end sm:self-center">
          <button
            onClick={() => {
              if (filteredAlerts.length > 0) {
                const first = filteredAlerts[0];
                const loc = riskLocations.find(l => l.id === first.locationId);
                const speechText = `High priority broadcast: ${first.level} landslide warning in ${loc?.name || first.region}. ${first.reason}. ${first.recommendedAction}`;
                handleToggleVoice(first.id, speechText);
              }
            }}
            className="px-3.5 py-1.5 bg-blue-600 hover:bg-blue-500 text-white rounded-xl text-xs font-bold transition-all shadow-sm flex items-center gap-1.5 cursor-pointer"
          >
            <Volume2 className="w-3.5 h-3.5" />
            <span>{t('alt.broadcast_priority', 'Broadcast Priority Alert')}</span>
          </button>
        </div>
      </div>

      {/* Alert Cards List */}
      <div className="space-y-3.5">
        {filteredAlerts.length === 0 ? (
          <div className="bg-white border border-slate-200 rounded-2xl p-12 text-center text-slate-500">
            <ShieldAlert className="w-12 h-12 text-slate-300 mx-auto mb-3" />
            <h4 className="font-bold text-slate-800 text-base mb-1">{t('alt.no_alerts', 'No Active Alerts')}</h4>
            <p className="text-xs text-slate-400">{t('alt.safe_telemetry', 'All sensor telemetry within safety thresholds for the selected filter.')}</p>
          </div>
        ) : (
          filteredAlerts.map(alert => {
            const loc = riskLocations.find(l => l.id === alert.locationId);
            const isCritical = alert.level === 'Critical';
            
            return (
              <div 
                key={alert.id} 
                className={clsx(
                  "bg-white rounded-2xl shadow-sm border p-5 transition-all",
                  alert.isReviewed 
                    ? "opacity-80 border-slate-200 bg-slate-50/50" 
                    : isCritical 
                    ? "border-red-300 ring-2 ring-red-100" 
                    : "border-orange-200"
                )}
              >
                <div className="flex flex-col sm:flex-row justify-between gap-4">
                  <div className="flex-1">
                    
                    {/* Tags */}
                    <div className="flex flex-wrap items-center gap-2 mb-2">
                      <span className={clsx(
                        "px-2.5 py-0.5 rounded-full text-[10px] font-black uppercase tracking-wider",
                        isCritical ? "bg-red-100 text-red-700" :
                        alert.level === 'High' ? "bg-orange-100 text-orange-700" :
                        "bg-blue-100 text-blue-700"
                      )}>
                        {t('risk.' + alert.level.toLowerCase(), alert.level)} {t('alt.alert_tag', 'ALERT')}
                      </span>

                      <span className="bg-slate-100 text-slate-700 px-2 py-0.5 rounded-full text-[10px] font-bold">
                        {alert.region}
                      </span>

                      <span className="text-xs text-slate-400 font-medium">
                        {alert.time}
                      </span>

                      {alert.isReviewed && (
                        <span className="flex items-center gap-1 text-[11px] text-emerald-700 bg-emerald-50 px-2 py-0.5 rounded-full font-bold border border-emerald-200">
                          <CheckCircle2 className="w-3.5 h-3.5" /> {t('alt.reviewed', 'Reviewed by NDRF')}
                        </span>
                      )}
                    </div>
                    
                    {/* Location & Details */}
                    <h3 className="text-base font-bold text-slate-900 mb-1">
                      {loc?.name || t('alt.vulnerable_sector', 'Vulnerable Hill Sector')} {loc ? `(${loc.state})` : ''}
                    </h3>

                    {loc?.criticalCorridor && (
                      <p className="text-xs text-slate-500 mb-2">
                        {t('alt.intercept_highway', 'Intercept Highway')}: <span className="font-semibold text-slate-700">{loc.criticalCorridor}</span>
                      </p>
                    )}
                    
                    <div className="space-y-2 mt-2">
                      <div className="bg-slate-50 border border-slate-200/80 p-2.5 rounded-xl text-xs">
                        <span className="font-bold text-slate-700 block mb-0.5">{t('alt.hazard_trigger', 'Hazard Trigger Analysis')}:</span>
                        <p className="text-slate-600 leading-relaxed">
                          {alert.reason}
                        </p>
                      </div>

                      <div className={clsx(
                        "p-2.5 rounded-xl text-xs flex items-start gap-2",
                        isCritical ? "bg-red-50 text-red-900 border border-red-200" : "bg-orange-50 text-orange-900 border border-orange-200"
                      )}>
                        <ShieldAlert className="w-4 h-4 mt-0.5 shrink-0" />
                        <div>
                          <span className="font-bold block mb-0.5">{t('alt.protocol', 'Recommended Mitigation Protocol')}:</span>
                          <p>{alert.recommendedAction}</p>
                        </div>
                      </div>
                    </div>

                  </div>
                  
                  {/* Action buttons */}
                  <div className="flex sm:flex-col gap-2 pt-2 sm:pt-0 sm:min-w-44 justify-center">
                    {/* Voice Broadcast Button (Sarvam AI Bulbul) */}
                    <button 
                      onClick={() => {
                        const speechText = `${alert.level} landslide warning in ${loc?.name || alert.region}. ${alert.reason}. Action required: ${alert.recommendedAction}`;
                        handleToggleVoice(alert.id, speechText);
                      }}
                      className={clsx(
                        "flex-1 py-2 px-3 rounded-xl text-xs font-semibold transition-all flex items-center justify-center gap-1.5 shadow-xs cursor-pointer border",
                        playingAlertId === alert.id
                          ? "bg-amber-500 text-white border-amber-600 animate-pulse ring-2 ring-amber-200"
                          : "bg-white border-slate-200 text-slate-700 hover:bg-slate-50 hover:border-slate-300"
                      )}
                      title={`Spoken advisory in ${currentLanguageInfo.nativeName} (${currentLanguageInfo.name}) via Sarvam Indic Voice`}
                    >
                      {playingAlertId === alert.id ? (
                        <>
                          <VolumeX className="w-3.5 h-3.5" />
                          <span>{t('alt.voice_stop', 'Stop Voice')}</span>
                        </>
                      ) : (
                        <>
                          <Volume2 className="w-3.5 h-3.5 text-blue-600" />
                          <span className="truncate">{t('alt.voice_listen', 'Voice')} ({currentLanguageInfo.nativeName})</span>
                        </>
                      )}
                    </button>

                    <button 
                      onClick={() => navigate('/risk-map')}
                      className="flex-1 bg-white border border-slate-300 hover:bg-slate-50 text-slate-700 py-2 px-3 rounded-xl text-xs font-semibold transition-colors flex items-center justify-center gap-1.5 shadow-sm cursor-pointer"
                    >
                      <Map className="w-3.5 h-3.5 text-ner-blue" />
                      {t('alt.view_gis', 'View on GIS Map')}
                    </button>
                    {!alert.isReviewed && (
                      <button 
                        onClick={() => markAlertReviewed(alert.id)}
                        className="flex-1 bg-ner-navy hover:bg-slate-800 text-white py-2 px-3 rounded-xl text-xs font-semibold transition-colors flex items-center justify-center gap-1.5 shadow-sm cursor-pointer"
                      >
                        <CheckCircle2 className="w-3.5 h-3.5 text-emerald-400" />
                        {t('alt.mark_reviewed', 'Mark Reviewed')}
                      </button>
                    )}
                  </div>

                </div>
              </div>
            );
          })
        )}
      </div>

    </div>
  );
}
