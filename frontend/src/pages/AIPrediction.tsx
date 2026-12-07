import React, { useState } from 'react';
import { 
  BrainCircuit, Activity, Calculator, CloudLightning, 
  MapPin, ShieldAlert, Sparkles, CheckCircle2,
  BookmarkPlus, Download, Trash2, Printer, X
} from 'lucide-react';
import clsx from 'clsx';
import { 
  fetchWeatherByCity, 
  fetchWeatherByCoords, 
  calculateLandslideRisk, 
  type LiveWeatherData,
  type LandslidePredictionResult 
} from '../services/weatherService';
import { useStore, type SavedPrediction } from '../store/useStore';
import { useTranslation } from '../i18n/useTranslation';

// Top Pan-India high-risk hill stations with typical geomorphic baselines
const PAN_INDIA_PRESETS = [
  { name: 'Wayanad, Kerala', lat: 11.5543, lng: 76.1340, slope: 41, elevation: 780, history: 18, region: 'Western Ghats' },
  { name: 'Joshimath, Uttarakhand', lat: 30.5526, lng: 79.5630, slope: 38, elevation: 1890, history: 22, region: 'Western Himalayas' },
  { name: 'Shimla, Himachal Pradesh', lat: 31.1048, lng: 77.1734, slope: 35, elevation: 2276, history: 14, region: 'Western Himalayas' },
  { name: 'Ramban (NH-44), J&K', lat: 33.2427, lng: 75.1951, slope: 42, elevation: 1156, history: 28, region: 'Western Himalayas' },
  { name: 'Munnar (Idukki), Kerala', lat: 10.0889, lng: 77.0595, slope: 36, elevation: 1532, history: 15, region: 'Western Ghats' },
  { name: 'Gangtok, Sikkim', lat: 27.3314, lng: 88.6138, slope: 44, elevation: 1650, history: 19, region: 'North-East' },
  { name: 'Darjeeling, West Bengal', lat: 27.0410, lng: 88.2663, slope: 38, elevation: 2042, history: 12, region: 'North-East' },
  { name: 'Raigad (Irshalwadi), Maharashtra', lat: 18.9167, lng: 73.2333, slope: 43, elevation: 620, history: 16, region: 'Western Ghats' },
  { name: 'Aizawl, Mizoram', lat: 23.7307, lng: 92.7173, slope: 42, elevation: 1132, history: 17, region: 'North-East' },
  { name: 'Nilgiris (Ooty), Tamil Nadu', lat: 11.4102, lng: 76.6950, slope: 34, elevation: 2240, history: 11, region: 'Western Ghats' },
];

export function AIPrediction() {
  const { t } = useTranslation();
  const { toggleReportModal, savedPredictions, savePrediction, deletePrediction } = useStore();

  const [formData, setFormData] = useState({
    location: 'Wayanad, Kerala',
    rainfall: 165,
    soilMoisture: 84,
    slope: 41,
    elevation: 780,
    history: 18,
    forecast: 45
  });

  const [liveWeather, setLiveWeather] = useState<LiveWeatherData | null>(null);
  const [prediction, setPrediction] = useState<LandslidePredictionResult | null>(null);
  const [isPredicting, setIsPredicting] = useState(false);
  const [isFetchingWeather, setIsFetchingWeather] = useState(false);
  const [weatherNotice, setWeatherNotice] = useState<string | null>(null);
  const [isSaved, setIsSaved] = useState(false);
  const [printModalOpen, setPrintModalOpen] = useState(false);
  const [assessmentDate, setAssessmentDate] = useState<string>('');

  const handleSelectPreset = (preset: typeof PAN_INDIA_PRESETS[0]) => {
    setFormData(prev => ({
      ...prev,
      location: preset.name,
      slope: preset.slope,
      elevation: preset.elevation,
      history: preset.history
    }));
    triggerLiveWeather(preset.name, preset.lat, preset.lng);
  };

  const triggerLiveWeather = async (cityName: string, lat?: number, lng?: number) => {
    setIsFetchingWeather(true);
    setWeatherNotice(null);
    try {
      let data: LiveWeatherData | null = null;
      if (lat !== undefined && lng !== undefined) {
        data = await fetchWeatherByCoords(lat, lng);
      } else {
        data = await fetchWeatherByCity(cityName);
      }

      if (data) {
        setLiveWeather(data);
        const liveRain = data.rain1h > 0 ? data.rain1h * 16 : (data.humidity > 80 ? Math.min(110, Math.floor(data.humidity * 1.15)) : 25);
        const liveMoisture = Math.min(98, Math.max(35, data.humidity + (data.rain1h > 0 ? 15 : 0)));
        const liveForecast = data.rain1h > 2 ? 60 : data.clouds > 70 ? 35 : 15;

        setFormData(prev => ({
          ...prev,
          rainfall: liveRain,
          soilMoisture: liveMoisture,
          forecast: liveForecast,
        }));

        setWeatherNotice(`Live OpenWeatherMap telemetry connected for ${data.name || cityName}: ${data.temp}°C, ${data.humidity}% humidity, ${data.description}.`);
      } else {
        setWeatherNotice('Could not reach OpenWeatherMap API for this location. Using standard station parameters.');
      }
    } catch (err) {
      console.error(err);
      setWeatherNotice('Network error connecting to meteorological satellites.');
    } finally {
      setIsFetchingWeather(false);
    }
  };

  const handlePredict = (e: React.FormEvent) => {
    e.preventDefault();
    setIsPredicting(true);
    setIsSaved(false);

    setTimeout(() => {
      const result = calculateLandslideRisk(
        formData.rainfall,
        formData.soilMoisture,
        formData.slope,
        formData.elevation,
        formData.forecast,
        formData.history
      );
      setPrediction(result);
      setAssessmentDate(new Date().toLocaleString([], { day: '2-digit', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit' }));
      setIsPredicting(false);
    }, 800);
  };

  const handleSaveAssessment = () => {
    if (!prediction) return;
    savePrediction({
      location: formData.location,
      rainfall: formData.rainfall,
      soilMoisture: formData.soilMoisture,
      slope: formData.slope,
      elevation: formData.elevation,
      score: prediction.score,
      level: prediction.level,
      advisory: prediction.advisory
    });
    setIsSaved(true);
  };

  const handleLoadSaved = (p: SavedPrediction) => {
    setFormData({
      location: p.location,
      rainfall: p.rainfall,
      soilMoisture: p.soilMoisture,
      slope: p.slope,
      elevation: p.elevation,
      history: 15,
      forecast: 30
    });
    const result = calculateLandslideRisk(p.rainfall, p.soilMoisture, p.slope, p.elevation, 30, 15);
    setPrediction(result);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  return (
    <div className="max-w-6xl mx-auto min-h-full flex flex-col pb-8 select-none">
      
      {/* Header Banner */}
      <div className="mb-5">
        <div className="flex items-center gap-2 mb-1">
          <span className="bg-ner-blue/10 text-ner-blue px-2.5 py-0.5 rounded-full text-xs font-bold uppercase tracking-wider">
            {t('pred.badge', 'Neural Risk Inference Engine')}
          </span>
          <span className="text-xs text-slate-400 font-medium">
            Trained on Geological Survey of India (GSI) & IMD Threshold Curves
          </span>
        </div>
        <h1 className="text-2xl font-bold text-slate-900 flex items-center gap-2">
          <BrainCircuit className="text-ner-blue w-7 h-7" />
          {t('pred.title', 'Pan-India AI Landslide Risk Prediction')}
        </h1>
        <p className="text-slate-500 text-sm mt-0.5">
          {t('pred.desc', 'Ingest real-time OpenWeatherMap atmospheric parameters, slope angle, altitude, and historical events to compute slope failure susceptibility anywhere in India.')}
        </p>
      </div>

      {/* Quick Select Presets Bar */}
      <div className="bg-white rounded-2xl p-4 shadow-xs border border-slate-200 mb-6">
        <div className="text-xs font-bold text-slate-500 uppercase tracking-wider mb-2.5 flex items-center gap-1.5">
          <Sparkles className="w-3.5 h-3.5 text-amber-500" />
          {t('pred.select_preset', 'Quick-Select High Hazard Hotspots Across India:')}
        </div>
        <div className="flex flex-wrap gap-2">
          {PAN_INDIA_PRESETS.map((preset) => (
            <button
              key={preset.name}
              type="button"
              onClick={() => handleSelectPreset(preset)}
              className={clsx(
                "px-3 py-1.5 rounded-xl text-xs font-medium transition-all border cursor-pointer",
                formData.location === preset.name
                  ? "bg-slate-900 text-white border-slate-900 shadow-sm font-bold"
                  : "bg-slate-50 text-slate-700 border-slate-200 hover:bg-slate-100"
              )}
            >
              <span>{preset.name.split(',')[0]}</span>
              <span className="text-[10px] text-slate-400 ml-1">({preset.region.split(' ')[0]})</span>
            </button>
          ))}
        </div>
      </div>

      {/* Main Grid: Form Left, Inference Results Right */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6 items-start mb-8">
        
        {/* Left Pane: Input Parameters */}
        <div className="bg-white rounded-2xl shadow-sm border border-slate-200 p-6">
          <div className="flex items-center justify-between mb-4 pb-3 border-b border-slate-100">
            <h2 className="text-base font-bold text-slate-900">
              {t('pred.geomorphic_inputs', 'Environmental & Geotechnical Inputs')}
            </h2>
            <span className="text-xs text-slate-400 font-medium">Step 1 of 2</span>
          </div>

          <form onSubmit={handlePredict} className="space-y-4 text-xs">
            
            {/* Location & Live Fetch Button */}
            <div>
              <label className="block font-bold text-slate-700 mb-1">
                {t('pred.target_sector', 'Indian District / Hill Station Name')}
              </label>
              <div className="flex gap-2">
                <div className="relative flex-1">
                  <MapPin className="absolute left-3 top-2.5 w-4 h-4 text-slate-400" />
                  <input
                    type="text"
                    required
                    value={formData.location}
                    onChange={(e) => setFormData({ ...formData, location: e.target.value })}
                    className="w-full pl-9 pr-3 py-2 border border-slate-300 rounded-xl focus:ring-2 focus:ring-ner-blue outline-none font-medium text-slate-800"
                    placeholder="e.g. Wayanad, Joshimath, Munnar..."
                  />
                </div>
                <button
                  type="button"
                  onClick={() => triggerLiveWeather(formData.location)}
                  disabled={isFetchingWeather}
                  className="bg-blue-600 hover:bg-blue-700 text-white px-3.5 py-2 rounded-xl text-xs font-semibold shadow-xs transition-colors flex items-center gap-1.5 disabled:opacity-50 cursor-pointer shrink-0"
                >
                  <CloudLightning className="w-3.5 h-3.5" />
                  <span>{isFetchingWeather ? "Fetching..." : t('pred.fetch_owm', 'Fetch Live OWM Weather')}</span>
                </button>
              </div>

              {weatherNotice && (
                <div className="mt-2 text-[11px] p-2 bg-blue-50 text-blue-800 rounded-lg border border-blue-200 flex items-start gap-1.5">
                  <CheckCircle2 className="w-3.5 h-3.5 text-blue-600 shrink-0 mt-0.5" />
                  <span>{weatherNotice}</span>
                </div>
              )}
            </div>

            {/* Weather Inputs */}
            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="block font-bold text-slate-700 mb-1">
                  {t('pred.rain_label', 'Observed 24h Rain (mm)')}
                </label>
                <input
                  type="number"
                  min="0"
                  max="1000"
                  value={formData.rainfall}
                  onChange={(e) => setFormData({ ...formData, rainfall: Number(e.target.value) })}
                  className="w-full px-3 py-2 border border-slate-300 rounded-xl focus:ring-2 focus:ring-ner-blue outline-none font-medium text-slate-800"
                />
              </div>

              <div>
                <label className="block font-bold text-slate-700 mb-1">
                  {t('pred.forecast_label', 'Forecast Rain (next 24h mm)')}
                </label>
                <input
                  type="number"
                  min="0"
                  max="500"
                  value={formData.forecast}
                  onChange={(e) => setFormData({ ...formData, forecast: Number(e.target.value) })}
                  className="w-full px-3 py-2 border border-slate-300 rounded-xl focus:ring-2 focus:ring-ner-blue outline-none font-medium text-slate-800"
                />
              </div>
            </div>

            {/* Geotechnical Inputs */}
            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="block font-bold text-slate-700 mb-1">
                  {t('pred.soil_moisture_label', 'Soil Saturation (%)')}
                </label>
                <input
                  type="number"
                  min="0"
                  max="100"
                  value={formData.soilMoisture}
                  onChange={(e) => setFormData({ ...formData, soilMoisture: Number(e.target.value) })}
                  className="w-full px-3 py-2 border border-slate-300 rounded-xl focus:ring-2 focus:ring-ner-blue outline-none font-medium text-slate-800"
                />
              </div>

              <div>
                <label className="block font-bold text-slate-700 mb-1">
                  {t('pred.slope_label', 'Slope Gradient (degrees)')}
                </label>
                <input
                  type="number"
                  min="0"
                  max="80"
                  value={formData.slope}
                  onChange={(e) => setFormData({ ...formData, slope: Number(e.target.value) })}
                  className="w-full px-3 py-2 border border-slate-300 rounded-xl focus:ring-2 focus:ring-ner-blue outline-none font-medium text-slate-800"
                />
              </div>
            </div>

            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="block font-bold text-slate-700 mb-1">
                  {t('pred.elevation_label', 'Elevation (m MSL)')}
                </label>
                <input
                  type="number"
                  min="0"
                  max="7000"
                  value={formData.elevation}
                  onChange={(e) => setFormData({ ...formData, elevation: Number(e.target.value) })}
                  className="w-full px-3 py-2 border border-slate-300 rounded-xl focus:ring-2 focus:ring-ner-blue outline-none font-medium text-slate-800"
                />
              </div>

              <div>
                <label className="block font-bold text-slate-700 mb-1">
                  {t('pred.history_label', 'Historical Slide Events')}
                </label>
                <input
                  type="number"
                  min="0"
                  max="100"
                  value={formData.history}
                  onChange={(e) => setFormData({ ...formData, history: Number(e.target.value) })}
                  className="w-full px-3 py-2 border border-slate-300 rounded-xl focus:ring-2 focus:ring-ner-blue outline-none font-medium text-slate-800"
                />
              </div>
            </div>

            {/* Submit Button */}
            <button
              type="submit"
              disabled={isPredicting || !formData.location}
              className="w-full mt-4 bg-ner-navy hover:bg-slate-800 text-white font-bold py-3 rounded-xl shadow-lg transition-all flex justify-center items-center gap-2 disabled:opacity-70 cursor-pointer"
            >
              {isPredicting ? (
                <>
                  <div className="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin"></div>
                  <span>Running Geotechnical ML Model...</span>
                </>
              ) : (
                <>
                  <Calculator className="w-4 h-4" />
                  <span>{t('pred.execute', 'Execute Landslide Vulnerability Analysis')}</span>
                </>
              )}
            </button>

          </form>
        </div>

        {/* Right Pane: AI Inference Results */}
        <div className="bg-slate-50 rounded-2xl border border-slate-200 p-6 flex flex-col justify-center items-center relative overflow-hidden min-h-[480px]">
          
          {!prediction && !isPredicting && (
            <div className="text-center max-w-sm">
              <div className="bg-white p-4 rounded-2xl inline-block mb-3 shadow-sm border border-slate-200">
                <Activity className="w-10 h-10 text-ner-blue" />
              </div>
              <h3 className="text-base font-bold text-slate-800 mb-1">Inference Engine Ready</h3>
              <p className="text-slate-500 text-xs leading-relaxed">
                Choose any Indian hill station preset above, or enter coordinates/district name to ingest real-time weather from OpenWeatherMap and trigger model prediction.
              </p>
            </div>
          )}

          {isPredicting && (
            <div className="text-center z-10">
              <div className="relative w-20 h-20 mx-auto mb-4">
                <div className="absolute inset-0 border-4 border-slate-200 rounded-full"></div>
                <div className="absolute inset-0 border-4 border-ner-blue rounded-full border-t-transparent animate-spin"></div>
                <BrainCircuit className="absolute inset-0 m-auto w-8 h-8 text-ner-blue animate-pulse" />
              </div>
              <h3 className="text-base font-bold text-slate-900">Computing Factor Susceptibility...</h3>
              <p className="text-xs text-slate-500 mt-1">Cross-referencing soil pore pressure & rainfall thresholds</p>
            </div>
          )}

          {prediction && !isPredicting && (
            <div className="w-full max-w-lg bg-white rounded-2xl shadow-xl border border-slate-200 overflow-hidden animate-in fade-in zoom-in-95 duration-200">
              
              {/* Score Header */}
              <div className={clsx(
                "p-5 text-center text-white",
                prediction.level === 'Critical' ? 'bg-red-600' :
                prediction.level === 'High' ? 'bg-orange-500' :
                prediction.level === 'Moderate' ? 'bg-yellow-500' :
                'bg-green-600'
              )}>
                <p className="text-white/80 font-bold uppercase tracking-wider text-xs mb-1">
                  Predicted Landslide Probability &bull; {formData.location}
                </p>
                <h2 className="text-4xl font-black mb-1">{prediction.score}%</h2>
                <div className="inline-block px-4 py-1 bg-black/20 rounded-full font-bold text-sm backdrop-blur-sm">
                  {prediction.level} RISK LEVEL
                </div>
              </div>
              
              {/* Factor Breakdown */}
              <div className="p-5">
                <h3 className="text-xs font-bold text-slate-400 uppercase tracking-wider mb-3">
                  Contributing Geotechnical Factors
                </h3>

                <div className="space-y-3 mb-5">
                  {prediction.factors.map((factor, i) => (
                    <div key={i} className="text-xs">
                      <div className="flex justify-between font-semibold mb-1">
                        <span className="text-slate-800">{factor.name}</span>
                        <span className={clsx(
                          factor.impact === 'Critical Impact' ? 'text-red-600 font-bold' :
                          factor.impact === 'High Impact' ? 'text-orange-600 font-bold' :
                          'text-slate-600'
                        )}>
                          {factor.impact}
                        </span>
                      </div>
                      <div className="w-full bg-slate-100 rounded-full h-2 overflow-hidden mb-1">
                        <div 
                          className={clsx(
                            "h-full rounded-full transition-all duration-700",
                            factor.contribution > 80 ? "bg-red-600" :
                            factor.contribution > 50 ? "bg-orange-500" :
                            "bg-ner-blue"
                          )} 
                          style={{ width: `${Math.min(factor.contribution, 100)}%` }}
                        ></div>
                      </div>
                      <span className="text-[11px] text-slate-400">{factor.details}</span>
                    </div>
                  ))}
                </div>

                {/* Advisory Box */}
                <div className="bg-slate-50 border border-slate-200 rounded-xl p-3.5 mb-4">
                  <div className="text-xs font-bold text-slate-800 flex items-center gap-1.5 mb-1">
                    <ShieldAlert className="w-4 h-4 text-ner-blue" />
                    {t('pred.safety_protocol', 'NDMA Emergency Advisory:')}
                  </div>
                  <p className="text-xs text-slate-600 leading-relaxed">
                    {prediction.advisory}
                  </p>
                </div>

                {/* Action buttons */}
                <div className="flex flex-wrap gap-2">
                  <button
                    onClick={handleSaveAssessment}
                    disabled={isSaved}
                    className={clsx(
                      "flex-1 py-2 rounded-xl text-xs font-semibold transition-colors flex items-center justify-center gap-1.5 cursor-pointer border",
                      isSaved 
                        ? "bg-emerald-50 text-emerald-700 border-emerald-300" 
                        : "bg-blue-50 text-blue-700 border-blue-200 hover:bg-blue-100"
                    )}
                  >
                    <BookmarkPlus className="w-3.5 h-3.5" />
                    <span>{isSaved ? "Saved to History ✓" : t('pred.save_history', 'Save Assessment to History')}</span>
                  </button>

                  <button
                    onClick={() => setPrintModalOpen(true)}
                    className="px-3 py-2 bg-slate-100 hover:bg-slate-200 text-slate-700 rounded-xl text-xs font-semibold transition-colors flex items-center gap-1.5 cursor-pointer border border-slate-200"
                  >
                    <Download className="w-3.5 h-3.5" />
                    <span>{t('pred.export_brief', 'Export Hazard Assessment')}</span>
                  </button>

                  <button
                    onClick={() => toggleReportModal(true)}
                    className="w-full bg-ner-navy hover:bg-slate-800 text-white py-2.5 rounded-xl text-xs font-semibold transition-colors flex items-center justify-center gap-1.5 cursor-pointer"
                  >
                    <ShieldAlert className="w-3.5 h-3.5 text-red-400" />
                    <span>{t('report.incident', 'File Rapid Incident Report')}</span>
                  </button>
                </div>

              </div>
            </div>
          )}

        </div>

      </div>

      {/* Saved Hazard Assessments History Table */}
      <div className="bg-white rounded-2xl shadow-sm border border-slate-200 overflow-hidden">
        <div className="p-4 border-b border-slate-200 flex items-center justify-between bg-slate-50">
          <div className="flex items-center gap-2">
            <BookmarkPlus className="w-4 h-4 text-ner-blue" />
            <h3 className="text-sm font-bold text-slate-900">
              {t('pred.history_title', 'Saved Hazard Assessments History')}
            </h3>
          </div>
          <span className="text-xs text-slate-400 font-medium">
            {savedPredictions.length} Records In Local Database
          </span>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full text-left border-collapse text-xs">
            <thead>
              <tr className="bg-white border-b border-slate-200 text-[11px] uppercase tracking-wider text-slate-400 font-bold">
                <th className="p-3.5">{t('rep.col_id', 'ID & Timestamp')}</th>
                <th className="p-3.5">{t('rep.col_loc', 'Location')}</th>
                <th className="p-3.5">{t('dash.rainfall_telemetry', 'Rainfall')}</th>
                <th className="p-3.5">{t('dash.humidity', 'Moisture')}</th>
                <th className="p-3.5">{t('pred.slope_label', 'Slope')}</th>
                <th className="p-3.5">{t('ana.col_risk', 'Risk Score')}</th>
                <th className="p-3.5">{t('common.actions', 'Actions')}</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100 text-slate-700">
              {savedPredictions.map((sp) => (
                <tr key={sp.id} className="hover:bg-slate-50 transition-colors">
                  <td className="p-3.5">
                    <span className="font-mono font-bold text-ner-blue block">{sp.id}</span>
                    <span className="text-[10px] text-slate-400">{sp.timestamp}</span>
                  </td>
                  <td className="p-3.5 font-semibold text-slate-900">{sp.location}</td>
                  <td className="p-3.5">{sp.rainfall} mm</td>
                  <td className="p-3.5">{sp.soilMoisture}%</td>
                  <td className="p-3.5">{sp.slope}°</td>
                  <td className="p-3.5">
                    <span className={clsx(
                      "px-2 py-0.5 rounded-full font-bold text-[10px]",
                      sp.level === 'Critical' ? "bg-red-100 text-red-700" :
                      sp.level === 'High' ? "bg-orange-100 text-orange-700" :
                      "bg-yellow-100 text-yellow-700"
                    )}>
                      {sp.score}% &bull; {sp.level}
                    </span>
                  </td>
                  <td className="p-3.5">
                    <div className="flex items-center gap-1.5">
                      <button
                        onClick={() => handleLoadSaved(sp)}
                        className="px-2 py-1 bg-blue-50 text-ner-blue hover:bg-blue-100 rounded-lg text-[11px] font-semibold cursor-pointer"
                      >
                        Load
                      </button>
                      <button
                        onClick={() => deletePrediction(sp.id)}
                        className="p-1 text-slate-400 hover:text-red-600 rounded-lg cursor-pointer"
                        title="Delete from history"
                      >
                        <Trash2 className="w-3.5 h-3.5" />
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
              {savedPredictions.length === 0 && (
                <tr>
                  <td colSpan={7} className="p-8 text-center text-slate-400">
                    No saved assessments yet. Run an analysis above and click "Save Assessment to History".
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </div>

      {/* Printable Assessment Modal */}
      {printModalOpen && prediction && (
        <div className="fixed inset-0 bg-slate-950/70 backdrop-blur-sm z-[600] flex items-center justify-center p-4">
          <div className="bg-white rounded-3xl shadow-2xl w-full max-w-xl overflow-hidden flex flex-col max-h-[90vh]">
            <div className="p-4 border-b border-slate-200 bg-slate-50 flex items-center justify-between">
              <h3 className="font-bold text-slate-900 text-sm">{t('pred.modal_brief_title', 'Official Hazard Assessment Brief')}</h3>
              <div className="flex items-center gap-2">
                <button
                  onClick={() => window.print()}
                  className="px-3 py-1 bg-blue-600 text-white rounded-xl text-xs font-semibold flex items-center gap-1 cursor-pointer"
                >
                  <Printer className="w-3.5 h-3.5" />
                  <span>{t('btn.print', 'Print / Save PDF')}</span>
                </button>
                <button
                  onClick={() => setPrintModalOpen(false)}
                  className="p-1 text-slate-400 hover:text-slate-600 rounded-full"
                >
                  <X className="w-5 h-5" />
                </button>
              </div>
            </div>
            <div className="p-6 space-y-3 text-xs text-slate-800">
              <div className="border-b pb-3">
                <div className="text-[10px] text-slate-400 uppercase font-bold">{t('pred.modal_loc_sector', 'Location & Sector')}</div>
                <div className="text-base font-bold text-slate-900">{formData.location}</div>
                <div className="text-slate-500 text-[11px]">{t('pred.modal_date', 'Assessment Date')}: {assessmentDate || '14 Oct 2026, 12:00'}</div>
              </div>

              <div className="grid grid-cols-2 gap-2 bg-slate-50 p-3 rounded-xl border border-slate-200 text-[11px]">
                <div>{t('pred.modal_score', 'Probability Score')}: <b>{prediction.score}% ({t('risk.' + prediction.level.toLowerCase(), prediction.level)})</b></div>
                <div>{t('pred.modal_rain', 'Observed Rain')}: <b>{formData.rainfall} mm</b></div>
                <div>{t('pred.modal_forecast', 'Forecast Rain (24h)')}: <b>{formData.forecast} mm</b></div>
                <div>{t('pred.modal_soil', 'Soil Saturation')}: <b>{formData.soilMoisture}%</b></div>
                <div>{t('pred.modal_slope', 'Slope Angle')}: <b>{formData.slope}°</b></div>
                <div>{t('pred.modal_elevation', 'Elevation')}: <b>{formData.elevation}m MSL</b></div>
                {liveWeather && (
                  <div>{t('pred.modal_weather', 'Live Weather')}: <b>{liveWeather.temp}°C, {liveWeather.description}</b></div>
                )}
              </div>

              <div className="bg-amber-50 border border-amber-200 p-3 rounded-xl text-amber-900 text-[11px]">
                <div className="font-bold mb-1">{t('pred.modal_protocol', 'NDMA Operational Protocol')}:</div>
                <p>{prediction.advisory}</p>
              </div>

              <div className="text-[10px] text-slate-400 pt-2 border-t">
                {t('pred.modal_footer', 'Issued by BHARAT-LENS AI Inference Engine • GSI Reference Standard')}
              </div>
            </div>
          </div>
        </div>
      )}

    </div>
  );
}
