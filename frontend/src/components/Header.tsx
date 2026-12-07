import React, { useState } from 'react';
import { 
  Menu, Wifi, WifiOff, Globe, Bell, MapPin, Volume2, VolumeX, 
  AlertTriangle, RefreshCw, Sparkles, LogIn, LogOut, ShieldCheck, ChevronDown 
} from 'lucide-react';
import clsx from 'clsx';
import { useStore } from '../store/useStore';
import { useTranslation } from '../i18n/useTranslation';
import { LANGUAGES, type SupportedLanguage } from '../i18n/translations';
import { soundService } from '../services/soundService';
import { Link } from 'react-router-dom';

interface HeaderProps {
  toggleSidebar: () => void;
}

export function Header({ toggleSidebar }: HeaderProps) {
  const { 
    isOffline, 
    toggleOffline, 
    alerts, 
    selectedRegion, 
    setSelectedRegion,
    language,
    setLanguage,
    emergencyAudioEnabled,
    toggleEmergencyAudio,
    pendingSyncCount,
    syncOfflineQueue,
    currentUser,
    isAuthenticated,
    logout
  } = useStore();

  const { t } = useTranslation();
  const [langDropdown, setLangDropdown] = useState(false);
  const [userDropdown, setUserDropdown] = useState(false);
  const [showTicker, setShowTicker] = useState(true);

  const unreviewedAlerts = alerts.filter(a => !a.isReviewed).length;
  const currentLangObj = LANGUAGES.find(l => l.code === language) || LANGUAGES[0];

  const handleLangSelect = (code: SupportedLanguage) => {
    setLanguage(code);
    setLangDropdown(false);
  };

  return (
    <div className="flex flex-col z-30 relative select-none">
      
      {/* Emergency Broadcast Ticker Banner */}
      {showTicker && (
        <div className="bg-gradient-to-r from-red-600 via-rose-600 to-red-700 text-white px-3 py-1 text-xs font-semibold flex items-center justify-between shadow-xs">
          <div className="flex items-center gap-2 overflow-hidden truncate">
            <span className="bg-white text-red-700 px-1.5 py-0.2 rounded text-[10px] font-black uppercase tracking-wider shrink-0 animate-pulse flex items-center gap-1">
              <AlertTriangle className="w-3 h-3" />
              {t('emergency.broadcast', 'CRITICAL NDMA ALERT')}
            </span>
            <span className="truncate text-[11px] font-medium opacity-95">
              {t('broadcast.ticker', 'High risk of slope failure reported in Wayanad, Joshimath, and Ramban NH-44 corridors. Heavy precipitation active.')}
            </span>
          </div>

          <div className="flex items-center gap-2 shrink-0 ml-2">
            {/* Audio Sirens / Alert Chime toggle with Sarvam Indic Voice */}
            <button
              onClick={() => {
                const nextState = !emergencyAudioEnabled;
                toggleEmergencyAudio();
                if (nextState) {
                  soundService.playVoiceBroadcast(
                    t('broadcast.ticker', 'High risk of slope failure reported in Wayanad, Joshimath, and Ramban NH-44 corridors. Heavy precipitation active.'),
                    language
                  );
                } else {
                  soundService.stopVoiceBroadcast();
                }
              }}
              className={clsx(
                "px-2 py-0.5 rounded text-[10px] font-bold flex items-center gap-1 transition-all cursor-pointer border",
                emergencyAudioEnabled 
                  ? "bg-amber-400 text-slate-900 border-amber-300 shadow-sm" 
                  : "bg-red-700/60 text-white/90 border-red-500 hover:bg-red-700"
              )}
              title={emergencyAudioEnabled ? "Emergency Sirens & Voice Active (Click to mute)" : "Enable NDMA Emergency Alert Chimes & Voice Broadcast"}
            >
              {emergencyAudioEnabled ? <Volume2 className="w-3 h-3" /> : <VolumeX className="w-3 h-3" />}
              <span className="hidden sm:inline">{t('audio.alert', 'Sound Alert')}: {emergencyAudioEnabled ? 'ON' : 'OFF'}</span>
            </button>

            <button
              onClick={() => setShowTicker(false)}
              className="text-white/80 hover:text-white text-xs px-1"
              title="Dismiss banner"
            >
              &times;
            </button>
          </div>
        </div>
      )}

      {/* Main Header Bar */}
      <header className="bg-white border-b border-slate-200 h-16 flex items-center justify-between px-4 lg:px-6 shadow-xs">
        
        {/* Left: Hamburger menu + Pan-India Title */}
        <div className="flex items-center gap-3 flex-1 min-w-0 mr-3">
          <button
            onClick={toggleSidebar}
            className="lg:hidden p-2 text-slate-600 hover:bg-slate-100 rounded-xl transition-colors cursor-pointer"
          >
            <Menu className="w-5 h-5" />
          </button>

          <div className="flex items-center gap-2.5 truncate">
            <div className="w-8 h-8 rounded-xl bg-gradient-to-tr from-ner-navy to-ner-blue text-white flex items-center justify-center font-black text-sm shadow-sm shrink-0">
              🇮🇳
            </div>
            <div className="truncate">
              <div className="flex items-center gap-2">
                <h2 className="text-sm font-bold text-slate-900 truncate">
                  {t('app.title', 'BHARAT-LENS')}
                </h2>
                <span className="hidden md:inline-block bg-ner-blue/10 text-ner-blue text-[10px] font-bold px-2 py-0.5 rounded-full uppercase tracking-wider shrink-0">
                  {t('app.subtitle', 'National Disaster System')}
                </span>
              </div>
              <p className="text-[11px] text-slate-400 hidden sm:block truncate">
                {t('app.tagline', 'National Landslide Early Warning & Geospatial Surveillance System • All-India Coverage')}
              </p>
            </div>
          </div>
        </div>

        {/* Right Controls */}
        <div className="flex items-center gap-2 shrink-0">
          
          {/* Region Filter in Header */}
          <div className="hidden xl:flex items-center gap-1 bg-slate-50 border border-slate-200/80 rounded-xl p-1 text-xs">
            <MapPin className="w-3.5 h-3.5 text-slate-400 ml-1.5" />
            <select
              value={selectedRegion}
              onChange={(e) => setSelectedRegion(e.target.value as any)}
              className="bg-transparent text-slate-700 font-semibold px-2 py-1 outline-none text-xs cursor-pointer"
            >
              <option value="All India">🇮🇳 {t('region.all_india', 'All India')}</option>
              <option value="Western Himalayas">🏔️ {t('region.himalayas', 'Western Himalayas')}</option>
              <option value="Western Ghats">🌊 {t('region.ghats', 'Western Ghats')}</option>
              <option value="North-East">🌲 {t('region.northeast', 'North-East')}</option>
              <option value="Eastern Ghats">⛰️ {t('region.eghats', 'Eastern Ghats')}</option>
            </select>
          </div>

          {/* Pending Sync Button if offline reports are queued */}
          {pendingSyncCount > 0 && (
            <button
              onClick={syncOfflineQueue}
              className="flex items-center gap-1.5 px-2.5 py-1.5 rounded-xl text-xs font-bold bg-amber-50 text-amber-800 border border-amber-300 hover:bg-amber-100 transition-all cursor-pointer animate-pulse"
              title="Click to synchronize queued reports with Central Disaster Database"
            >
              <RefreshCw className="w-3 h-3 animate-spin text-amber-600" />
              <span>Sync {pendingSyncCount} Report{pendingSyncCount > 1 ? 's' : ''}</span>
            </button>
          )}

          {/* Offline / Online Satellite Toggle */}
          <button
            onClick={toggleOffline}
            className={clsx(
              "flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-semibold transition-all border cursor-pointer",
              isOffline 
                ? "bg-red-50 text-red-700 border-red-200 hover:bg-red-100" 
                : "bg-emerald-50 text-emerald-700 border-emerald-200 hover:bg-emerald-100"
            )}
            title="Toggle Network Cache Mode"
          >
            {isOffline ? (
              <>
                <WifiOff className="w-3.5 h-3.5" />
                <span className="hidden sm:inline">{t('offline.cache', 'Offline Cache Active')}</span>
              </>
            ) : (
              <>
                <Wifi className="w-3.5 h-3.5" />
                <span className="hidden sm:inline">{t('satellites.online', 'Satellites Online')}</span>
              </>
            )}
          </button>

          {/* Language Selector */}
          <div className="relative">
            <button 
              onClick={() => setLangDropdown(!langDropdown)}
              className="px-2.5 py-1.5 text-slate-700 bg-slate-50 hover:bg-slate-100 border border-slate-200 rounded-xl transition-colors flex items-center gap-1.5 text-xs font-semibold cursor-pointer"
            >
              <Globe className="w-3.5 h-3.5 text-blue-600" />
              <span>{currentLangObj.nativeName}</span>
            </button>
            
            {langDropdown && (
              <>
                <div 
                  className="fixed inset-0 z-40" 
                  onClick={() => setLangDropdown(false)} 
                />
                <div className="absolute right-0 mt-2 w-64 bg-white rounded-2xl shadow-xl border border-slate-200 py-1.5 z-50 animate-in fade-in zoom-in-95">
                  <div className="px-3.5 py-1.5 text-[10px] font-bold text-slate-400 uppercase tracking-wider flex items-center justify-between border-b border-slate-100 mb-1">
                    <span>{t('select.language', 'Select Indian Language')}</span>
                    <span className="text-[9px] bg-blue-50 text-blue-700 px-1.5 py-0.5 rounded font-mono font-semibold">11 Indic</span>
                  </div>
                  <div className="max-h-64 overflow-y-auto divide-y divide-slate-50">
                    {LANGUAGES.map((lang) => (
                      <button 
                        key={lang.code}
                        onClick={() => handleLangSelect(lang.code)}
                        className={clsx(
                          "w-full text-left px-3.5 py-2 text-xs font-medium transition-colors cursor-pointer flex items-center justify-between group",
                          language === lang.code 
                            ? "bg-blue-50/80 text-blue-700 font-bold" 
                            : "text-slate-700 hover:bg-slate-50"
                        )}
                      >
                        <div className="flex flex-col">
                          <span className="text-xs">{lang.nativeName}</span>
                          <span className="text-[10px] text-slate-400 font-normal">{lang.region}</span>
                        </div>
                        <span className="text-[10px] text-slate-400 font-normal group-hover:text-slate-600">{lang.name}</span>
                      </button>
                    ))}
                  </div>
                  <div className="px-3 py-1.5 mt-1 border-t border-slate-100 bg-slate-50/80 text-[10px] text-slate-500 flex items-center justify-between">
                    <span className="flex items-center gap-1 font-medium text-slate-600">
                      <Sparkles className="w-3 h-3 text-amber-500" />
                      Sarvam Indic AI
                    </span>
                    <span className="text-[9px] text-slate-400 font-mono">Mayura & Bulbul</span>
                  </div>
                </div>
              </>
            )}
          </div>

          {/* Alerts Notification Button */}
          <Link
            to="/alerts"
            className="p-2 text-slate-600 hover:bg-slate-100 rounded-xl transition-colors relative"
            title={`${unreviewedAlerts} ${t('alerts.active', 'active alerts')}`}
          >
            <Bell className="w-4 h-4" />
            {unreviewedAlerts > 0 && (
              <span className="absolute top-1.5 right-1.5 w-2 h-2 bg-red-500 rounded-full ring-2 ring-white animate-pulse"></span>
            )}
          </Link>

          {/* Officer Profile Dropdown / Login Button */}
          {isAuthenticated && currentUser ? (
            <div className="relative ml-1">
              <button
                onClick={() => setUserDropdown(!userDropdown)}
                className="flex items-center gap-2 p-1 sm:pr-2.5 rounded-xl border border-slate-200 bg-slate-50 hover:bg-slate-100 transition-all cursor-pointer"
                title={`${currentUser.name} (${currentUser.role})`}
              >
                <div className={clsx(
                  "w-7 h-7 rounded-lg bg-gradient-to-tr text-white text-[11px] font-black flex items-center justify-center shadow-xs shrink-0",
                  currentUser.avatarBg || "from-blue-600 to-indigo-700"
                )}>
                  {currentUser.avatarInitials}
                </div>
                <div className="hidden lg:flex flex-col text-left">
                  <span className="text-xs font-bold text-slate-800 leading-tight truncate max-w-[110px]">
                    {currentUser.name}
                  </span>
                  <span className="text-[10px] text-slate-400 font-medium leading-none truncate max-w-[110px]">
                    {currentUser.role}
                  </span>
                </div>
                <ChevronDown className="w-3 h-3 text-slate-400 hidden sm:block" />
              </button>

              {userDropdown && (
                <>
                  <div 
                    className="fixed inset-0 z-40" 
                    onClick={() => setUserDropdown(false)} 
                  />
                  <div className="absolute right-0 mt-2 w-72 bg-white rounded-2xl shadow-xl border border-slate-200 py-2 z-50 animate-in fade-in zoom-in-95">
                    {/* Header with badge info */}
                    <div className="px-4 py-2 border-b border-slate-100">
                      <div className="flex items-center gap-2.5 mb-1.5">
                        <div className={clsx(
                          "w-9 h-9 rounded-xl bg-gradient-to-tr text-white text-xs font-black flex items-center justify-center shadow-xs shrink-0",
                          currentUser.avatarBg || "from-blue-600 to-indigo-700"
                        )}>
                          {currentUser.avatarInitials}
                        </div>
                        <div className="min-w-0 flex-1">
                          <p className="text-xs font-bold text-slate-900 truncate">{currentUser.name}</p>
                          <p className="text-[10px] text-slate-500 font-mono truncate">{currentUser.email}</p>
                        </div>
                      </div>

                      <div className="flex items-center gap-1.5 flex-wrap mt-2">
                        <span className="bg-blue-50 text-ner-blue text-[10px] font-bold px-2 py-0.5 rounded-md border border-blue-100">
                          {currentUser.role}
                        </span>
                        <span className="bg-emerald-50 text-emerald-700 text-[10px] font-bold px-2 py-0.5 rounded-md border border-emerald-100">
                          {currentUser.badgeId}
                        </span>
                      </div>
                    </div>

                    {/* Operational Details */}
                    <div className="px-4 py-2.5 text-[11px] space-y-1.5 text-slate-600 border-b border-slate-100 bg-slate-50/60">
                      <div className="flex items-center justify-between">
                        <span className="text-slate-400 font-medium">Clearance:</span>
                        <span className="font-bold text-slate-700">{currentUser.clearanceLevel}</span>
                      </div>
                      <div className="flex items-center justify-between">
                        <span className="text-slate-400 font-medium">Sector:</span>
                        <span className="font-semibold text-slate-700">{currentUser.assignedRegion}</span>
                      </div>
                      <div className="flex items-center justify-between">
                        <span className="text-slate-400 font-medium">Station:</span>
                        <span className="text-[10px] text-slate-500 truncate max-w-[150px]">{currentUser.organization}</span>
                      </div>
                    </div>

                    {/* Action Links */}
                    <div className="p-1.5 space-y-0.5">
                      <Link
                        to="/login?switch=true"
                        onClick={() => setUserDropdown(false)}
                        className="w-full flex items-center gap-2 px-3 py-2 text-xs font-semibold text-slate-700 hover:bg-slate-50 rounded-xl transition-colors cursor-pointer"
                      >
                        <ShieldCheck className="w-3.5 h-3.5 text-blue-600" />
                        <span>{t('auth.switch_account', 'Switch Officer Profile / Command Portal')}</span>
                      </Link>

                      <button
                        onClick={() => {
                          logout();
                          setUserDropdown(false);
                        }}
                        className="w-full flex items-center gap-2 px-3 py-2 text-xs font-semibold text-red-600 hover:bg-red-50 rounded-xl transition-colors cursor-pointer text-left"
                      >
                        <LogOut className="w-3.5 h-3.5 text-red-500" />
                        <span>{t('auth.sign_out', 'Sign Out of Terminal')}</span>
                      </button>
                    </div>
                  </div>
                </>
              )}
            </div>
          ) : (
            <Link
              to="/login"
              className="flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-bold bg-ner-navy hover:bg-slate-900 text-white transition-all shadow-xs cursor-pointer ml-1"
              title={t('auth.officer_login', 'Disaster Command Portal Login')}
            >
              <LogIn className="w-3.5 h-3.5 text-blue-400" />
              <span className="hidden sm:inline">{t('auth.officer_login', 'Officer Login')}</span>
            </Link>
          )}
        </div>

      </header>
    </div>
  );
}
