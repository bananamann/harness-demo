const express = require('express');

const MESSAGES = [
  'Ship it.',
  'It works on my cluster.',
  'Have you tried turning the pod off and on again?',
  'Green builds only.',
  'Promoted with confidence.',
  'YAML all the way down.',
  'Rollbacks are a feature.',
  'Today is a good day to deploy.',
];

const app = express();

app.get('/', (_req, res) => {
  res.json({
    env: process.env.APP_ENV || 'local',
    appVersion: process.env.APP_VERSION || 'dev',
    message: MESSAGES[Math.floor(Math.random() * MESSAGES.length)],
  });
});

app.get('/healthz', (_req, res) => res.json({ status: 'ok' }));

if (require.main === module) {
  const port = process.env.PORT || 3000;
  const server = app.listen(port, () => console.log(`listening on :${port}`));
  // Exit promptly when Kubernetes stops the pod.
  process.on('SIGTERM', () => server.close(() => process.exit(0)));
}

module.exports = { app, MESSAGES };
