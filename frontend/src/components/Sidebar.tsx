import React from 'react';
import { NavLink } from 'react-router-dom';
import { 
  LayoutDashboard, Map, Bell, ClipboardList, BarChart3, Info, 
  BrainCircuit, ShieldCheck, LogOut 
} from 'lucide-react';
import clsx from 'clsx';
import { useTranslation } from '../i18n/useTranslation';
import { useStore } from '../store/useStore';

interface SidebarProps {
  isOpen: boolean;
  setIsOpen: (isOpen: boolean) => void;
}

export function Sidebar({ isOpen, setIsOpen }: SidebarProps) {
  const { t } = useTranslation();
  const { currentUser, isAuthenticated, logout } = useStore();

  const navItems = [
    { to: '/', icon: LayoutDashboard, label: t('nav.dashboard', 'Dashboard') },
    { to: '/risk-map', icon: Map, label: t('nav.map', 'Pan-India GIS Map') },
    { to: '/ai-prediction', icon: BrainCircuit, label: t('nav.prediction', 'AI Risk Prediction') },
    { to: '/alerts', icon: Bell, label: t('nav.alerts', 'Early Warnings & Alerts') },
    { to: '/reports', icon: ClipboardList, label: t('nav.reports', 'Field Incident Reports') },
    { to: '/analytics', icon: BarChart3, label: t('nav.analytics', 'Geomorphic Analytics') },
    { to: '/about', icon: Info, label: t('nav.architecture', 'System Architecture') },
    { 
      to: '/login', 
      icon: ShieldCheck, 
      label: isAuthenticated && currentUser ? t('nav.profile', 'Officer Command Portal') : t('nav.login', 'Officer Sign In') 
    },
  ];

  return (
    <>
      {/* Mobile overlay */}
      {isOpen && (
        <div 
          className="fixed inset-0 bg-black/60 z-40 lg:hidden backdrop-blur-xs"
          onClick={() => setIsOpen(false)}
        />
      )}

      {/* Sidebar */}
      <aside
        className={clsx(
          "fixed lg:static inset-y-0 left-0 z-50 w-64 bg-slate-950 text-white transition-transform duration-300 ease-in-out flex flex-col border-r border-slate-800/80",
          isOpen ? "translate-x-0" : "-translate-x-full lg:translate-x-0"
        )}
      >
        {/* Brand Banner */}
        <div className="p-5 border-b border-slate-800/70">
          <div className="flex items-center gap-2.5">
            <div className="w-9 h-9 rounded-xl bg-gradient-to-tr from-blue-600 to-indigo-500 text-white flex items-center justify-center font-black text-base shadow-md">
              🇮🇳
            </div>
            <div>
              <h1 className="text-lg font-black tracking-tight text-white leading-tight">
                {t('app.title', 'BHARAT-LENS')}
              </h1>
              <span className="text-[10px] font-bold text-blue-400 block tracking-wider uppercase">
                {t('app.subtitle', 'National Disaster System')}
              </span>
            </div>
          </div>
          <p className="text-[10px] text-slate-400 mt-2 font-medium">
            {t('app.prototype', 'Smart India Hackathon 2026 Prototype • GSI & NDMA Alignment')}
          </p>
        </div>

        {/* Navigation */}
        <nav className="flex-1 px-3 space-y-1 mt-4 overflow-y-auto">
          {navItems.map((item) => (
            <NavLink
              key={item.to}
              to={item.to}
              onClick={() => setIsOpen(false)}
              className={({ isActive }) =>
                clsx(
                  "flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-xs font-semibold transition-all",
                  isActive
                    ? "bg-ner-blue text-white shadow-md shadow-blue-900/30 font-bold"
                    : "text-slate-400 hover:bg-white/5 hover:text-white"
                )
              }
            >
              <item.icon className="w-4 h-4 shrink-0" />
              <span>{item.label}</span>
            </NavLink>
          ))}
        </nav>

        {/* Officer Session Widget */}
        <div className="p-3 border-t border-slate-800/80 bg-slate-900/40">
          {isAuthenticated && currentUser ? (
            <div className="flex items-center gap-2.5 p-2 rounded-xl bg-slate-900/90 border border-slate-800">
              <div className={clsx(
                "w-8 h-8 rounded-lg bg-gradient-to-tr text-white text-xs font-black flex items-center justify-center shrink-0 shadow-xs",
                currentUser.avatarBg || "from-blue-600 to-indigo-700"
              )}>
                {currentUser.avatarInitials}
              </div>
              <div className="flex-1 min-w-0">
                <p className="text-xs font-bold text-white truncate">{currentUser.name}</p>
                <p className="text-[10px] text-emerald-400 font-medium truncate flex items-center gap-1">
                  <span className="w-1.5 h-1.5 rounded-full bg-emerald-400 animate-pulse"></span>
                  {currentUser.role}
                </p>
              </div>
              <button
                onClick={() => logout()}
                title={t('auth.sign_out', 'Sign Out')}
                className="text-slate-400 hover:text-red-400 p-1.5 rounded-lg hover:bg-white/5 transition-colors cursor-pointer"
              >
                <LogOut className="w-3.5 h-3.5" />
              </button>
            </div>
          ) : (
            <NavLink
              to="/login"
              onClick={() => setIsOpen(false)}
              className="flex items-center justify-between p-2.5 rounded-xl bg-blue-600/10 border border-blue-500/20 text-blue-400 hover:bg-blue-600/20 transition-all text-xs font-semibold group"
            >
              <div className="flex items-center gap-2">
                <ShieldCheck className="w-4 h-4 text-blue-400 group-hover:scale-110 transition-transform" />
                <span>{t('auth.officer_login', 'Officer Portal')}</span>
              </div>
              <span className="text-[9px] bg-blue-500/20 text-blue-300 px-1.5 py-0.5 rounded font-mono font-bold">LOGIN</span>
            </NavLink>
          )}
        </div>

        {/* System & API Status Footer */}
        <div className="p-4 border-t border-slate-800/80">
          <div className="bg-slate-900/80 border border-slate-800 rounded-xl p-3 space-y-2 text-[11px]">
            <div className="flex items-center justify-between">
              <span className="text-slate-400">Google Maps API:</span>
              <span className="text-emerald-400 font-bold flex items-center gap-1">
                <span className="w-1.5 h-1.5 rounded-full bg-emerald-400 animate-pulse"></span>
                {t('common.integrated', 'Integrated')}
              </span>
            </div>
            <div className="flex items-center justify-between">
              <span className="text-slate-400">OpenWeatherMap:</span>
              <span className="text-blue-400 font-bold flex items-center gap-1">
                <span className="w-1.5 h-1.5 rounded-full bg-blue-400 animate-pulse"></span>
                {t('common.live_telemetry', 'Live Telemetry')}
              </span>
            </div>
            <div className="flex items-center justify-between">
              <span className="text-slate-400">{t('common.pan_india_stations', 'Pan-India Stations:')}</span>
              <span className="text-amber-400 font-bold">{t('common.monitored', '30+ Monitored')}</span>
            </div>
          </div>
        </div>

      </aside>
    </>
  );
}
