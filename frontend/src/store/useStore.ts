import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import { initialAlerts, initialReports } from '../data/mockData';
import type { Alert, FieldReport, RegionZone } from '../data/mockData';
import type { SupportedLanguage } from '../i18n/translations';
import { soundService } from '../services/soundService';

export interface SavedPrediction {
  id: string;
  timestamp: string;
  location: string;
  region?: string;
  rainfall: number;
  soilMoisture: number;
  slope: number;
  elevation: number;
  score: number;
  level: 'Critical' | 'High' | 'Moderate' | 'Low';
  advisory: string;
}

export type OfficerRole = 'NDMA Officer' | 'GSI Geoscientist' | 'Incident Commander' | 'Community Observer';

export interface UserProfile {
  id: string;
  name: string;
  email: string;
  badgeId: string;
  role: OfficerRole;
  organization: string;
  clearanceLevel: string;
  assignedRegion: RegionZone | 'All India';
  phone?: string;
  avatarInitials: string;
  avatarBg: string;
}

export const PRESET_USERS: Record<string, UserProfile> = {
  gsi: {
    id: 'USR-GSI-441',
    name: 'Dr. Rajeshwar Sharma',
    email: 'r.sharma@gsi.gov.in',
    badgeId: 'GSI-GEO-441',
    role: 'GSI Geoscientist',
    organization: 'Geological Survey of India (GSI) - Northern Region',
    clearanceLevel: 'Scientific Clearance Level 4',
    assignedRegion: 'Western Himalayas',
    phone: '+91 98450 12044',
    avatarInitials: 'RS',
    avatarBg: 'from-emerald-600 to-teal-700'
  },
  ndma: {
    id: 'USR-NDMA-092',
    name: 'Dr. Sunita Deshmukh',
    email: 's.deshmukh@ndma.gov.in',
    badgeId: 'NDMA-HQ-092',
    role: 'NDMA Officer',
    organization: 'National Disaster Management Authority (Apex Command)',
    clearanceLevel: 'Apex Clearance Level 5',
    assignedRegion: 'All India',
    phone: '+91 91234 56789',
    avatarInitials: 'SD',
    avatarBg: 'from-blue-600 to-indigo-700'
  },
  sdrf: {
    id: 'USR-SDRF-108',
    name: 'Col. Devendra Rathore',
    email: 'd.rathore@sdrf.uk.gov.in',
    badgeId: 'SDRF-CMD-108',
    role: 'Incident Commander',
    organization: 'State Disaster Response Force - Hill Sector Brigade',
    clearanceLevel: 'Tactical Clearance Level 4',
    assignedRegion: 'Western Himalayas',
    phone: '+91 94120 77812',
    avatarInitials: 'DR',
    avatarBg: 'from-amber-600 to-orange-700'
  },
  citizen: {
    id: 'USR-VOL-882',
    name: 'Pema Tsering',
    email: 'pema.tsering@disaster-sentinel.in',
    badgeId: 'VOL-NE-882',
    role: 'Community Observer',
    organization: 'Himalayan Mountain Community Sentinel Network',
    clearanceLevel: 'Field Observer Level 1',
    assignedRegion: 'North-East',
    phone: '+91 97740 33190',
    avatarInitials: 'PT',
    avatarBg: 'from-rose-600 to-pink-700'
  }
};

interface AppState {
  isOffline: boolean;
  language: SupportedLanguage;
  emergencyAudioEnabled: boolean;
  selectedRegion: RegionZone | 'All India';
  alerts: Alert[];
  reports: FieldReport[];
  pendingSyncCount: number;
  isReportModalOpen: boolean;
  savedPredictions: SavedPrediction[];
  currentUser: UserProfile | null;
  isAuthenticated: boolean;

  // Actions
  setLanguage: (lang: SupportedLanguage) => void;
  toggleEmergencyAudio: () => void;
  setSelectedRegion: (region: RegionZone | 'All India') => void;
  toggleOffline: () => void;
  toggleReportModal: (isOpen: boolean) => void;
  addReport: (report: Omit<FieldReport, 'id' | 'status' | 'time'>) => void;
  markAlertReviewed: (id: string) => void;
  savePrediction: (pred: Omit<SavedPrediction, 'id' | 'timestamp'>) => void;
  deletePrediction: (id: string) => void;
  syncOfflineQueue: () => void;
  login: (user: UserProfile) => void;
  logout: () => void;
}

export const useStore = create<AppState>()(
  persist(
    (set, get) => ({
      isOffline: false,
      language: 'en',
      emergencyAudioEnabled: false,
      selectedRegion: 'All India',
      alerts: initialAlerts,
      reports: initialReports,
      pendingSyncCount: 0,
      isReportModalOpen: false,
      currentUser: null,
      isAuthenticated: false,
      savedPredictions: [
        {
          id: 'PRED-INIT-001',
          timestamp: '12 Oct 2026, 14:30',
          location: 'Wayanad (Chooralmala), Kerala',
          region: 'Western Ghats',
          rainfall: 210,
          soilMoisture: 88,
          slope: 42,
          elevation: 780,
          score: 89,
          level: 'Critical',
          advisory: 'CRITICAL EVACUATION ADVISORY: Regolith pore-water threshold breached on upper riverine slopes.'
        },
        {
          id: 'PRED-INIT-002',
          timestamp: '12 Oct 2026, 11:15',
          location: 'Joshimath (Sunil Ward), Uttarakhand',
          region: 'Western Himalayas',
          rainfall: 145,
          soilMoisture: 78,
          slope: 38,
          elevation: 1890,
          score: 82,
          level: 'Critical',
          advisory: 'HIGH HAZARD: Structural ground subsidence coupled with monsoon seepage along NH-07.'
        }
      ],

      setLanguage: (lang) => set({ language: lang }),

      login: (user) => {
        soundService.playSuccessChime();
        set({ currentUser: user, isAuthenticated: true });
      },

      logout: () => {
        soundService.playSuccessChime();
        set({ currentUser: null, isAuthenticated: false });
      },

      toggleEmergencyAudio: () => {
        const next = !get().emergencyAudioEnabled;
        set({ emergencyAudioEnabled: next });
        if (next) {
          soundService.playEmergencyAlert();
        }
      },

      setSelectedRegion: (region) => set({ selectedRegion: region }),

      toggleReportModal: (isOpen) => set({ isReportModalOpen: isOpen }),

      toggleOffline: () => {
        const currentlyOffline = get().isOffline;
        if (currentlyOffline) {
          // Going online: automatically sync pending reports
          get().syncOfflineQueue();
        }
        set({ isOffline: !currentlyOffline });
      },

      syncOfflineQueue: () => {
        const { reports, pendingSyncCount } = get();
        if (pendingSyncCount > 0) {
          const updatedReports = reports.map(r => 
            r.status === 'Pending' ? { ...r, status: 'Verified' as const } : r
          );
          soundService.playSuccessChime();
          set({ 
            reports: updatedReports, 
            pendingSyncCount: 0,
            isOffline: false 
          });
        } else {
          set({ isOffline: false });
        }
      },

      addReport: (report) => {
        const state = get();
        const newId = `RPT-00${state.reports.length + 1}`;
        const timeStr = new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });

        const newReport: FieldReport = {
          ...report,
          id: newId,
          status: state.isOffline ? 'Pending' : 'Verified',
          time: timeStr
        };

        soundService.playSuccessChime();

        if (state.isOffline) {
          set({
            reports: [newReport, ...state.reports],
            pendingSyncCount: state.pendingSyncCount + 1
          });
        } else {
          set({
            reports: [newReport, ...state.reports]
          });
        }
      },

      markAlertReviewed: (id) => {
        soundService.playSuccessChime();
        set((state) => ({
          alerts: state.alerts.map(a => a.id === id ? { ...a, isReviewed: true } : a)
        }));
      },

      savePrediction: (pred) => {
        const id = `PRED-${Date.now().toString().slice(-6)}`;
        const timestamp = new Date().toLocaleString([], {
          day: '2-digit',
          month: 'short',
          year: 'numeric',
          hour: '2-digit',
          minute: '2-digit'
        });
        soundService.playSuccessChime();
        set((state) => ({
          savedPredictions: [{ ...pred, id, timestamp }, ...state.savedPredictions]
        }));
      },

      deletePrediction: (id) => {
        set((state) => ({
          savedPredictions: state.savedPredictions.filter(p => p.id !== id)
        }));
      }
    }),
    {
      name: 'bharat-lens-storage',
      partialize: (state) => ({
        language: state.language,
        alerts: state.alerts,
        reports: state.reports,
        savedPredictions: state.savedPredictions,
        emergencyAudioEnabled: state.emergencyAudioEnabled,
        selectedRegion: state.selectedRegion,
        currentUser: state.currentUser,
        isAuthenticated: state.isAuthenticated
      })
    }
  )
);
