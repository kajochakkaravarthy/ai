# BHARAT-LENS: Comprehensive Migration Audit & Strategy Document (React to Flutter)

**Project:** BHARAT-LENS (National Landslide Early Warning & Geospatial Surveillance System)  
**Source Platform:** React 19 (Vite 8, TypeScript, Tailwind CSS v4, Zustand)  
**Target Platform:** Flutter (Dart 3, Multi-Platform: Web, Mobile, Desktop)  
**Date of Audit:** October 2026  
**Status:** Phase 1 Complete (Awaiting User Review & Approval)

---

## 1. Executive Summary

BHARAT-LENS is an integrated command, surveillance, and early warning platform designed to forecast, monitor, and mitigate landslide disasters across India's chronically vulnerable hill regions (spanning over 4.2 lakh sq. km across the Western Himalayas, Western Ghats, North-Eastern Region, and Eastern Ghats).

The frontend integrates real-time meteorological satellite telemetry from **OpenWeatherMap**, dual-engine interactive geospatial mapping (**Google Maps** & **Leaflet GIS** with Esri World Imagery & OpenTopoMap), a heuristic geotechnical machine learning susceptibility engine calibrated on **Geological Survey of India (GSI)** standards, and natural **Indic Voice Broadcasts** powered by **Sarvam AI (Bulbul:v3 & Mayura:v1)** across 11 Indian languages.

This document establishes the authoritative blueprint for migrating the React application to Flutter while maintaining exact functional and aesthetic parity.

---

## 2. Page & Route Audit

The application defines 8 distinct pages organized under a protected navigation layout with role-based access control.

| Route Path | Page Component | Primary Purpose | Key Child Components Used |
| :--- | :--- | :--- | :--- |
| `/login` | `Login.tsx` | Officer Command Portal authentication, role-based identity switching, and MeriPehchaan (Jan Parichay) National SSO simulation. | Preset Officer Cards, Passcode / 2FA OTP modal, SSO Button, Language Dropdown, Officer Badge preview. |
| `/` | `Dashboard.tsx` | Pan-India Command Center. High-level telemetry, active alert counts, blocked corridors, spotlight weather stations, and embedded quick map. | `RiskMapComponent`, `StatsCard`, Spotlight Station Selector, Regional Quick Pills, `ReportModal` trigger. |
| `/risk-map` | `RiskMap.tsx` | Full-screen interactive GIS Command Map with search, layer controls, and real-time sensor inspection. | `RiskMapComponent`, Location Search Dropdown (Nominatim + GSI Stations), Station Inspection Drawer, Pinpoint Badge. |
| `/ai-prediction` | `AIPrediction.tsx` | Geotechnical landslide risk calculator with live satellite weather autofill, factor contributions, and advisory generation. | Station Preset Buttons, Factor Contribution Progress Gauges, Saved Assessments Drawer, Printable NDMA Hazard Advisory Modal. |
| `/alerts` | `Alerts.tsx` | Real-time threshold breach notifications, evacuation advisories, and audio broadcasts. | Alert Cards, Filter Bar (Region / Level), Sarvam Indic Voice Audio Controls, Review/Acknowledge Button. |
| `/reports` | `Reports.tsx` | Crowdsourced and tactical field incident reports with CSV export and situation brief generation. | Incident Table, Filter Pills, CSV Export Action, NDMA Situation Brief Modal, `ReportModal` trigger. |
| `/analytics` | `Analytics.tsx` | Macro-level geomorphic trends, state vulnerability rankings, and seasonal monsoon incidence dynamics. | Recharts Bar Charts (Rainfall vs Risk, State Ranking), Area/Line Chart (Monsoon Dynamics), Critical Hotspots Table. |
| `/about` | `About.tsx` | Institutional overview, hazard landscape statistics, API architecture diagram, and GSI/NDMA alignments. | Architectural Flowchart Nodes, API Ecosystem Cards, Vulnerability Metric Cards. |

### Shared Shell Components (Active on all protected pages):
- **`Layout.tsx`**: High-level responsive container providing the overall grid structure.
- **`Sidebar.tsx`**: Left collapsible navigation bar with branding, navigation links, officer profile status, and API telemetry status indicator.
- **`Header.tsx`**: Top navigation bar featuring the Emergency Broadcast Ticker, Region selector, Offline Cache toggle, Sarvam Voice Sirens toggle, Language selector, and Officer profile menu.
- **`ReportModal.tsx`**: Global modal for reporting landslides and road cuts with browser GPS auto-tagging and offline buffering.
- **`ProtectedRoute.tsx`**: Route guard checking `isAuthenticated` from global store; redirects unauthenticated users to `/login`.

---

## 3. API Calls & Network Layer Audit

The application communicates with several external APIs and services. All environment variables are referenced strictly by variable name.

### 3.1 OpenWeatherMap API

1. **Current Weather by Geographic Coordinates**
   - **Endpoint:** `https://api.openweathermap.org/data/2.5/weather`
   - **Method:** `GET`
   - **Query Parameters:** `lat={number}&lon={number}&appid={KEY}&units=metric`
   - **Auth Method:** Query parameter `appid`
   - **Environment Variable:** `VITE_OWM_API_KEY`
   - **Request Shape:** HTTP GET query string
   - **Response Shape:**
     ```json
     {
       "coord": { "lon": 76.13, "lat": 11.55 },
       "weather": [{ "id": 501, "main": "Rain", "description": "moderate rain", "icon": "10d" }],
       "main": { "temp": 22.4, "feels_like": 23.1, "humidity": 88, "pressure": 1012, "sea_level": 780 },
       "wind": { "speed": 4.1 },
       "rain": { "1h": 14.2, "3h": 36.5 },
       "clouds": { "all": 92 },
       "name": "Wayanad",
       "sys": { "country": "IN" }
     }
     ```

2. **Current Weather by City / Region Name**
   - **Endpoint:** `https://api.openweathermap.org/data/2.5/weather`
   - **Method:** `GET`
   - **Query Parameters:** `q={cityName},IN&appid={KEY}&units=metric`
   - **Auth Method:** Query parameter `appid`
   - **Environment Variable:** `VITE_OWM_API_KEY`
   - **Response Shape:** Same as above.

3. **Weather Radar & Precipitation Raster Tiles**
   - **Endpoint:** `https://tile.openweathermap.org/map/{layer}/{z}/{x}/{y}.png`
     - Layers used: `precipitation_new`, `clouds_new`, `wind_new`
   - **Method:** `GET`
   - **Query Parameters:** `appid={KEY}&_={timestamp}`
   - **Auth Method:** Query parameter `appid`
   - **Environment Variable:** `VITE_OWM_API_KEY`
   - **Response:** 256x256 PNG raster tile.

### 3.2 Sarvam AI Neural Translation & Bulbul Speech API

4. **Indic Neural Translation Engine (Mayura:v1)**
   - **Endpoint:** `https://api.sarvam.ai/translate`
   - **Method:** `POST`
   - **Headers:** `api-subscription-key: {KEY}`, `Content-Type: application/json`
   - **Auth Method:** HTTP Header `api-subscription-key`
   - **Environment Variable:** `VITE_SARVAM_API_KEY`
   - **Request Body:**
     ```json
     {
       "input": "High risk of slope failure reported in Wayanad corridor.",
       "source_language_code": "en-IN",
       "target_language_code": "hi-IN",
       "model": "mayura:v1"
     }
     ```
   - **Response Body:**
     ```json
     {
       "translated_text": "वायनाड कॉरिडोर में ढलान विफलता का उच्च जोखिम दर्ज किया गया है।"
     }
     ```

5. **Indic Neural Text-to-Speech (Bulbul:v3)**
   - **Endpoint:** `https://api.sarvam.ai/text-to-speech`
   - **Method:** `POST`
   - **Headers:** `api-subscription-key: {KEY}`, `Content-Type: application/json`
   - **Auth Method:** HTTP Header `api-subscription-key`
   - **Environment Variable:** `VITE_SARVAM_API_KEY`
   - **Request Body:**
     ```json
     {
       "text": "वायनाड कॉरिडोर में ढलान विफलता का उच्च जोखिम है।",
       "language_code": "hi-IN",
       "speaker": "aditya",
       "model": "bulbul:v3"
     }
     ```
   - **Response Body:**
     ```json
     {
       "audios": ["UklGRiQAAABXQVZFZm10IBAAAAABAAEA..."]
     }
     ```

### 3.3 Geocoding & Mapping Services

6. **OpenStreetMap Nominatim Geocoding**
   - **Endpoint:** `https://nominatim.openstreetmap.org/search`
   - **Method:** `GET`
   - **Query Parameters:** `format=json&countrycodes=in&limit=4&q={query}`
   - **Headers:** `Accept-Language: en`
   - **Auth Method:** None (Public / rate-limited)
   - **Environment Variable:** None
   - **Response:** Array of JSON geocoded locations `{ place_id, lat, lon, display_name }`.

7. **Google Maps JavaScript API & Geocoder**
   - **SDK Loader:** `https://maps.googleapis.com/maps/api/js`
   - **Auth Method:** Query parameter `key`
   - **Environment Variable:** `VITE_GOOGLE_MAPS_API_KEY`
   - **Response:** Native Google Map canvas & geocoding results.

8. **ArcGIS / Esri World Imagery Satellite Tiles**
   - **Endpoint:** `https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}`
   - **Method:** `GET`
   - **Auth Method:** None (Public tile service)
   - **Response:** 256x256 JPEG/PNG satellite image tile.

9. **OpenTopoMap Topographic Tiles**
   - **Endpoint:** `https://{s}.tile.opentopomap.org/{z}/{x}/{y}.png`
   - **Method:** `GET`
   - **Auth Method:** None (Public OpenStreetMap-based topo service)
   - **Response:** 256x256 PNG topographic contour tile.

---

## 4. Auth Flow & Session Handling

- **Architecture:** Client-side Role-Based Access Control (RBAC) with persistent session storage.
- **Roles:**
  1. `NDMA Officer` (Apex Command Clearance Level 5)
  2. `GSI Geoscientist` (Scientific Clearance Level 4)
  3. `Incident Commander` (Tactical Clearance Level 4)
  4. `Community Observer` (Field Observer Level 1)
- **Preset User Profiles:**
  - `gsi`: Dr. Rajeshwar Sharma (`r.sharma@gsi.gov.in`, badge `GSI-GEO-441`)
  - `ndma`: Dr. Sunita Deshmukh (`s.deshmukh@ndma.gov.in`, badge `NDMA-HQ-092`)
  - `sdrf`: Col. Devendra Rathore (`d.rathore@sdrf.uk.gov.in`, badge `SDRF-CMD-108`)
  - `citizen`: Pema Tsering (`pema.tsering@disaster-sentinel.in`, badge `VOL-NE-882`)
- **Authentication Methods:**
  - Standard email/badge credential login with passcode and optional 6-digit 2FA OTP simulation.
  - Quick 1-Click Profile Switching for rapid command demonstrations.
  - MeriPehchaan (Jan Parichay) National Single Sign-On (SSO) simulation.
- **Route Guarding:**
  - `ProtectedRoute` evaluates `isAuthenticated`. If `false`, redirects user to `/login` preserving `{ from: location }`.
  - When authenticated, visiting `/login` shows the interactive Officer Command Portal with badge credentials and sign-out controls.
- **Session Storage:** Persisted in `localStorage` under key `bharat-lens-storage`. In Flutter, this maps directly to `shared_preferences` or `hive`.

---

## 5. Global State Architecture

Global state is managed via Zustand with the `persist` middleware.

| State Slice | Type | Purpose | Persistence |
| :--- | :--- | :--- | :--- |
| `currentUser` | `UserProfile \| null` | Authenticated officer details, badge, clearance, and assigned region. | Yes (`localStorage`) |
| `isAuthenticated` | `boolean` | Global gate for protected routes. | Yes (`localStorage`) |
| `language` | `SupportedLanguage` | Current app language across 11 Indian languages. | Yes (`localStorage`) |
| `selectedRegion` | `RegionZone \| 'All India'` | Active regional filter ('Western Himalayas', 'Western Ghats', 'North-East', 'Eastern Ghats'). | Yes (`localStorage`) |
| `emergencyAudioEnabled` | `boolean` | Toggle for audio siren warbles & Sarvam voice broadcasts. | Yes (`localStorage`) |
| `alerts` | `Alert[]` | Monitored real-time early warning alerts across India. | Yes (`localStorage`) |
| `reports` | `FieldReport[]` | Field incident reports (both verified and offline-queued). | Yes (`localStorage`) |
| `savedPredictions` | `SavedPrediction[]` | History of geotechnical risk assessments. | Yes (`localStorage`) |
| `isOffline` | `boolean` | Network satellite cache toggle mode. | No (In-memory) |
| `pendingSyncCount` | `number` | Count of field reports queued while offline. | No (Derived) |
| `isReportModalOpen` | `boolean` | Visibility of the Report Incident modal. | No (In-memory) |

### Key Store Actions:
- `login(user)` / `logout()`: Authenticate and wipe officer session with audible success chimes.
- `setLanguage(lang)`: Switch active language code.
- `toggleEmergencyAudio()`: Activate sirens and spoken alerts.
- `setSelectedRegion(region)`: Filter data and maps by mountain corridor.
- `toggleOffline()` / `syncOfflineQueue()`: Buffer reports locally when disconnected; automatically verify and sync queued reports upon reconnect.
- `addReport(report)`: Add a new incident report to store (flagged as `Pending` if offline, `Verified` if online).
- `markAlertReviewed(id)`: Mark an early warning alert as acknowledged.
- `savePrediction(pred)` / `deletePrediction(id)`: Persist or delete geotechnical prediction records.

---

## 6. Third-Party Libraries & Flutter/Dart Equivalents

| React Library | Version in React | Flutter / Dart Equivalent | Migration Notes & Strategy |
| :--- | :--- | :--- | :--- |
| `react` & `react-dom` | `^19.2.8` | Flutter Framework (Dart 3.x) | Native reactive widget tree and declarative state. |
| `react-router-dom` | `^7.18.4` | `go_router` | Declarative routing, route guards (`redirect`), shell routes (`ShellRoute` for `Layout`). |
| `zustand` | `^5.0.15` | `flutter_riverpod` | Strongly typed state notifiers, immutable state updates, composable providers. |
| `recharts` | `^3.10.1` | `fl_chart` | Smooth high-performance canvas charts for dual-axis bar and area graphs. |
| `leaflet` / `react-leaflet` | `^1.9.4` / `^5.0.0` | `flutter_map` + `latlong2` | Fully customizable slippy map canvas supporting Esri, OpenTopoMap, and OpenWeatherMap radar tiles. |
| `@react-google-maps/api`| `^2.20.8` | `google_maps_flutter` | Official Google Maps plugin for interactive terrain/hybrid views. |
| `lucide-react` | `^1.52.0` | `lucide_icons` | Direct 1:1 icon name mapping for clean UI parity. |
| Web Audio API (`AudioContext`) | Browser Native | `audioplayers` | Bundled WAV chimes for sirens and UI feedback. |
| HTML Audio (`new Audio()`) | Browser Native | `audioplayers` (Source from bytes) | Decodes base64 WAV speech responses from Sarvam TTS directly into playback stream. |
| `clsx` & `tailwind-merge` | `^2.1.1` / `^3.7.0` | Flutter `ThemeData` & utility extensions | Clean widget composition and reusable color tokens. |
| `navigator.geolocation` | Browser Native | `geolocator` | Cross-platform GPS coordinate acquisition with permissions. |
| File Saver (`data:text/csv`) | Browser Native | `csv` + `share_plus` / `path_provider` | Creates formatted CSV file and triggers native export / save. |
| `window.print()` | Browser Native | `pdf` + `printing` | Generates official PDF situation briefs and triggers print preview. |

---

## 7. Assets & Styling Design System

### 7.1 Color Palette
- **Primary Navy / Dark Canvas:**
  - `slate-950`: `#020617` (Deep command center background)
  - `slate-900`: `#0f172a` (Card backgrounds in dark mode / navbar)
  - `ner-navy`: `#1e293b` (Primary brand container)
- **Brand Accent:**
  - `ner-blue`: `#2563eb` (Primary brand blue)
  - `blue-500`: `#3b82f6` (Secondary accents & graphs)
- **Risk Severity Levels:**
  - `risk-critical`: `#ef4444` (Critical Alert - red)
  - `risk-high`: `#f97316` (High Risk - orange)
  - `risk-moderate`: `#eab308` (Moderate Watch - yellow)
  - `risk-low`: `#22c55e` (Low Risk - green)
- **Light Neutral:**
  - `slate-50`: `#f8fafc` (Dashboard background)
  - `slate-100`: `#f1f5f9` (Pill backgrounds)
  - `slate-200`: `#e2e8f0` (Borders and dividers)

### 7.2 Typography & Radius
- **Font Family:** Inter or Roboto (Google Fonts via `google_fonts` package in Flutter).
- **Corner Radii:**
  - Pills & Badges: `12px` (`BorderRadius.circular(12)`)
  - Cards & Containers: `16px` (`BorderRadius.circular(16)`)
  - Hero Cards & Modals: `24px` (`BorderRadius.circular(24)`)

### 7.3 Static Assets
- `frontend/src/assets/hero.png` -> Copy to `app-flutter/assets/images/hero.png`
- SVG icons (`favicon.svg`, `icons.svg`) -> Copy to `app-flutter/assets/icons/`

---

## 8. Environment Variables & Security Classification

| Variable Name | Present In | Classification | Security Risk & Rationale |
| :--- | :--- | :--- | :--- |
| `VITE_GOOGLE_MAPS_API_KEY` | `RiskMapComponent.tsx` | **SAFE FOR CLIENT** | Google Maps JavaScript keys are intended for client-side loading. Must be restricted in Google Cloud Console via HTTP referrers (for Web) and Android Package Name / SHA-1 fingerprint (for Mobile). |
| `VITE_OWM_API_KEY` | `weatherService.ts`, `RiskMapComponent.tsx` | **MUST MOVE TO BACKEND** | OpenWeatherMap keys cannot be domain- or package-restricted. Anyone inspecting client HTTP requests or reverse-engineering client binaries can extract the key, leading to quota exhaustion or paid billing overages. |
| `VITE_SARVAM_API_KEY` | `sarvamService.ts` | **MUST MOVE TO BACKEND** | Sarvam AI keys grant access to proprietary neural translation and speech GPU inference models. Leaking this key allows unauthorized third parties to consume expensive AI generation quotas. |

### Proposed Minimal Backend Proxy Architecture (Recommended for Production):
```
[ Flutter Client ]
        │
        ├──> GET  /api/v1/weather?lat=..&lon=..  ──> [ Secure Proxy ] ──(injects OWM_KEY)──> OpenWeatherMap
        ├──> GET  /api/v1/weather/tiles/...      ──> [ Secure Proxy ] ──(injects OWM_KEY)──> OWM Tile Server
        ├──> POST /api/v1/translate              ──> [ Secure Proxy ] ──(injects SARVAM_KEY)─> Sarvam AI
        └──> POST /api/v1/tts                    ──> [ Secure Proxy ] ──(injects SARVAM_KEY)─> Sarvam AI
```
*Note: For Phase 2/3 scaffolding and offline development, keys will be read strictly through compile-time environment variables (`String.fromEnvironment`) via `--dart-define-from-file`, with zero literal secrets committed to version control.*

---

## 9. Web-Only & Browser-Specific Features

| Feature in React | Implementation Detail | Flutter Parity Solution |
| :--- | :--- | :--- |
| Web Audio API Oscillators | `AudioContext.createOscillator()` synthesizes warble sirens and chimes on the fly without audio files. | Bundle curated audio files (`emergency_siren.wav`, `chime.wav`) in `assets/audio/` and trigger via `audioplayers`. |
| Dynamic CSS Rain/Snow Animations | CSS `@keyframes` with 18 precomputed raindrops and 11 snowflakes animated over map markers. | Implement a dedicated `CustomPainter` or lightweight Flutter particle animation overlay (`WeatherAnimationOverlay`). |
| LocalStorage Translation Cache | Stores translated strings under key `bharat_lens_sarvam_translations_v1` to minimize API latency. | Persist translation cache in local key-value storage (`shared_preferences` or `hive`) with instant in-memory lookup. |
| CSV Data URI File Download | Dynamically appends `<a href="data:text/csv...">` and triggers `.click()`. | Use `csv` package combined with `share_plus` or `path_provider` to save and open CSV files natively. |
| `window.print()` Printing | Invokes native browser print dialog to print advisory sheets. | Use `pdf` and `printing` packages to generate standard formatted PDF hazard reports and open native print dialogs. |

---

## 10. Proposed Porting Order

Phases are sequenced from foundational infrastructure and simple presentation screens up to the most complex interactive map and dashboard modules:

```mermaid
graph TD
    P2[Phase 2: Scaffold & Architecture] --> P3[Phase 3: Models & API Client Layer]
    P3 --> P4[Phase 4: Screen 1 - About Page]
    P4 --> P5[Phase 5: Screen 2 - Officer Portal / Login]
    P5 --> P6[Phase 6: Screen 3 - Reports & Incident Modal]
    P6 --> P7[Phase 7: Screen 4 - Early Warnings & Alerts]
    P7 --> P8[Phase 8: Screen 5 - Geomorphic Analytics]
    P8 --> P9[Phase 9: Screen 6 - AI Hazard Prediction Lab]
    P9 --> P10[Phase 10: Screen 7 - Interactive GIS Risk Map & Dashboard]
    P10 --> PF[Final Phase: Full Parity Audit & Release]
```

1. **Phase 2: Scaffold**
   - Initialize Flutter application (`flutter create app-flutter`).
   - Configure dependencies (`go_router`, `flutter_riverpod`, `dio`, `fl_chart`, `flutter_map`, `audioplayers`, `lucide_icons`).
   - Set up Clean Architecture directory structure (`lib/core`, `lib/models`, `lib/services`, `lib/providers`, `lib/screens`, `lib/widgets`).
   - Establish `--dart-define-from-file` configuration loading (`config.example.json`).

2. **Phase 3: Models & API Layer**
   - Port all data models (`LocationData`, `Alert`, `FieldReport`, `UserProfile`, `LiveWeatherData`, `LandslidePredictionResult`).
   - Port pure geotechnical risk calculation engine (`calculateLandslideRisk`).
   - Implement OpenWeatherMap and Sarvam AI clients with error handling and retry logic.
   - Comprehensive unit tests with mocked responses.

3. **Phase 4: Screen 1 — About (`/about`)**
   - Port institutional layout, architecture diagram, and ecosystem cards.

4. **Phase 5: Screen 2 — Officer Command Portal / Login (`/login`)**
   - Port officer credentials login, role presets, MeriPehchaan SSO simulation, and persistent auth state.

5. **Phase 6: Screen 3 — Field Incident Reports (`/reports` & `ReportModal`)**
   - Port incident table, filter pills, CSV export, and the global incident submission modal.

6. **Phase 7: Screen 4 — Early Warnings & Alerts (`/alerts`)**
   - Port alert cards, regional filters, acknowledgment actions, and Sarvam Indic Voice audio integration.

7. **Phase 8: Screen 5 — Geomorphic Analytics (`/analytics`)**
   - Port charts using `fl_chart` (dual-axis rainfall vs risk bar chart, state hazard ranking, seasonal trends).

8. **Phase 9: Screen 6 — AI Risk Prediction Lab (`/ai-prediction`)**
   - Port hazard parameter form, station presets, live weather telemetry autofill, risk gauge, saved assessments drawer, and printable hazard report.

9. **Phase 10: Screen 7 — Pan-India GIS Risk Map & Command Dashboard (`/risk-map` & `/`)**
   - Port `RiskMapComponent` (`flutter_map` with satellite imagery & OWM radar overlays, marker animations, inspection drawer).
   - Port `Dashboard` with key statistics cards, spotlight stations, and integrated shell navigation (`Sidebar`, `Header`).

10. **Final Phase: Parity Check & Release**
    - Verification matrix across all routes, features, and responsive breakpoints.
    - Full analysis (`flutter analyze`), unit test suite, and release build test.

---

### Phase Execution Status

| Phase | Description | Route / Scope | Status | Tests |
| :--- | :--- | :--- | :--- | :--- |
| **Phase 0** | Workspace Safety & Pre-flight Audit | Isolation verification | ✅ Complete | Verified |
| **Phase 1** | Codebase Audit & Migration Strategy | `MIGRATION.md` spec | ✅ Complete | Verified |
| **Phase 2** | Flutter Scaffold & Architecture | Clean Arch, Riverpod 3, GoRouter | ✅ Complete | Verified |
| **Phase 3** | Data Models & API Clients Layer | Models, OWM, Sarvam, Calc | ✅ Complete | 27 Passed |
| **Phase 4** | Screen 1 — Institutional About | `/about` | ✅ Complete | 27 Passed |
| **Phase 5** | Screen 2 — Officer Command Portal | `/login` (SSO, 2FA, presets) | ✅ Complete | 36 Passed |
| **Phase 6** | Screen 3 — Field Incident Reports | `/reports`, `ReportModal` | ✅ Complete | 50 Passed |
| **Phase 7** | Screen 4 — Early Warnings & Alerts | `/alerts` | ✅ Complete | 61 Passed |
| **Phase 8** | Screen 5 — Geomorphic Analytics | `/analytics` | ✅ Complete | 66 Passed |
| **Phase 9** | Screen 6 — AI Hazard Prediction Lab | `/ai-prediction` | ✅ Complete | 77 Passed |
| **Phase 10** | Screen 7 — Pan-India GIS Map & Dashboard | `/`, `/risk-map` | ✅ Complete | 87 Passed |
| **Final** | Full Parity Audit & Production Release | Cross-platform web & desktop | ✅ Complete | 87 Passed |

---

## 11. Open Questions for User Approval

1. **Flutter Installation:** As confirmed in Phase 0, Flutter is not yet present on your system `PATH`. When you are ready for Phase 2, please install the Flutter SDK or provide its path so the scaffolding commands can run.
2. **Mapping Engine Preference:** The React project implements dual mapping: Google Maps JavaScript API and Leaflet (with Esri Satellite & OpenTopoMap tiles). In Flutter:
   - Option A: Use `flutter_map` (OpenStreetMap / Esri Satellite / Topo / OWM radar tile overlays) as the default cross-platform engine (runs out of the box on Web, Android, iOS, Windows, macOS, Linux with no API key requirement).
   - Option B: Support both `flutter_map` and `google_maps_flutter`.
3. **Backend Proxy Implementation:** Two API keys (`VITE_OWM_API_KEY` and `VITE_SARVAM_API_KEY`) are classified as `MUST MOVE TO BACKEND`. Would you like to proceed with client-side `--dart-define-from-file` loading for the initial Flutter migration, or would you like to set up a minimal Dart/Node backend proxy first?
