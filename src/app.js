// App 1 "hello" - the smallest realistic customer app.
// Routes:
//   GET /            HTML page showing which version/slot is live
//   GET /health      200 {"status":"ok"} - used by App Service health check, Uptime Kuma, smoke tests
//   GET /api/info    JSON: version (git SHA), slot, region, node version, uptime
//   GET /api/fail    500 on purpose when FAIL_MODE=on (used in the "bad deploy" drill)
import http from 'node:http';
import os from 'node:os';
import fs from 'node:fs';

const startedAt = new Date();

// The pipeline writes the git commit SHA into version.txt at build time, so /api/info can
// prove exactly which commit is live (the smoke test checks this).
function readVersionFile() {
  try { return fs.readFileSync(new URL('../version.txt', import.meta.url), 'utf8').trim(); } catch { return undefined; }
}
const fileVersion = readVersionFile();

export function info() {
  return {
    app: 'cust-tst-hello',
    version: process.env.APP_VERSION ?? fileVersion ?? 'local',
    slot: process.env.SLOT_NAME ?? 'local',
    region: process.env.REGION_NAME ?? 'local',
    instance: process.env.WEBSITE_INSTANCE_ID?.slice(0, 8) ?? os.hostname(),
    node: process.version,
    startedAt: startedAt.toISOString(),
    uptimeSeconds: Math.round(process.uptime())
  };
}

function send(res, status, body, type = 'application/json') {
  const text = type === 'application/json' ? JSON.stringify(body) : body;
  res.writeHead(status, {
    'content-type': `${type}; charset=utf-8`,
    'cache-control': 'no-store',
    'x-content-type-options': 'nosniff'
  });
  res.end(text);
}

export function createServer() {
  return http.createServer((req, res) => {
    const url = new URL(req.url, 'http://localhost');
    if (req.method !== 'GET') return send(res, 405, { error: 'method not allowed' });

    switch (url.pathname) {
      case '/health':
        // Deliberately cheap: no database, no downstream calls.
        if (process.env.FAIL_MODE === 'health') return send(res, 503, { status: 'failing on purpose' });
        return send(res, 200, { status: 'ok' });
      case '/api/info':
        return send(res, 200, info());
      case '/api/fail':
        if (process.env.FAIL_MODE === 'on') return send(res, 500, { error: 'deliberate failure' });
        return send(res, 200, { ok: true, note: 'set FAIL_MODE=on to make this return 500' });
      case '/': {
        const i = info();
        return send(res, 200, `<!doctype html><html lang="en"><head><meta charset="utf-8">
<title>Hello from Azure</title><meta name="viewport" content="width=device-width,initial-scale=1">
<style>body{font-family:system-ui,sans-serif;max-width:40rem;margin:3rem auto;padding:0 1rem;color:#222}
code{background:#f2f2f2;padding:.1rem .3rem;border-radius:4px}</style></head><body>
<h1>Hello from our Azure hosting platform</h1>
<p>Version <code>${i.version}</code> on slot <code>${i.slot}</code>, instance <code>${i.instance}</code>.</p>
<p>Node ${i.node}. Up ${i.uptimeSeconds}s. <a href="/api/info">/api/info</a> &middot; <a href="/health">/health</a></p>
</body></html>`, 'text/html');
      }
      default:
        return send(res, 404, { error: 'not found' });
    }
  });
}
