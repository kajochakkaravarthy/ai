# BHARAT-LENS (`app_flutter`)

Multi-platform Flutter GIS landslide surveillance & early warning application.

## API Key & Backend Proxy Configuration

Never commit private API keys to Dart files, `web/index.html`, `AndroidManifest.xml`, `Info.plist`, or `config.example.json`.

### 1. Client `--dart-define` / `config.json` (gitignored)

Copy `config.example.json` to `config.json` (ignored by git) and fill in only client-permitted values:

```json
{
  "GOOGLE_MAPS_API_KEY": "",
  "TERRAIN_PROXY_URL": "http://localhost:8787",
  "SLOPE_TILE_URL_TEMPLATE": "",
  "STREET_VIEW_PROXY_URL": "",
  "VITE_OWM_API_KEY": "",
  "VITE_SARVAM_API_KEY": ""
}
```

Run or build with:

```bash
flutter run --dart-define-from-file=config.json
```

### 2. Google Street View Platform Support, Billing & Key Restrictions

- **Interactive Web (Maps JavaScript API):** Used on Flutter Web when `GOOGLE_MAPS_API_KEY` is provided (`StreetViewPanorama`). Billed under the **Dynamic Street View** SKU; requires an active Google Cloud billing account. Restrict this browser key by **HTTP referrers** (e.g. `http://localhost:*/*`, `https://your-domain.com/*`) and restrict APIs to **Maps JavaScript API**.
- **Mobile & Desktop / Proxied Mode (Street View Metadata + Static API):**
  - `StreetViewService.checkAvailability` calls the **Street View Metadata API** first (`status: OK` vs `ZERO_RESULTS`), which is **free and consumes no image quota** (still requires billing enabled on the project).
  - Images use the **Street View Static API** (or `STREET_VIEW_PROXY_URL`) with interactive pan/tilt/zoom controls.
  - **Android key restrictions:** Set `GOOGLE_MAPS_API_KEY` in `android/local.properties` (never committed) or env var; restrict key in Google Cloud Console to **Android apps** (package name + SHA-1) and **Street View Static API**.
  - **iOS key restrictions:** Provide `GOOGLE_MAPS_API_KEY` via Xcode build settings (`Secrets.xcconfig`, gitignored); restrict key to **iOS apps** (Bundle ID) and **Street View Static API**.
  - **Platform limitation:** Flutter desktop targets (macOS/Windows/Linux) do not have a native Google Maps SDK plugin; they use the Metadata + Static Street View interactive pan/tilt/zoom viewer (via key or proxy). On Web, direct REST calls to `maps.googleapis.com/maps/api/streetview/metadata` can be blocked by CORS unless routed through `server/proxy.mjs` or handled via Maps JS API.

### 3. Slope Map Overlay & Terrain-Derived Slope

- **Default Free Public DEM Mode:** When `TERRAIN_PROXY_URL` and `SLOPE_TILE_URL_TEMPLATE` are unset, the Slope overlay uses free, CORS-enabled **AWS Open Data Terrain Tiles (Terrarium)** (`s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png`, Mapzen/AWS Open Data attribution) and computes transparent slope overlays in degrees (`°`) client-side via `TerrariumSlopeTileProvider`.
- **Point Slope Lookup:** Custom inspected/searched points derive real slope (`°`) and elevation (`m MSL`) from **Open-Meteo Copernicus DEM** (`/v1/elevation`), clearly distinguishing `0.0° (Flat)` from `Unavailable` (offline or outside DEM coverage).
- **Optional EOSDA Terrain Tile API Proxy (`server/proxy.mjs`):**
  - EOSDA's Terrain Tile API (`https://api-connect.eos.com/api/render/terrain/{z}/{x}/{y}?format=slope`) requires a private API key (`x-api-key`) and is **not permanently free** (trial accounts are capped at **1,000 free requests**, requiring a paid subscription afterwards).
  - Run the included proxy server so `EOSDA_API_KEY` and `GOOGLE_MAPS_API_KEY` remain server-side:

```bash
EOSDA_API_KEY=your_eosda_key GOOGLE_MAPS_API_KEY=your_google_key node server/proxy.mjs
```

- **Self-Hosted DEM Slope Tiles Alternative:** You can also generate static XYZ slope tiles from Copernicus/SRTM GeoTIFFs (`gdaldem slope` + `gdal2tiles.py`) and pass `--dart-define=SLOPE_TILE_URL_TEMPLATE=https://your-cdn/slope/{z}/{x}/{y}.png`.
