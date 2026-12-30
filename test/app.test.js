import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createServer } from '../src/app.js';

async function withServer(fn) {
  const server = createServer().listen(0);
  await new Promise(r => server.once('listening', r));
  const base = `http://127.0.0.1:${server.address().port}`;
  try { await fn(base); } finally { server.close(); }
}

test('/health returns ok', () => withServer(async base => {
  const r = await fetch(`${base}/health`);
  assert.equal(r.status, 200);
  assert.deepEqual(await r.json(), { status: 'ok' });
}));

test('/api/info reports version from APP_VERSION', () => withServer(async base => {
  process.env.APP_VERSION = 'abc123';
  const body = await (await fetch(`${base}/api/info`)).json();
  assert.equal(body.version, 'abc123');
  assert.equal(body.app, 'cust-tst-hello');
}));

test('unknown path is 404', () => withServer(async base => {
  assert.equal((await fetch(`${base}/nope`)).status, 404);
}));

test('POST is rejected', () => withServer(async base => {
  assert.equal((await fetch(`${base}/health`, { method: 'POST' })).status, 405);
}));
