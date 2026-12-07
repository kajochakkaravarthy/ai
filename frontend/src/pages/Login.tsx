import React, { useState, useEffect } from 'react';
import { useNavigate, Link, useLocation } from 'react-router-dom';
import { 
  ShieldCheck, Lock, Mail, Eye, EyeOff, KeyRound, 
  ArrowRight, Sparkles, Globe, 
  AlertTriangle, CheckCircle2, UserCheck, 
  HelpCircle, Radio, ShieldAlert, LogOut, ArrowLeft
} from 'lucide-react';
import clsx from 'clsx';
import { useStore, PRESET_USERS } from '../store/useStore';
import { useTranslation } from '../i18n/useTranslation';
import { LANGUAGES } from '../i18n/translations';

export function Login() {
  const navigate = useNavigate();
  const { 
    currentUser, 
    isAuthenticated, 
    login, 
    logout, 
    language, 
    setLanguage, 
    toggleReportModal,
    emergencyAudioEnabled,
    toggleEmergencyAudio 
  } = useStore();

  const { t } = useTranslation();

  const location = useLocation();
  const searchParams = new URLSearchParams(location.search);
  const isSwitchParam = searchParams.get('switch') === 'true';
  const targetPath = (location.state as any)?.from?.pathname || '/';

  // Selected preset role
  const [selectedPresetKey, setSelectedPresetKey] = useState<string>('gsi');
  const [emailOrBadge, setEmailOrBadge] = useState<string>(PRESET_USERS.gsi.email);
  const [password, setPassword] = useState<string>('••••••••••••');
  const [showPassword, setShowPassword] = useState<boolean>(false);
  const [enable2FA, setEnable2FA] = useState<boolean>(false);
  const [otpCode, setOtpCode] = useState<string>('849201');
  const [rememberMe, setRememberMe] = useState<boolean>(true);

  // UI States
  const [isLoading, setIsLoading] = useState<boolean>(false);
  const [errorMessage, setErrorMessage] = useState<string | null>(null);
  const [successMessage, setSuccessMessage] = useState<string | null>(null);
  const [showHelpModal, setShowHelpModal] = useState<boolean>(false);
  const [langDropdown, setLangDropdown] = useState<boolean>(false);
  const [isSwitchingProfile, setIsSwitchingProfile] = useState<boolean>(isSwitchParam);

  // If already authenticated and not switching, redirect straight to the main page
  useEffect(() => {
    if (isAuthenticated && !isSwitchingProfile && !isSwitchParam) {
      navigate(targetPath, { replace: true });
    }
  }, [isAuthenticated, isSwitchingProfile, isSwitchParam, navigate, targetPath]);

  const currentLangObj = LANGUAGES.find(l => l.code === language) || LANGUAGES[0];

  // Select a preset profile
  const handleSelectPreset = (key: string) => {
    setSelectedPresetKey(key);
    const user = PRESET_USERS[key];
    if (user) {
      setEmailOrBadge(user.email);
      setPassword('LandslideSecure2026!');
      setErrorMessage(null);
    }
  };

  // Handle standard authentication
  const handleLoginSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setErrorMessage(null);

    if (!emailOrBadge.trim()) {
      setErrorMessage(t('auth.err_empty_id', 'Please enter your Official Email or Officer Badge ID.'));
      return;
    }
    if (!password.trim()) {
      setErrorMessage(t('auth.err_empty_pass', 'Please enter your Security Passcode.'));
      return;
    }
    if (enable2FA && otpCode.trim().length < 6) {
      setErrorMessage(t('auth.err_invalid_otp', 'Please enter the 6-digit 2FA Security Token.'));
      return;
    }

    setIsLoading(true);

    // Realistic authentication flow with chime & redirect
    setTimeout(() => {
      // Find matching preset user or construct dynamic profile
      const matchedUser = Object.values(PRESET_USERS).find(
        u => u.email.toLowerCase() === emailOrBadge.toLowerCase() || 
             u.badgeId.toLowerCase() === emailOrBadge.toLowerCase()
      ) || {
        ...PRESET_USERS[selectedPresetKey],
        email: emailOrBadge.includes('@') ? emailOrBadge : `${emailOrBadge.toLowerCase()}@disaster-ops.gov.in`,
        badgeId: emailOrBadge.includes('@') ? 'GOI-DIS-991' : emailOrBadge.toUpperCase(),
      };

      login(matchedUser);
      setIsLoading(false);
      setIsSwitchingProfile(false);
      setSuccessMessage(t('auth.success_msg', `Authentication Successful! Welcome, ${matchedUser.name}.`));

      setTimeout(() => {
        navigate(targetPath, { replace: true });
      }, 800);
    }, 700);
  };

  // Quick 1-click login using a preset
  const handleQuickLogin = (presetKey: string) => {
    handleSelectPreset(presetKey);
    setIsLoading(true);
    setTimeout(() => {
      const user = PRESET_USERS[presetKey];
      login(user);
      setIsLoading(false);
      setIsSwitchingProfile(false);
      setSuccessMessage(t('auth.success_msg', `Authenticated as ${user.name} (${user.role}). Entering Command Center...`));
      setTimeout(() => {
        navigate(targetPath, { replace: true });
      }, 700);
    }, 500);
  };

  // Jan Parichay (National SSO) simulation
  const handleJanParichaySSO = () => {
    setIsLoading(true);
    setErrorMessage(null);
    setTimeout(() => {
      const ssoUser = PRESET_USERS[selectedPresetKey] || PRESET_USERS.ndma;
      login(ssoUser);
      setIsLoading(false);
      setIsSwitchingProfile(false);
      setSuccessMessage(t('auth.sso_success', `MeriPehchaan Jan Parichay SSO Verified. Logged in as ${ssoUser.name}.`));
      setTimeout(() => {
        navigate(targetPath, { replace: true });
      }, 800);
    }, 800);
  };

  return (
    <div className="min-h-screen bg-slate-950 text-slate-100 flex flex-col relative overflow-x-hidden selection:bg-blue-600 selection:text-white">
      
      {/* Ambient Background Glowing Effects */}
      <div className="fixed inset-0 pointer-events-none overflow-hidden z-0">
        <div className="absolute -top-40 -left-40 w-96 h-96 bg-blue-600/15 rounded-full blur-3xl animate-pulse" />
        <div className="absolute top-1/3 -right-40 w-[30rem] h-[30rem] bg-indigo-600/10 rounded-full blur-3xl" />
        <div className="absolute -bottom-40 left-1/3 w-[32rem] h-[32rem] bg-emerald-600/10 rounded-full blur-3xl" />
        {/* Subtle grid texture overlay */}
        <div className="absolute inset-0 bg-[radial-gradient(#334155_1px,transparent_1px)] [background-size:28px_28px] opacity-25" />
      </div>

      {/* Top Warning Marquee Banner */}
      <div className="bg-gradient-to-r from-red-600 via-rose-600 to-red-700 text-white px-3 py-1.5 text-xs font-semibold flex items-center justify-between shadow-md relative z-20">
        <div className="flex items-center gap-2 overflow-hidden truncate">
          <span className="bg-white text-red-700 px-1.5 py-0.5 rounded text-[10px] font-black uppercase tracking-wider shrink-0 animate-pulse flex items-center gap-1">
            <AlertTriangle className="w-3 h-3" />
            {t('emergency.broadcast', 'CRITICAL NDMA ALERT')}
          </span>
          <span className="truncate text-[11px] font-medium opacity-95">
            {t('broadcast.ticker', 'High risk of slope failure reported in Wayanad, Joshimath, and Ramban NH-44 corridors. Heavy precipitation active.')}
          </span>
        </div>

        <div className="flex items-center gap-2 shrink-0 ml-2">
          <button
            onClick={() => {
              toggleEmergencyAudio();
            }}
            className={clsx(
              "px-2 py-0.5 rounded text-[10px] font-bold flex items-center gap-1 transition-all cursor-pointer border",
              emergencyAudioEnabled 
                ? "bg-amber-400 text-slate-900 border-amber-300" 
                : "bg-red-700/60 text-white/90 border-red-500 hover:bg-red-700"
            )}
            title="Toggle Alert Sirens"
          >
            <Radio className="w-3 h-3" />
            <span className="hidden sm:inline">Sirens: {emergencyAudioEnabled ? 'ON' : 'OFF'}</span>
          </button>
        </div>
      </div>

      {/* Top Navigation Bar */}
      <header className="h-16 border-b border-slate-800/80 bg-slate-950/80 backdrop-blur-md px-4 lg:px-8 flex items-center justify-between relative z-20">
        
        {/* Left: Brand & National System */}
        <Link to={isAuthenticated ? "/" : "/login"} className="flex items-center gap-2.5 group">
          <div className="w-9 h-9 rounded-xl bg-gradient-to-tr from-ner-navy via-blue-700 to-blue-500 text-white flex items-center justify-center font-black text-base shadow-md group-hover:scale-105 transition-transform">
            🇮🇳
          </div>
          <div>
            <div className="flex items-center gap-2">
              <span className="text-base font-black tracking-tight text-white">
                {t('app.title', 'BHARAT-LENS')}
              </span>
              <span className="bg-blue-500/20 text-blue-400 border border-blue-500/30 text-[10px] font-bold px-2 py-0.5 rounded-full uppercase tracking-wider hidden sm:inline-block">
                {t('app.subtitle', 'National Disaster System')}
              </span>
            </div>
            <p className="text-[10px] text-slate-400 hidden md:block">
              {t('auth.gov_banner', 'Geological Survey of India & NDMA Integrated Command')}
            </p>
          </div>
        </Link>

        {/* Right: Telemetry status, Language switcher & Back to Dashboard */}
        <div className="flex items-center gap-2 sm:gap-3">
          
          {/* Live Telemetry Pill */}
          <div className="hidden md:flex items-center gap-2 px-2.5 py-1 rounded-xl bg-slate-900 border border-slate-800 text-xs text-slate-300">
            <span className="w-2 h-2 rounded-full bg-emerald-400 animate-pulse" />
            <span className="font-semibold text-[11px] text-slate-300">
              {t('satellites.online', 'Satellites Online')}
            </span>
          </div>

          {/* Indic Language Selector */}
          <div className="relative">
            <button
              onClick={() => setLangDropdown(!langDropdown)}
              className="px-2.5 py-1.5 text-slate-300 bg-slate-900 hover:bg-slate-800 border border-slate-800 rounded-xl transition-colors flex items-center gap-1.5 text-xs font-semibold cursor-pointer"
            >
              <Globe className="w-3.5 h-3.5 text-blue-400" />
              <span>{currentLangObj.nativeName}</span>
            </button>

            {langDropdown && (
              <>
                <div 
                  className="fixed inset-0 z-40" 
                  onClick={() => setLangDropdown(false)} 
                />
                <div className="absolute right-0 mt-2 w-64 bg-slate-900 rounded-2xl shadow-2xl border border-slate-800 py-1.5 z-50">
                  <div className="px-3.5 py-1.5 text-[10px] font-bold text-slate-400 uppercase tracking-wider flex items-center justify-between border-b border-slate-800 mb-1">
                    <span>{t('select.language', 'Select Indian Language')}</span>
                    <span className="text-[9px] bg-blue-500/20 text-blue-400 px-1.5 py-0.5 rounded font-mono font-semibold">11 Indic</span>
                  </div>
                  <div className="max-h-60 overflow-y-auto divide-y divide-slate-800/60">
                    {LANGUAGES.map((lang) => (
                      <button
                        key={lang.code}
                        onClick={() => {
                          setLanguage(lang.code);
                          setLangDropdown(false);
                        }}
                        className={clsx(
                          "w-full text-left px-3.5 py-2 text-xs font-medium transition-colors cursor-pointer flex items-center justify-between group",
                          language === lang.code 
                            ? "bg-blue-600/20 text-blue-400 font-bold" 
                            : "text-slate-300 hover:bg-slate-800"
                        )}
                      >
                        <div className="flex flex-col">
                          <span className="text-xs">{lang.nativeName}</span>
                          <span className="text-[10px] text-slate-500 font-normal">{lang.region}</span>
                        </div>
                        <span className="text-[10px] text-slate-400 font-normal group-hover:text-slate-200">{lang.name}</span>
                      </button>
                    ))}
                  </div>
                </div>
              </>
            )}
          </div>

          {/* Back to Dashboard Link or Auth Required indicator */}
          {isAuthenticated ? (
            <Link
              to="/"
              className="flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-bold text-slate-300 bg-slate-900 hover:bg-slate-800 border border-slate-800 transition-all hover:text-white"
            >
              <ArrowLeft className="w-3.5 h-3.5" />
              <span className="hidden sm:inline">{t('nav.dashboard', 'Dashboard')}</span>
            </Link>
          ) : (
            <div className="flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-semibold text-amber-400 bg-amber-500/10 border border-amber-500/20">
              <Lock className="w-3.5 h-3.5 text-amber-400" />
              <span className="hidden sm:inline">{t('auth.login_required', 'Access Restricted • Login Required')}</span>
            </div>
          )}
        </div>

      </header>

      {/* Main Container */}
      <main className="flex-1 max-w-7xl w-full mx-auto px-4 py-8 lg:py-12 flex flex-col justify-center relative z-10">
        
        {/* If Already Authenticated and Not in switch mode, show active session banner */}
        {isAuthenticated && currentUser && !isSwitchingProfile ? (
          <div className="max-w-2xl mx-auto w-full bg-slate-900/90 border border-slate-800 rounded-3xl p-6 sm:p-10 shadow-2xl backdrop-blur-xl relative">
            <div className="absolute top-0 inset-x-0 h-1 bg-gradient-to-r from-emerald-500 via-blue-500 to-indigo-500 rounded-t-3xl" />
            
            <div className="text-center mb-6">
              <div className="inline-flex items-center gap-2 bg-emerald-500/10 text-emerald-400 border border-emerald-500/20 px-3 py-1 rounded-full text-xs font-bold uppercase tracking-wider mb-3">
                <CheckCircle2 className="w-3.5 h-3.5" />
                {t('auth.active_session', 'Active Command Terminal Session')}
              </div>
              <h2 className="text-2xl font-black text-white">
                {t('auth.session_authenticated', 'Terminal Operational & Authorized')}
              </h2>
              <p className="text-xs text-slate-400 mt-1 max-w-md mx-auto">
                {t('auth.session_desc', 'Your security clearance token is currently active. You have full access to GIS monitoring, AI early warnings, and emergency dispatches.')}
              </p>
            </div>

            {/* Officer Profile Dossier Card */}
            <div className="bg-slate-950/80 border border-slate-800/90 rounded-2xl p-5 mb-6">
              <div className="flex flex-col sm:flex-row items-center sm:items-start gap-4">
                <div className={clsx(
                  "w-16 h-16 rounded-2xl bg-gradient-to-tr text-white text-xl font-black flex items-center justify-center shrink-0 shadow-lg border border-white/10",
                  currentUser.avatarBg || "from-blue-600 to-indigo-700"
                )}>
                  {currentUser.avatarInitials}
                </div>
                <div className="flex-1 text-center sm:text-left min-w-0">
                  <div className="flex flex-col sm:flex-row sm:items-center gap-2 justify-between">
                    <div>
                      <h3 className="text-lg font-bold text-white truncate">{currentUser.name}</h3>
                      <p className="text-xs text-slate-400 font-mono">{currentUser.email}</p>
                    </div>
                    <span className="bg-blue-500/20 text-blue-400 border border-blue-500/30 px-2.5 py-1 rounded-lg text-xs font-bold">
                      {currentUser.role}
                    </span>
                  </div>

                  <div className="grid grid-cols-1 sm:grid-cols-2 gap-2 mt-4 text-xs text-slate-300 border-t border-slate-800/80 pt-3">
                    <div>
                      <span className="text-slate-500 block text-[10px] uppercase font-bold tracking-wider">Badge Identifier</span>
                      <span className="font-mono text-emerald-400 font-bold">{currentUser.badgeId}</span>
                    </div>
                    <div>
                      <span className="text-slate-500 block text-[10px] uppercase font-bold tracking-wider">Clearance Level</span>
                      <span className="font-semibold text-slate-200">{currentUser.clearanceLevel}</span>
                    </div>
                    <div>
                      <span className="text-slate-500 block text-[10px] uppercase font-bold tracking-wider">Disaster Sector</span>
                      <span className="font-semibold text-slate-200">{currentUser.assignedRegion}</span>
                    </div>
                    <div>
                      <span className="text-slate-500 block text-[10px] uppercase font-bold tracking-wider">Organization</span>
                      <span className="font-semibold text-slate-200 truncate block">{currentUser.organization}</span>
                    </div>
                  </div>
                </div>
              </div>
            </div>

            {/* Action Buttons */}
            <div className="flex flex-col sm:flex-row gap-3">
              <button
                onClick={() => navigate('/')}
                className="flex-1 bg-ner-blue hover:bg-blue-600 text-white font-bold py-3 px-4 rounded-xl text-xs sm:text-sm flex items-center justify-center gap-2 shadow-lg shadow-blue-900/30 cursor-pointer transition-all hover:scale-[1.01]"
              >
                <span>{t('auth.enter_dashboard', 'Enter National Command Dashboard')}</span>
                <ArrowRight className="w-4 h-4" />
              </button>

              <button
                onClick={() => setIsSwitchingProfile(true)}
                className="bg-slate-800 hover:bg-slate-700 text-slate-200 font-semibold py-3 px-4 rounded-xl text-xs sm:text-sm flex items-center justify-center gap-2 border border-slate-700 cursor-pointer transition-all"
              >
                <UserCheck className="w-4 h-4 text-blue-400" />
                <span>{t('auth.switch_account', 'Switch Officer Role')}</span>
              </button>

              <button
                onClick={() => logout()}
                className="bg-red-500/10 hover:bg-red-500/20 text-red-400 border border-red-500/20 font-semibold py-3 px-4 rounded-xl text-xs sm:text-sm flex items-center justify-center gap-2 cursor-pointer transition-all"
                title="Sign Out"
              >
                <LogOut className="w-4 h-4" />
                <span>{t('auth.sign_out', 'Log Out')}</span>
              </button>
            </div>

          </div>
        ) : (

          /* Standard 2-Column Command Portal Login View */
          <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 lg:gap-12 items-center">
            
            {/* Left Column: National Surveillance Context & Live Telemetry (5 cols) */}
            <div className="lg:col-span-5 space-y-6">
              
              <div>
                <div className="inline-flex items-center gap-2 bg-blue-500/10 text-blue-400 border border-blue-500/30 px-3 py-1 rounded-full text-xs font-bold uppercase tracking-wider mb-3">
                  <ShieldCheck className="w-3.5 h-3.5 text-blue-400" />
                  {t('auth.badge_gov', 'National Disaster Management Directive • SIH 2026')}
                </div>
                <h1 className="text-3xl sm:text-4xl font-black text-white tracking-tight leading-tight">
                  {t('auth.portal_heading', 'Disaster Command & Intelligence Operations Portal')}
                </h1>
                <p className="text-sm text-slate-400 mt-3 leading-relaxed">
                  {t('auth.portal_subtext', 'Unified mission-critical gateway providing authenticated early warning controls, ISRO Bhuvan GIS telemetry, and automated AI slope-failure threshold calibrations.')}
                </p>
              </div>

              {/* Live Command Network Telemetry Card */}
              <div className="bg-slate-900/80 border border-slate-800 rounded-2xl p-4 sm:p-5 shadow-xl backdrop-blur-sm">
                <div className="flex items-center justify-between pb-3 border-b border-slate-800 mb-3">
                  <span className="text-xs font-bold uppercase tracking-wider text-slate-400 flex items-center gap-1.5">
                    <Radio className="w-3.5 h-3.5 text-emerald-400 animate-pulse" />
                    {t('auth.telemetry_header', 'Active Mission Telemetry')}
                  </span>
                  <span className="text-[10px] font-mono bg-emerald-500/20 text-emerald-400 px-2 py-0.5 rounded font-bold">
                    NOMINAL
                  </span>
                </div>

                <div className="grid grid-cols-2 gap-3 text-xs">
                  <div className="bg-slate-950/70 p-3 rounded-xl border border-slate-800/80">
                    <span className="text-[10px] text-slate-500 font-medium block">Earth Observation</span>
                    <span className="text-white font-bold text-sm">INSAT-3DR + Sentinel-1</span>
                    <span className="text-[10px] text-emerald-400 block mt-0.5">● 4 Feeds Active</span>
                  </div>

                  <div className="bg-slate-950/70 p-3 rounded-xl border border-slate-800/80">
                    <span className="text-[10px] text-slate-500 font-medium block">Geotechnical Stations</span>
                    <span className="text-white font-bold text-sm">30+ Monitored</span>
                    <span className="text-[10px] text-blue-400 block mt-0.5">● Pan-India Corridors</span>
                  </div>

                  <div className="bg-slate-950/70 p-3 rounded-xl border border-slate-800/80">
                    <span className="text-[10px] text-slate-500 font-medium block">GSI Risk Engine</span>
                    <span className="text-white font-bold text-sm">Pore-Water API v2.4</span>
                    <span className="text-[10px] text-indigo-400 block mt-0.5">● Neural Model Sync</span>
                  </div>

                  <div className="bg-slate-950/70 p-3 rounded-xl border border-slate-800/80">
                    <span className="text-[10px] text-slate-500 font-medium block">Security Clearance</span>
                    <span className="text-white font-bold text-sm">NIC Gov Cloud</span>
                    <span className="text-[10px] text-amber-400 block mt-0.5">● 256-Bit TLS Audited</span>
                  </div>
                </div>
              </div>

              {/* Citizen Incident Fast-Reporting Bypass Box */}
              <div className="bg-gradient-to-r from-blue-900/30 to-indigo-900/30 border border-blue-500/30 rounded-2xl p-4 text-xs">
                <div className="flex items-start gap-3">
                  <div className="p-2 bg-blue-500/20 text-blue-400 rounded-xl shrink-0 mt-0.5">
                    <ShieldAlert className="w-5 h-5" />
                  </div>
                  <div>
                    <h4 className="font-bold text-white text-xs sm:text-sm">
                      {t('auth.citizen_notice_title', 'Citizen Fast Field Reporting Bypass')}
                    </h4>
                    <p className="text-slate-300 text-[11px] mt-1 leading-relaxed">
                      {t('auth.citizen_notice_desc', 'Witnessing active slope deformation, mud cracks, or highway rockfalls? Citizens do not need officer credentials to broadcast urgent warnings.')}
                    </p>
                    <button
                      onClick={() => toggleReportModal(true)}
                      className="mt-2.5 inline-flex items-center gap-1.5 text-blue-400 hover:text-blue-300 font-bold text-xs cursor-pointer group"
                    >
                      <span>{t('report.incident', 'Submit Emergency Incident Report')}</span>
                      <ArrowRight className="w-3.5 h-3.5 group-hover:translate-x-1 transition-transform" />
                    </button>
                  </div>
                </div>
              </div>

            </div>

            {/* Right Column: Authentication Card & Role Selector (7 cols) */}
            <div className="lg:col-span-7">
              <div className="bg-slate-900/90 border border-slate-800 rounded-3xl p-6 sm:p-8 shadow-2xl backdrop-blur-2xl relative">
                
                {/* Glowing top line accent */}
                <div className="absolute top-0 inset-x-0 h-1 bg-gradient-to-r from-blue-500 via-indigo-500 to-amber-500 rounded-t-3xl" />

                {/* Card Title & Instructions */}
                <div className="flex items-center justify-between pb-4 border-b border-slate-800/80 mb-5">
                  <div>
                    <div className="flex items-center gap-2">
                      <div className="w-8 h-8 rounded-xl bg-blue-600/20 text-blue-400 flex items-center justify-center font-bold">
                        <KeyRound className="w-4 h-4" />
                      </div>
                      <div>
                        <h2 className="text-lg sm:text-xl font-bold text-white">
                          {t('auth.login_title', 'Officer Authentication Terminal')}
                        </h2>
                        <p className="text-[11px] text-slate-400">
                          {t('auth.login_subtitle', 'Enter your government credentials or test with an authorized role')}
                        </p>
                      </div>
                    </div>
                  </div>

                  <button
                    onClick={() => setShowHelpModal(true)}
                    className="text-slate-400 hover:text-slate-200 p-1.5 rounded-lg hover:bg-slate-800 transition-colors cursor-pointer"
                    title="Security clearance assistance"
                  >
                    <HelpCircle className="w-4 h-4" />
                  </button>
                </div>

                {/* Role Preset Quick Switcher */}
                <div className="mb-5">
                  <div className="flex items-center justify-between mb-2">
                    <span className="text-[11px] font-bold text-slate-300 uppercase tracking-wider flex items-center gap-1">
                      <Sparkles className="w-3.5 h-3.5 text-amber-400" />
                      {t('auth.select_role', 'Select Authorized Officer Role Preset')}
                    </span>
                    <span className="text-[10px] text-slate-500 font-mono">1-Click Auto-Fill</span>
                  </div>

                  <div className="grid grid-cols-2 sm:grid-cols-4 gap-2">
                    {Object.entries(PRESET_USERS).map(([key, user]) => {
                      const isSelected = selectedPresetKey === key;
                      return (
                        <button
                          key={key}
                          type="button"
                          onClick={() => handleSelectPreset(key)}
                          className={clsx(
                            "flex flex-col text-left p-2.5 rounded-2xl border transition-all cursor-pointer relative group",
                            isSelected
                              ? "bg-blue-600/15 border-blue-500 text-white shadow-md shadow-blue-950"
                              : "bg-slate-950/60 border-slate-800 text-slate-400 hover:bg-slate-800/50 hover:text-slate-200"
                          )}
                        >
                          <div className="flex items-center justify-between mb-1.5">
                            <div className={clsx(
                              "w-6 h-6 rounded-lg bg-gradient-to-tr text-white text-[10px] font-black flex items-center justify-center shrink-0 shadow-xs",
                              user.avatarBg
                            )}>
                              {user.avatarInitials}
                            </div>
                            {isSelected && (
                              <CheckCircle2 className="w-3.5 h-3.5 text-blue-400" />
                            )}
                          </div>
                          <span className="text-xs font-bold text-white truncate leading-tight">
                            {user.name.split(' ')[0]} {user.name.split(' ')[1] || ''}
                          </span>
                          <span className="text-[10px] text-slate-400 font-medium truncate mt-0.5">
                            {user.role}
                          </span>
                        </button>
                      );
                    })}
                  </div>
                </div>

                {/* Selected Profile Badge Details */}
                {PRESET_USERS[selectedPresetKey] && (
                  <div className="bg-slate-950/90 border border-slate-800 rounded-xl p-3 mb-5 flex items-center justify-between text-xs">
                    <div className="flex items-center gap-2.5 min-w-0">
                      <div className={clsx(
                        "w-8 h-8 rounded-lg bg-gradient-to-tr text-white text-xs font-black flex items-center justify-center shrink-0",
                        PRESET_USERS[selectedPresetKey].avatarBg
                      )}>
                        {PRESET_USERS[selectedPresetKey].avatarInitials}
                      </div>
                      <div className="truncate">
                        <div className="flex items-center gap-1.5 truncate">
                          <span className="font-bold text-white truncate">{PRESET_USERS[selectedPresetKey].name}</span>
                          <span className="bg-blue-500/20 text-blue-400 text-[10px] font-bold px-1.5 py-0.2 rounded font-mono">
                            {PRESET_USERS[selectedPresetKey].badgeId}
                          </span>
                        </div>
                        <span className="text-[11px] text-slate-400 block truncate">
                          {PRESET_USERS[selectedPresetKey].organization}
                        </span>
                      </div>
                    </div>

                    <button
                      type="button"
                      onClick={() => handleQuickLogin(selectedPresetKey)}
                      className="px-2.5 py-1.5 bg-blue-600 hover:bg-blue-500 text-white font-bold rounded-lg text-xs shrink-0 ml-2 shadow-xs cursor-pointer transition-colors"
                      title="Instantly sign in with this officer profile"
                    >
                      Quick Login
                    </button>
                  </div>
                )}

                {/* Error Banner */}
                {errorMessage && (
                  <div className="mb-4 p-3 bg-red-500/15 border border-red-500/30 rounded-xl text-red-300 text-xs flex items-center gap-2 animate-in fade-in">
                    <AlertTriangle className="w-4 h-4 text-red-400 shrink-0" />
                    <span>{errorMessage}</span>
                  </div>
                )}

                {/* Success Banner */}
                {successMessage && (
                  <div className="mb-4 p-3 bg-emerald-500/15 border border-emerald-500/30 rounded-xl text-emerald-300 text-xs flex items-center gap-2 animate-in fade-in">
                    <CheckCircle2 className="w-4 h-4 text-emerald-400 shrink-0" />
                    <span>{successMessage}</span>
                  </div>
                )}

                {/* Form */}
                <form onSubmit={handleLoginSubmit} className="space-y-4">
                  
                  {/* Email / Officer ID */}
                  <div>
                    <label className="block text-xs font-bold text-slate-300 mb-1.5">
                      {t('auth.officer_id', 'Officer Email Address or GOI Badge ID')}
                    </label>
                    <div className="relative">
                      <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none text-slate-500">
                        <Mail className="w-4 h-4" />
                      </div>
                      <input
                        type="text"
                        id="officer-identity"
                        autoComplete="username"
                        value={emailOrBadge}
                        onChange={(e) => setEmailOrBadge(e.target.value)}
                        placeholder="e.g. r.sharma@gsi.gov.in or GSI-GEO-441"
                        className="w-full bg-slate-950 border border-slate-800 rounded-xl pl-9 pr-3 py-2.5 text-xs text-white placeholder-slate-500 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-500 transition-all font-mono"
                        required
                      />
                    </div>
                  </div>

                  {/* Password / Access Key */}
                  <div>
                    <div className="flex items-center justify-between mb-1.5">
                      <label className="block text-xs font-bold text-slate-300">
                        {t('auth.password', 'Disaster Terminal Passcode / Key')}
                      </label>
                      <button
                        type="button"
                        onClick={() => setShowHelpModal(true)}
                        className="text-[11px] text-blue-400 hover:text-blue-300 transition-colors"
                      >
                        {t('auth.forgot_password', 'Forgot Key?')}
                      </button>
                    </div>
                    <div className="relative">
                      <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none text-slate-500">
                        <Lock className="w-4 h-4" />
                      </div>
                      <input
                        type={showPassword ? 'text' : 'password'}
                        id="officer-passcode"
                        autoComplete="current-password"
                        value={password}
                        onChange={(e) => setPassword(e.target.value)}
                        placeholder="••••••••••••"
                        className="w-full bg-slate-950 border border-slate-800 rounded-xl pl-9 pr-10 py-2.5 text-xs text-white placeholder-slate-500 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-500 transition-all font-mono"
                        required
                      />
                      <button
                        type="button"
                        onClick={() => setShowPassword(!showPassword)}
                        className="absolute inset-y-0 right-0 pr-3 flex items-center text-slate-500 hover:text-slate-300 cursor-pointer"
                        title={showPassword ? "Hide password" : "Show password"}
                      >
                        {showPassword ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                      </button>
                    </div>
                  </div>

                  {/* 2FA OTP Toggle & Input Field */}
                  <div className="bg-slate-950/70 border border-slate-800/80 rounded-xl p-3">
                    <div className="flex items-center justify-between">
                      <label 
                        htmlFor="toggle-2fa" 
                        className="text-xs font-semibold text-slate-300 flex items-center gap-2 cursor-pointer"
                      >
                        <ShieldCheck className="w-4 h-4 text-emerald-400" />
                        <span>{t('auth.require_2fa', 'Two-Factor Authentication (2FA OTP)')}</span>
                      </label>
                      <input
                        id="toggle-2fa"
                        type="checkbox"
                        checked={enable2FA}
                        onChange={(e) => setEnable2FA(e.target.checked)}
                        className="w-4 h-4 rounded text-blue-600 bg-slate-900 border-slate-700 focus:ring-blue-500 cursor-pointer"
                      />
                    </div>

                    {enable2FA && (
                      <div className="mt-3 pt-3 border-t border-slate-800/80 animate-in fade-in">
                        <div className="flex items-center justify-between mb-1.5">
                          <span className="text-[11px] text-slate-400">
                            {t('auth.otp_label', 'Enter 6-digit Disaster Token (SMS / NIC Auth):')}
                          </span>
                          <span className="text-[10px] font-mono text-emerald-400 font-bold bg-emerald-500/10 px-1.5 py-0.5 rounded">
                            Demo OTP: 849201
                          </span>
                        </div>
                        <input
                          type="text"
                          maxLength={6}
                          value={otpCode}
                          onChange={(e) => setOtpCode(e.target.value)}
                          placeholder="849201"
                          className="w-full bg-slate-900 border border-slate-800 rounded-lg px-3 py-2 text-center text-sm font-mono tracking-widest text-emerald-400 font-bold focus:outline-none focus:ring-2 focus:ring-emerald-500"
                        />
                      </div>
                    )}
                  </div>

                  {/* Remember Session Checkbox */}
                  <div className="flex items-center justify-between text-xs">
                    <label className="flex items-center gap-2 text-slate-400 cursor-pointer">
                      <input
                        type="checkbox"
                        checked={rememberMe}
                        onChange={(e) => setRememberMe(e.target.checked)}
                        className="w-3.5 h-3.5 rounded text-blue-600 bg-slate-950 border-slate-800 focus:ring-blue-500"
                      />
                      <span>{t('auth.remember_me', 'Remember credential token on this terminal')}</span>
                    </label>
                  </div>

                  {/* Primary Submit Button */}
                  <button
                    type="submit"
                    disabled={isLoading}
                    className="w-full bg-ner-blue hover:bg-blue-600 text-white font-bold py-3 px-4 rounded-xl text-sm flex items-center justify-center gap-2 shadow-lg shadow-blue-900/30 cursor-pointer transition-all disabled:opacity-50 disabled:cursor-not-allowed hover:scale-[1.01]"
                  >
                    {isLoading ? (
                      <>
                        <div className="w-4 h-4 border-2 border-white/20 border-t-white rounded-full animate-spin" />
                        <span>{t('auth.verifying', 'Authenticating GOI Clearance...')}</span>
                      </>
                    ) : (
                      <>
                        <ShieldCheck className="w-4 h-4 text-blue-200" />
                        <span>{t('auth.sign_in_btn', 'Authenticate & Enter Command Center')}</span>
                        <ArrowRight className="w-4 h-4" />
                      </>
                    )}
                  </button>

                  {/* Divider */}
                  <div className="relative my-4">
                    <div className="absolute inset-0 flex items-center">
                      <div className="w-full border-t border-slate-800" />
                    </div>
                    <div className="relative flex justify-center text-[10px] uppercase font-bold tracking-wider">
                      <span className="bg-slate-900 px-2 text-slate-500">
                        {t('auth.or_sso', 'National Single Sign-On')}
                      </span>
                    </div>
                  </div>

                  {/* Jan Parichay (National MeriPehchaan SSO) Button */}
                  <button
                    type="button"
                    onClick={handleJanParichaySSO}
                    disabled={isLoading}
                    className="w-full bg-slate-950 hover:bg-slate-800 text-slate-200 font-semibold py-2.5 px-4 rounded-xl text-xs flex items-center justify-center gap-2.5 border border-slate-800 transition-all cursor-pointer hover:border-slate-700"
                  >
                    <div className="w-4 h-4 rounded-full bg-amber-500/20 text-amber-400 flex items-center justify-center text-[9px] font-black shrink-0">
                      🇮🇳
                    </div>
                    <span>{t('auth.sso_btn', 'Sign in with Jan Parichay / MeriPehchaan (GOI SSO)')}</span>
                  </button>

                  {/* Guest / Public Map Access */}
                  <div className="pt-2 text-center">
                    <button
                      type="button"
                      onClick={() => handleQuickLogin('citizen')}
                      className="text-xs text-slate-400 hover:text-blue-400 font-medium inline-flex items-center gap-1 transition-colors cursor-pointer"
                    >
                      <span>{t('auth.guest_access', 'Enter as Citizen Observer (Guest Mode) →')}</span>
                    </button>
                  </div>

                </form>

              </div>
            </div>

          </div>
        )}

      </main>

      {/* Footer */}
      <footer className="border-t border-slate-900 bg-slate-950 px-4 py-5 text-center text-xs text-slate-500 relative z-10">
        <div className="max-w-7xl mx-auto flex flex-col sm:flex-row items-center justify-between gap-3">
          <p className="text-[11px]">
            {t('app.prototype', 'Smart India Hackathon 2026 Prototype • GSI & NDMA Alignment')}
          </p>
          <div className="flex items-center gap-4 text-[10px] font-mono text-slate-400">
            <span>256-BIT AES ENCRYPTED</span>
            <span>•</span>
            <span>CERT-IN AUDITED</span>
            <span>•</span>
            <span>NIC DISASTER CLOUD</span>
          </div>
        </div>
      </footer>

      {/* Emergency Help / Passcode Recovery Modal */}
      {showHelpModal && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/80 backdrop-blur-xs animate-in fade-in">
          <div className="bg-slate-900 border border-slate-800 rounded-2xl max-w-md w-full p-6 text-slate-200 shadow-2xl">
            <div className="flex items-center justify-between mb-4 pb-2 border-b border-slate-800">
              <div className="flex items-center gap-2 text-blue-400 font-bold text-sm">
                <HelpCircle className="w-4 h-4" />
                <span>Officer Access Support & Recovery</span>
              </div>
              <button
                onClick={() => setShowHelpModal(false)}
                className="text-slate-400 hover:text-white text-lg font-bold px-2 py-0.5 rounded cursor-pointer"
              >
                &times;
              </button>
            </div>

            <p className="text-xs text-slate-300 leading-relaxed mb-4">
              Access to BHARAT-LENS is restricted to authorized field scientists, incident commanders, and disaster management executives.
            </p>

            <div className="bg-slate-950 p-3.5 rounded-xl border border-slate-800 text-xs space-y-2 mb-4">
              <div className="flex items-center justify-between">
                <span className="text-slate-400">National Emergency Operations:</span>
                <span className="font-mono text-emerald-400 font-bold">Toll Free: 1070 / 1078</span>
              </div>
              <div className="flex items-center justify-between">
                <span className="text-slate-400">GSI Geohazard Support:</span>
                <span className="font-mono text-blue-400 font-bold">helpdesk@gsi.gov.in</span>
              </div>
              <div className="flex items-center justify-between">
                <span className="text-slate-400">NIC Disaster SSO Desk:</span>
                <span className="font-mono text-amber-400 font-bold">+91 11 2430 5000</span>
              </div>
            </div>

            <div className="text-[11px] text-slate-400 mb-5">
              Tip for evaluation: Click any of the 4 officer role presets above (Dr. Rajeshwar Sharma, Dr. Sunita Deshmukh, etc.) to immediately test the system with verified credentials.
            </div>

            <button
              onClick={() => setShowHelpModal(false)}
              className="w-full bg-blue-600 hover:bg-blue-500 text-white font-bold py-2 rounded-xl text-xs cursor-pointer transition-colors"
            >
              Understood
            </button>
          </div>
        </div>
      )}

    </div>
  );
}
