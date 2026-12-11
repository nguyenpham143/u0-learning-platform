// Starts the API on port 3001 (or PORT). Run with: npm run dev
import { createApp } from './app.js';
import { closePool, missingSettings } from './db.js';

const missing = missingSettings();
if (missing.length > 0) {
  console.error(`.env has no value for ${missing.join(', ')}. Copy .env.example to .env and fill it in.`);
  process.exit(1);
}

const port = Number(process.env.PORT ?? 3001);
const server = createApp().listen(port, () => {
  console.log(`API listening on http://localhost:${port}`);
});

async function stop() {
  server.close();
  await closePool();
  process.exit(0);
}
process.on('SIGINT', stop);
process.on('SIGTERM', stop);
