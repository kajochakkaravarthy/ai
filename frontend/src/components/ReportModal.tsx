import React, { useState } from 'react';
import { useStore } from '../store/useStore';
import { useTranslation } from '../i18n/useTranslation';
import { X, UploadCloud, MapPin, Send, Compass, CheckCircle2 } from 'lucide-react';
import type { FieldReport, RegionZone } from '../data/mockData';

export function ReportModal() {
  const { isReportModalOpen, toggleReportModal, addReport, isOffline, currentUser } = useStore();
  const { t } = useTranslation();
  
  const [formData, setFormData] = useState({
    type: 'Landslide',
    location: '',
    state: 'Uttarakhand',
    region: 'Western Himalayas' as RegionZone,
    severity: 'High',
    description: '',
    coordinates: ''
  });

  const [isSubmitting, setIsSubmitting] = useState(false);
  const [submitted, setSubmitted] = useState(false);
  const [isGeolocating, setIsGeolocating] = useState(false);

  if (!isReportModalOpen) return null;

  // Auto detect GPS coordinates
  const handleDetectGPS = () => {
    if (!navigator.geolocation) {
      alert('Geolocation is not supported by your browser.');
      return;
    }
    setIsGeolocating(true);
    navigator.geolocation.getCurrentPosition(
      (pos) => {
        const coords = `${pos.coords.latitude.toFixed(4)}, ${pos.coords.longitude.toFixed(4)}`;
        setFormData(prev => ({
          ...prev,
          coordinates: coords,
          location: prev.location || `GPS Location (${coords})`
        }));
        setIsGeolocating(false);
      },
      () => {
        setIsGeolocating(false);
        // Fallback default coordinates for demonstration
        setFormData(prev => ({
          ...prev,
          coordinates: '30.5526, 79.5630',
          location: prev.location || 'Joshimath, Uttarakhand'
        }));
      },
      { timeout: 5000 }
    );
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setIsSubmitting(true);
    
    setTimeout(() => {
      addReport({
        type: formData.type as FieldReport['type'],
        location: formData.location || 'Indian Hill Sector',
        state: formData.state,
        region: formData.region,
        severity: formData.severity as FieldReport['severity'],
        reportedBy: currentUser 
          ? `${currentUser.name} (${currentUser.role} • ${currentUser.badgeId})` 
          : 'Citizen Volunteer / Field Unit',
        coordinates: formData.coordinates || 'Auto-tagged via GIS'
      });
      setIsSubmitting(false);
      setSubmitted(true);
      
      setTimeout(() => {
        setSubmitted(false);
        toggleReportModal(false);
        setFormData({ 
          type: 'Landslide', 
          location: '', 
          state: 'Uttarakhand',
          region: 'Western Himalayas',
          severity: 'High', 
          description: '',
          coordinates: ''
        });
      }, 1800);
    }, 600);
  };

  return (
    <div className="fixed inset-0 bg-slate-950/60 backdrop-blur-sm z-[500] flex items-center justify-center p-4 animate-in fade-in duration-200">
      <div className="bg-white rounded-3xl shadow-2xl w-full max-w-lg overflow-hidden flex flex-col max-h-[92vh]">
        
        {/* Header */}
        <div className="flex justify-between items-center p-5 border-b border-slate-100 bg-slate-50">
          <div>
            <span className="text-[10px] font-bold text-ner-blue uppercase tracking-wider bg-blue-50 px-2 py-0.5 rounded-full">
              {t('modal.report_subtitle', 'National Incident Telemetry')}
            </span>
            <h2 className="text-lg font-bold text-slate-800 mt-0.5">{t('modal.report_title', 'Submit Field Landslide Report')}</h2>
          </div>
          <button 
            onClick={() => toggleReportModal(false)}
            aria-label="Close report modal"
            title="Close report modal"
            className="p-1.5 text-slate-400 hover:text-slate-600 rounded-full hover:bg-slate-200 transition-colors cursor-pointer"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        <div className="p-6 overflow-y-auto">
          {submitted ? (
            <div className="text-center py-8 animate-in zoom-in-95">
              <div className="w-14 h-14 bg-emerald-100 text-emerald-600 rounded-full flex items-center justify-center mx-auto mb-3 shadow-inner">
                <CheckCircle2 className="w-7 h-7" />
              </div>
              <h3 className="text-lg font-bold text-slate-900 mb-1">Incident Report Successfully Logged</h3>
              <p className="text-xs text-slate-500 mb-4">
                Transmitted to National Disaster Management Authority (NDMA) & state SDRF headquarters.
              </p>
              {isOffline && (
                <p className="text-amber-700 bg-amber-50 p-2.5 rounded-xl text-xs border border-amber-200">
                  Offline Buffer: Stored locally in device cache. Will auto-sync when network connectivity resumes.
                </p>
              )}
            </div>
          ) : (
            <form onSubmit={handleSubmit} className="space-y-4 text-xs">
              
              {/* Incident Type & Severity */}
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="block font-bold text-slate-700 mb-1">{t('modal.hazard_type', 'Hazard Event Type')}</label>
                  <select 
                    className="w-full px-3 py-2 border border-slate-300 rounded-xl focus:ring-2 focus:ring-ner-blue outline-none bg-white font-medium text-slate-800"
                    value={formData.type}
                    onChange={e => setFormData({...formData, type: e.target.value})}
                  >
                    <option>Landslide</option>
                    <option>Road Blockage</option>
                    <option>Slope Crack</option>
                    <option>Rockfall</option>
                    <option>Slope Movement</option>
                    <option>Flood</option>
                    <option>Other</option>
                  </select>
                </div>

                <div>
                  <label className="block font-bold text-slate-700 mb-1">{t('modal.severity', 'Severity Level')}</label>
                  <select 
                    className="w-full px-3 py-2 border border-slate-300 rounded-xl focus:ring-2 focus:ring-ner-blue outline-none bg-white font-medium text-slate-800"
                    value={formData.severity}
                    onChange={e => setFormData({...formData, severity: e.target.value})}
                  >
                    <option value="Critical">Critical (Immediate Danger)</option>
                    <option value="High">High (Road Blocked)</option>
                    <option value="Medium">Medium (Active Movement)</option>
                    <option value="Low">Low (Fissure / Crack)</option>
                  </select>
                </div>
              </div>

              {/* Region & State */}
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="block font-bold text-slate-700 mb-1">{t('modal.region', 'Geographic Region')}</label>
                  <select 
                    className="w-full px-3 py-2 border border-slate-300 rounded-xl focus:ring-2 focus:ring-ner-blue outline-none bg-white font-medium text-slate-800"
                    value={formData.region}
                    onChange={e => setFormData({...formData, region: e.target.value as RegionZone})}
                  >
                    <option value="Western Himalayas">Western Himalayas</option>
                    <option value="Western Ghats">Western Ghats</option>
                    <option value="North-East">North-Eastern Region</option>
                    <option value="Eastern Ghats">Eastern Ghats</option>
                  </select>
                </div>

                <div>
                  <label className="block font-bold text-slate-700 mb-1">{t('modal.state', 'State / UT')}</label>
                  <input 
                    type="text" 
                    className="w-full px-3 py-2 border border-slate-300 rounded-xl focus:ring-2 focus:ring-ner-blue outline-none font-medium text-slate-800"
                    value={formData.state}
                    onChange={e => setFormData({...formData, state: e.target.value})}
                    placeholder="e.g. Uttarakhand, Kerala, Himachal"
                  />
                </div>
              </div>

              {/* Location Name & GPS Auto-detect */}
              <div>
                <label className="block font-bold text-slate-700 mb-1">{t('modal.location_name', 'Location / Corridor Name')}</label>
                <div className="relative">
                  <MapPin className="absolute left-3 top-2.5 w-4 h-4 text-slate-400" />
                  <input 
                    required
                    type="text" 
                    className="w-full pl-9 pr-3 py-2 border border-slate-300 rounded-xl focus:ring-2 focus:ring-ner-blue outline-none font-medium text-slate-800"
                    placeholder="e.g. Meppadi-Chooralmala Ghat or NH-44 Panthyal"
                    value={formData.location}
                    onChange={e => setFormData({...formData, location: e.target.value})}
                  />
                </div>
              </div>

              {/* GPS Coordinates & Auto-locate button */}
              <div>
                <div className="flex justify-between items-center mb-1">
                  <label className="font-bold text-slate-700">{t('modal.coordinates', 'GPS Coordinates (Latitude, Longitude)')}</label>
                  <button
                    type="button"
                    onClick={handleDetectGPS}
                    disabled={isGeolocating}
                    className="text-ner-blue hover:text-blue-700 font-semibold flex items-center gap-1 text-[11px]"
                  >
                    <Compass className="w-3 h-3" />
                    {isGeolocating ? "Locating..." : t('modal.detect_gps', 'Auto-Detect My GPS')}
                  </button>
                </div>
                <input 
                  type="text" 
                  className="w-full px-3 py-2 border border-slate-300 rounded-xl focus:ring-2 focus:ring-ner-blue outline-none font-mono text-slate-800"
                  placeholder="e.g. 11.5543, 76.1340"
                  value={formData.coordinates}
                  onChange={e => setFormData({...formData, coordinates: e.target.value})}
                />
              </div>

              {/* Description */}
              <div>
                <label className="block font-bold text-slate-700 mb-1">{t('modal.description', 'Field Observations (Optional)')}</label>
                <textarea 
                  rows={2}
                  className="w-full px-3 py-2 border border-slate-300 rounded-xl focus:ring-2 focus:ring-ner-blue outline-none resize-none text-slate-800"
                  placeholder="Observed debris volume, road cracks, stranded vehicles..."
                  value={formData.description}
                  onChange={e => setFormData({...formData, description: e.target.value})}
                ></textarea>
              </div>

              {/* Photo Upload mockup */}
              <div>
                <label className="block font-bold text-slate-700 mb-1">Geotagged Photo Verification</label>
                <div className="border border-dashed border-slate-300 rounded-xl p-3 flex items-center justify-center gap-2 text-slate-500 hover:bg-slate-50 cursor-pointer transition-colors">
                  <UploadCloud className="w-5 h-5 text-ner-blue" />
                  <span className="text-xs font-medium">Attach slope photo (EXIF GPS auto-extracted)</span>
                </div>
              </div>

              {/* Submit */}
              <div className="pt-2">
                <button 
                  type="submit" 
                  disabled={isSubmitting || !formData.location}
                  className="w-full bg-ner-navy hover:bg-slate-800 text-white font-bold py-2.5 rounded-xl shadow-md transition-all flex justify-center items-center gap-2 disabled:opacity-70 text-xs cursor-pointer"
                >
                  {isSubmitting ? (
                    <div className="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin"></div>
                  ) : (
                    <>
                      <Send className="w-3.5 h-3.5" />
                      {t('modal.submit', 'Submit Incident Report to Central Command')}
                    </>
                  )}
                </button>
              </div>

            </form>
          )}
        </div>

      </div>
    </div>
  );
}
