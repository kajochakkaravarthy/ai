/**
 * Zero-dependency backend proxy for protected terrain slope & Street View APIs.
 * Keeps EOSDA_API_KEY and GOOGLE_MAPS_API_KEY server-side and handles browser CORS.
 *
 * Usage:
 *   EOSDA_API_KEY=your_eosda_key GOOGLE_MAPS_API_KEY=your_google_key node server/proxy.mjs
 *
 * Endpoints:
 *   GET /health
 *   GET /api/slope/:z/:x/:y.png
 *       -> https://api-connect.eos.com/api/render/terrain/{z}/{x}/{y}?format=slope&colormap=terrain&slope_range=0,45&filtering=true
 *   GET /api/streetview/metadata?lat=..&lng=..&radius=150
 *       -> https://maps.googleapis.com/maps/api/streetview/metadata
 *   GET /api/streetview/image?pano=..&heading=0&pitch=0&fov=90&size=640x420
 *       -> https://maps.googleapis.com/maps/api/streetview
 */
import http from 'node:http';
import { URL } from 'node:url';

const PORT = Number(process.env.PORT || 8787);
const HOST = process.env.HOST || '127.0.0.1';
const EOSDA_API_KEY = process.env.EOSDA_API_KEY || '';
const GOOGLE_MAPS_API_KEY = process.env.GOOGLE_MAPS_API_KEY || '';
const ALLOWED_ORIGIN = process.env.ALLOWED_ORIGIN || '*';

function setCors(res) {
  res.setHeader('Access-Control-Allow-Origin', ALLOWED_ORIGIN);
  res.setHeader('Access-Control-Allow-Methods', 'GET, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');
}

function sendJson(res, status, payload) {
  setCors(res);
  res.writeHead(status, { 'Content-Type': 'application/json; charset=utf-8' });
  res.end(JSON.stringify(payload));
}

const server = http.createServer(async (req, res) => {
  setCors(res);
  if (req.method === 'OPTIONS') {
    res.writeHead(204);
    res.end();
    return;
  }

  if (req.method !== 'GET') {
    sendJson(res, 405, { error: 'Method not allowed' });
    return;
  }

  const reqUrl = new URL(req.url || '/', `http://${req.headers.host || 'localhost'}`);

  if (reqUrl.pathname === '/health') {
    sendJson(res, 200, {
      ok: true,
      eosdaConfigured: EOSDA_API_KEY.length > 0,
      googleConfigured: GOOGLE_MAPS_API_KEY.length > 0,
    });
    return;
  }

  // 1. EOSDA Terrain Tile Slope Proxy
  const slopeMatch = reqUrl.pathname.match(/^\/api\/slope\/(\d+)\/(\d+)\/(\d+)\.png$/);
  if (slopeMatch) {
    if (!EOSDA_API_KEY) {
      sendJson(res, 503, {
        error: 'EOSDA_API_KEY is not configured on the proxy server.',
      });
      return;
    }
    const [, z, x, y] = slopeMatch;
    const minSlope = reqUrl.searchParams.get('min_slope') || '0';
    const slopeRange = reqUrl.searchParams.get('slope_range') || '0,45';
    const colormap = reqUrl.searchParams.get('colormap') || 'terrain';
    const filtering = reqUrl.searchParams.get('filtering') || 'true';

    const upstream =
      `https://api-connect.eos.com/api/render/terrain/${z}/${x}/${y}` +
      `?format=slope&colormap=${encodeURIComponent(colormap)}` +
      `&min_slope=${encodeURIComponent(minSlope)}` +
      `&slope_range=${encodeURIComponent(slopeRange)}` +
      `&filtering=${encodeURIComponent(filtering)}`;

    try {
      const upstreamRes = await fetch(upstream, {
        headers: { 'x-api-key': EOSDA_API_KEY },
      });
      const buf = Buffer.from(await upstreamRes.arrayBuffer());
      res.writeHead(upstreamRes.status, {
        'Content-Type': upstreamRes.headers.get('content-type') || 'image/png',
        'Cache-Control': 'public, max-age=86400',
      });
      res.end(buf);
    } catch (err) {
      sendJson(res, 502, {
        error: 'Failed to reach EOSDA Terrain Tile API',
        details: String(err),
      });
    }
    return;
  }

  // 2. Google Street View Metadata Proxy (free quota endpoint)
  if (reqUrl.pathname === '/api/streetview/metadata') {
    if (!GOOGLE_MAPS_API_KEY) {
      sendJson(res, 503, {
        status: 'REQUEST_DENIED',
        error_message: 'GOOGLE_MAPS_API_KEY is not configured on the proxy server.',
      });
      return;
    }
    const lat = reqUrl.searchParams.get('lat');
    const lng = reqUrl.searchParams.get('lng');
    const radius = reqUrl.searchParams.get('radius') || '150';
    if (!lat || !lng) {
      sendJson(res, 400, { error: 'lat and lng query parameters are required.' });
      return;
    }

    const upstream =
      `https://maps.googleapis.com/maps/api/streetview/metadata` +
      `?location=${encodeURIComponent(`${lat},${lng}`)}` +
      `&radius=${encodeURIComponent(radius)}` +
      `&source=outdoor` +
      `&key=${encodeURIComponent(GOOGLE_MAPS_API_KEY)}`;

    try {
      const upstreamRes = await fetch(upstream);
      const text = await upstreamRes.text();
      res.writeHead(upstreamRes.status, {
        'Content-Type': 'application/json; charset=utf-8',
      });
      res.end(text);
    } catch (err) {
      sendJson(res, 502, {
        status: 'UNKNOWN_ERROR',
        error_message: String(err),
      });
    }
    return;
  }

  // 3. Google Street View Static Image Proxy
  if (reqUrl.pathname === '/api/streetview/image') {
    if (!GOOGLE_MAPS_API_KEY) {
      sendJson(res, 503, {
        error: 'GOOGLE_MAPS_API_KEY is not configured on the proxy server.',
      });
      return;
    }
    const pano = reqUrl.searchParams.get('pano');
    const lat = reqUrl.searchParams.get('lat');
    const lng = reqUrl.searchParams.get('lng');
    const heading = reqUrl.searchParams.get('heading') || '0';
    const pitch = reqUrl.searchParams.get('pitch') || '0';
    const fov = reqUrl.searchParams.get('fov') || '90';
    const size = reqUrl.searchParams.get('size') || '640x420';

    const params = new URLSearchParams({
      size,
      heading,
      pitch,
      fov,
      source: 'outdoor',
      return_error_code: 'true',
      key: GOOGLE_MAPS_API_KEY,
    });
    if (pano) {
      params.set('pano', pano);
    } else if (lat && lng) {
      params.set('location', `${lat},${lng}`);
    } else {
      sendJson(res, 400, { error: 'Either pano or lat+lng is required.' });
      return;
    }

    const upstream = `https://maps.googleapis.com/maps/api/streetview?${params.toString()}`;
    try {
      const upstreamRes = await fetch(upstream);
      const buf = Buffer.from(await upstreamRes.arrayBuffer());
      res.writeHead(upstreamRes.status, {
        'Content-Type': upstreamRes.headers.get('content-type') || 'image/jpeg',
        'Cache-Control': 'public, max-age=3600',
      });
      res.end(buf);
    } catch (err) {
      sendJson(res, 502, {
        error: 'Failed to fetch Street View Static image',
        details: String(err),
      });
    }
    return;
  }

  sendJson(res, 404, { error: 'Not found' });
});

server.listen(PORT, HOST, () => {
  console.log(`BHARAT-LENS proxy listening on http://${HOST}:${PORT}`);
});
