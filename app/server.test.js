const { test } = require('node:test');
const assert = require('node:assert');
const { app, MESSAGES } = require('./server');

test('GET / returns env, appVersion and a random message', async () => {
  process.env.APP_ENV = 'test';
  process.env.APP_VERSION = 'abc1234';
  const server = app.listen(0);
  try {
    const res = await fetch(`http://127.0.0.1:${server.address().port}/`);
    assert.strictEqual(res.status, 200);
    const body = await res.json();
    assert.strictEqual(body.env, 'test');
    assert.strictEqual(body.appVersion, 'abc1234');
    assert.ok(MESSAGES.includes(body.message));
  } finally {
    server.close();
  }
});
